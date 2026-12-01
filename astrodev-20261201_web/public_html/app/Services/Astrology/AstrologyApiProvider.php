<?php

namespace App\Services\Astrology;

use Illuminate\Http\Client\PendingRequest;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;

/**
 * Second astrology data source: AstrologyAPI.com (json.astrologyapi.com).
 * Implements the same AstrologyProviderInterface as VedicAstrologyProvider,
 * transforming AstrologyAPI's own response shape into the exact raw shape
 * VedicAstrologyNormalizer already expects (name/full_name/zodiac/house/
 * nakshatra/nakshatra_pada/retro for planets; maha_dasha/antar_dasha for
 * dasha; manglik_dosh/mangal_dosh/kaalsarp_dosh for dosha) — so the rest of
 * the AI Astrologer pipeline (normalizer, context builder, OpenAI call)
 * needs no changes at all to support this provider.
 *
 * Auth, in order of preference:
 *  1. Access token (header "x-astrologyapi-key"): wallet / pay-as-you-go billing.
 *     Set ASTROLOGYAPI_ACCESS_TOKEN in .env (or systemflag AstrologyApiAccessToken).
 *  2. HTTP Basic (AstrologyApiUserId / AstrologyApiKey): the legacy scheme, billed
 *     against a subscription only, never the wallet. Used only when no token is set.
 */
class AstrologyApiProvider implements AstrologyProviderInterface
{
    private const DEFAULT_BASE_URL = 'https://json.astrologyapi.com/v1/';
    private const CACHE_TTL_SECONDS = 7 * 24 * 60 * 60;

    private const NAME_TO_SHORT = [
        'Sun' => 'Su', 'Moon' => 'Mo', 'Mars' => 'Ma', 'Mercury' => 'Me',
        'Jupiter' => 'Ju', 'Venus' => 'Ve', 'Saturn' => 'Sa',
        'Rahu' => 'Ra', 'Ketu' => 'Ke', 'Ascendant' => 'As',
    ];

    private ?string $userId = null;
    private ?string $apiKey = null;
    private ?string $baseUrl = null;
    private ?bool $enabled = null;

    private function isEnabled(): bool
    {
        if ($this->enabled === null) {
            $flag = DB::table('systemflag')->where('name', 'astrologyApiStatus')->first();
            $this->enabled = ($flag->value ?? '0') == '1';
        }

        return $this->enabled;
    }

    private function baseUrl(): string
    {
        if ($this->baseUrl === null) {
            $flag = DB::table('systemflag')->where('name', 'astrologyApiBaseUrl')->first();
            $this->baseUrl = !empty($flag->value) ? rtrim($flag->value, '/') . '/' : self::DEFAULT_BASE_URL;
        }

        return $this->baseUrl;
    }

    /** Wallet access token, if configured. Never logged or exposed. */
    private function accessToken(): ?string
    {
        $token = config('services.astrologyapi.access_token')
            ?: DB::table('systemflag')->where('name', 'AstrologyApiAccessToken')->value('value');

        return !empty($token) ? trim((string) $token) : null;
    }

    private function hasAuth(): bool
    {
        return $this->accessToken() !== null || $this->credentials() !== null;
    }

    /** Request pre-authenticated with the access token (wallet) or, failing that, legacy Basic auth. */
    private function authedRequest(string $lang, int $timeout): PendingRequest
    {
        $token = $this->accessToken();
        if ($token !== null) {
            return Http::withHeaders(['x-astrologyapi-key' => $token, 'Accept-Language' => $lang])->timeout($timeout);
        }

        $credentials = $this->credentials();

        return Http::withBasicAuth($credentials[0], $credentials[1])
            ->withHeaders(['Accept-Language' => $lang])
            ->timeout($timeout);
    }

    private function credentials(): ?array
    {
        if ($this->userId === null || $this->apiKey === null) {
            $rows = DB::table('systemflag')->whereIn('name', ['AstrologyApiUserId', 'AstrologyApiKey'])->pluck('value', 'name');
            $this->userId = $rows['AstrologyApiUserId'] ?? '';
            $this->apiKey = $rows['AstrologyApiKey'] ?? '';
        }

        if (!$this->userId || !$this->apiKey) {
            return null;
        }

        return [$this->userId, $this->apiKey];
    }

    public function getPlanetDetails(string $dob, string $tob, string $tz, $lat, $lon, string $lang = 'en'): ?array
    {
        $raw = $this->call('planets', $this->birthParams($dob, $tob, $tz, $lat, $lon), $lang);
        if (!is_array($raw)) {
            return null;
        }

        $planets = [];
        foreach ($raw as $entry) {
            if (!is_array($entry) || empty($entry['name'])) {
                continue;
            }
            $fullName = $entry['name'];
            $planets[] = [
                'name' => self::NAME_TO_SHORT[$fullName] ?? strtoupper(substr($fullName, 0, 2)),
                'full_name' => $fullName,
                'zodiac' => $entry['sign'] ?? null,
                'house' => $entry['house'] ?? null,
                'local_degree' => $entry['normDegree'] ?? null,
                'nakshatra' => $entry['nakshatra'] ?? null,
                'nakshatra_pada' => $entry['nakshatra_pad'] ?? null,
                'retro' => isset($entry['isRetro']) ? filter_var($entry['isRetro'], FILTER_VALIDATE_BOOLEAN) : null,
            ];
        }

        return $planets ?: null;
    }

    /**
     * Vimshottari dasha from AstrologyAPI.com's current_vdasha_all endpoint
     * (major = Mahadasha, minor = Antardasha, sub_minor = Pratyantar/Paryantar,
     * sub_sub_minor = Sookshma). Each level is the full list of periods of the
     * *currently running* parent period, with real start/end datetimes.
     * Returned in a provider-tagged shape that AstrologyContextBuilder::formatDasha()
     * understands; dates are normalised to Y-m-d H:i. Not cached, because the
     * "current" lists change as periods roll over.
     */
    public function getDasha(string $dob, string $tob, string $tz, $lat, $lon, string $lang = 'en'): ?array
    {
        $raw = $this->call('current_vdasha_all', $this->birthParams($dob, $tob, $tz, $lat, $lon), $lang, false);
        if (!is_array($raw) || empty($raw['major']['dasha_period'])) {
            return null;
        }

        $levels = [];
        foreach (['major', 'minor', 'sub_minor', 'sub_sub_minor'] as $level) {
            $periods = [];
            foreach ($raw[$level]['dasha_period'] ?? [] as $row) {
                $start = $this->parseApiDateTime($row['start'] ?? null);
                $end = $this->parseApiDateTime($row['end'] ?? null);
                if (empty($row['planet']) || $start === null || $end === null) {
                    continue;
                }
                $periods[] = ['planet' => $row['planet'], 'start' => $start, 'end' => $end];
            }
            $levels[$level] = $periods;
        }

        return [
            'maha_dasha' => ['source' => 'astrologyapi', 'major' => $levels['major']],
            'antar_dasha' => [
                'source' => 'astrologyapi',
                'minor' => $levels['minor'],
                'sub_minor' => $levels['sub_minor'],
                'sub_sub_minor' => $levels['sub_sub_minor'],
            ],
        ];
    }

    /** AstrologyAPI.com dasha dates look like "1-2-2029  8:38" — minutes/seconds are not always zero-padded ("4-10-2026  10:3"). */
    private function parseApiDateTime(?string $value): ?string
    {
        if (!$value || !preg_match('/^(\d{1,2})-(\d{1,2})-(\d{4})\s+(\d{1,2}):(\d{1,2})/', trim($value), $m)) {
            return null;
        }

        return sprintf('%04d-%02d-%02d %02d:%02d', $m[3], $m[2], $m[1], $m[4], $m[5]);
    }

    /**
     * Not available on the currently subscribed AstrologyAPI.com plan
     * (mangal_dosh returns "not authorized"). See getDasha() note.
     */
    public function getDosha(string $dob, string $tob, string $tz, $lat, $lon, string $lang = 'en'): ?array
    {
        return null;
    }

    public function getPanchang(string $date, string $time, string $tz, $lat, $lon, string $lang = 'en'): ?array
    {
        [$day, $month, $year] = $this->parseDate($date);
        [$hour, $min] = $this->parseTime($time);

        $raw = $this->call('basic_panchang', [
            'day' => $day, 'month' => $month, 'year' => $year,
            'hour' => $hour, 'min' => $min,
            'lat' => $lat, 'lon' => $lon, 'tzone' => $tz,
        ], $lang);

        return is_array($raw) ? $raw : null;
    }

    /**
     * Matching is not implemented for this provider yet — AstrologyAPI.com's
     * compatibility endpoints are not part of the currently subscribed plan.
     */
    public function getMatching(array $boy, array $girl, string $lang = 'en'): ?array
    {
        return null;
    }

    /**
     * Used by the admin "Test AstrologyAPI Connection" button. One small
     * real request with fixed sample birth details, bypassing the
     * enabled-flag/cache — returns only a boolean.
     */
    public function testConnection(): bool
    {
        if (!$this->hasAuth()) {
            return false;
        }

        try {
            $response = $this->authedRequest('en', 15)
                ->post($this->baseUrl() . 'planets', [
                    'day' => 15, 'month' => 8, 'year' => 1995,
                    'hour' => 10, 'min' => 30,
                    'lat' => 28.6139, 'lon' => 77.2090, 'tzone' => 5.5,
                ]);
        } catch (\Throwable $e) {
            Log::error('AstrologyApiProvider: test connection failed.', ['error' => $e->getMessage()]);
            return false;
        }

        if (!$response->successful()) {
            return false;
        }

        $data = $response->json();

        return is_array($data) && !empty($data) && !isset($data['status']);
    }

    private function birthParams(string $dob, string $tob, string $tz, $lat, $lon): array
    {
        [$day, $month, $year] = $this->parseDate($dob);
        [$hour, $min] = $this->parseTime($tob);

        return [
            'day' => $day, 'month' => $month, 'year' => $year,
            'hour' => $hour, 'min' => $min,
            'lat' => $lat, 'lon' => $lon, 'tzone' => $tz,
        ];
    }

    private function parseDate(string $dob): array
    {
        // Same "d/m/Y" shape OpenAIService already formats birth dates into for VedicAstrologyProvider.
        [$day, $month, $year] = explode('/', $dob);

        return [(int) $day, (int) $month, (int) $year];
    }

    private function parseTime(string $tob): array
    {
        [$hour, $min] = explode(':', $tob);

        return [(int) $hour, (int) $min];
    }

    /**
     * Call one AstrologyAPI.com endpoint, caching successful responses the
     * same way VedicAstrologyProvider does (keyed by endpoint + params, so a
     * changed birth detail naturally produces a fresh cache key).
     */
    private function call(string $endpoint, array $params, string $lang, bool $useCache = true): ?array
    {
        if (!$this->isEnabled()) {
            Log::info('AstrologyApiProvider: disabled via astrologyApiStatus systemflag, call skipped.', ['endpoint' => $endpoint]);
            return null;
        }

        if (!$this->hasAuth()) {
            Log::error('AstrologyApiProvider: no access token or User ID / API Key configured.');
            return null;
        }

        $cacheKey = 'astrologyapi_' . md5($endpoint . '|' . json_encode($params) . '|' . $lang);

        $cached = $useCache ? Cache::get($cacheKey) : null;
        if ($cached !== null) {
            return $cached;
        }

        $startedAt = microtime(true);

        try {
            $response = $this->authedRequest($lang, 20)
                ->post($this->baseUrl() . $endpoint, $params);
        } catch (\Throwable $e) {
            Log::error('AstrologyApiProvider: request failed.', ['endpoint' => $endpoint, 'error' => $e->getMessage()]);
            $this->logUsage($endpoint, false, $startedAt);
            return null;
        }

        if (!$response->successful()) {
            Log::error('AstrologyApiProvider: non-2xx response.', ['endpoint' => $endpoint, 'http_status' => $response->status()]);
            $this->logUsage($endpoint, false, $startedAt);
            return null;
        }

        $data = $response->json();

        // AstrologyAPI.com returns HTTP 200 with a {"status":false,"msg":"..."}
        // body for plan/authorization errors, so a 2xx alone isn't success.
        if (!is_array($data) || (isset($data['status']) && $data['status'] === false)) {
            Log::warning('AstrologyApiProvider: API returned an error/unavailable status.', [
                'endpoint' => $endpoint,
                'api_message' => is_array($data) ? ($data['msg'] ?? null) : null,
            ]);
            $this->logUsage($endpoint, false, $startedAt);
            return null;
        }

        if ($useCache) {
            Cache::put($cacheKey, $data, self::CACHE_TTL_SECONDS);
        }
        $this->logUsage($endpoint, true, $startedAt);

        return $data;
    }

    private function logUsage(string $endpoint, bool $success, float $startedAt): void
    {
        try {
            DB::table('vedic_api_usage_logs')->insert([
                'endpoint' => 'astrologyapi:' . $endpoint,
                'is_success' => $success ? 1 : 0,
                'response_time_ms' => (int) round((microtime(true) - $startedAt) * 1000),
                'created_at' => now(),
            ]);
        } catch (\Throwable $e) {
            Log::warning('AstrologyApiProvider: failed to record usage log.', ['error' => $e->getMessage()]);
        }
    }

    /**
     * AstrologyAPI.com's separate "Personalized Astro Chat" product
     * (json-chat.astrologyapi.com — a different host from json.astrologyapi.com
     * above), authenticated with its own access token rather than the Basic
     * Auth used everywhere else in this class. It does its own chart lookup +
     * LLM reasoning server-side. Unlike VedicAstroAPI's chat, this one is
     * session-based: passing back the same "sid" it returned continues the
     * same conversation server-side, so we don't need to resend full history.
     */
    public function chat(string $message, array $birthData, array $conversationHistory = [], ?string $sessionId = null, string $lang = 'en'): ?array
    {
        if (!$this->isEnabled()) {
            Log::info('AstrologyApiProvider: disabled via astrologyApiStatus systemflag, chat call skipped.');
            return null;
        }

        $chatKey = DB::table('systemflag')->where('name', 'astrologyApiChatKey')->value('value');
        if (empty($chatKey)) {
            // Fall back to the same key used for Basic Auth on the other
            // endpoints — some accounts share one token across products.
            $chatKey = $this->credentials()[1] ?? null;
        }
        if (empty($chatKey)) {
            Log::error('AstrologyApiProvider: no chat API key configured (astrologyApiChatKey / AstrologyApiKey).');
            return null;
        }

        [$day, $month, $year] = array_map('intval', explode('/', $birthData['dob']));
        [$hour, $min] = array_map('intval', explode(':', $birthData['tob']));

        $payload = [
            'language' => $lang,
            'name' => $birthData['name'] ?? 'Guest',
            'day' => $day,
            'month' => $month,
            'year' => $year,
            'hour' => $hour,
            'min' => $min,
            'place' => $birthData['place'] ?? '',
            'lat' => (string) $birthData['lat'],
            'lon' => (string) $birthData['lon'],
            'tzone' => (string) $birthData['tz'],
            'gender' => $birthData['gender'] ?? 'male',
            'country' => $birthData['country'] ?? 'India',
            'ap' => 'KUNDLI',
            'ep' => 'STANDARD',
            'ac' => 'VEDIC',
            'q' => $message,
        ];
        if ($sessionId) {
            $payload['sid'] = $sessionId;
        }

        $startedAt = microtime(true);

        try {
            $response = Http::timeout(45)
                ->withHeaders(['x-astrologyapi-key' => $chatKey])
                ->post('https://json-chat.astrologyapi.com/api/chat', $payload);
        } catch (\Throwable $e) {
            Log::error('AstrologyApiProvider: chat request failed.', ['error' => $e->getMessage()]);
            $this->logUsage('chat', false, $startedAt);
            return null;
        }

        if (!$response->successful()) {
            Log::error('AstrologyApiProvider: chat non-2xx response.', ['http_status' => $response->status()]);
            $this->logUsage('chat', false, $startedAt);
            return null;
        }

        $data = $response->json();
        $text = is_array($data) ? ($data['message'] ?? null) : null;

        if (!is_array($data) || empty($data['status']) || empty($text)) {
            Log::warning('AstrologyApiProvider: chat API returned an error/empty response.', [
                'api_status' => is_array($data) ? ($data['status'] ?? null) : null,
            ]);
            $this->logUsage('chat', false, $startedAt);
            return null;
        }

        $this->logUsage('chat', true, $startedAt);

        return ['text' => $text, 'sessionId' => $data['response']['sid'] ?? $sessionId];
    }
}
