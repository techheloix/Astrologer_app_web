<?php

namespace App\Services\Astrology;

use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;

/**
 * Thin wrapper around the existing api.vedicastroapi.com integration (same
 * base URL, endpoints and parameter shapes already used by KundaliController
 * / KundaliMatchingController, via the "vedicAstroAPI" systemflag key).
 *
 * This class talks to the API directly instead of routing through those
 * controllers, because they key their responses off a saved Kundali row /
 * PHP-session cache which doesn't fit an ad-hoc chat-grounding lookup — the
 * endpoint URLs and request params below are copied as-is from that existing,
 * proven-working code.
 */
class VedicAstrologyProvider implements AstrologyProviderInterface
{
    private const DEFAULT_BASE_URL = 'https://api.vedicastroapi.com/v3-json/';
    private const CACHE_TTL_SECONDS = 7 * 24 * 60 * 60; // birth data never changes, so a long TTL is safe

    private ?string $apiKey = null;
    private ?string $baseUrl = null;
    private ?bool $enabled = null;

    /**
     * Admin-configurable kill-switch (Phase 2 "Vedic API Settings"). When
     * disabled, every call returns null exactly like an API failure would —
     * the chat pipeline already treats that as "unavailable", never guessed.
     */
    private function isEnabled(): bool
    {
        if ($this->enabled === null) {
            $flag = DB::table('systemflag')->where('name', 'vedicAstroApiStatus')->first();
            $this->enabled = ($flag->value ?? '1') == '1';
        }

        return $this->enabled;
    }

    private function baseUrl(): string
    {
        if ($this->baseUrl === null) {
            $flag = DB::table('systemflag')->where('name', 'vedicAstroApiBaseUrl')->first();
            $this->baseUrl = !empty($flag->value) ? rtrim($flag->value, '/') . '/' : self::DEFAULT_BASE_URL;
        }

        return $this->baseUrl;
    }

    /**
     * Used by the admin "Test Vedic API Connection" button (Phase 2). Makes
     * one small real request with fixed sample birth details, bypassing the
     * enabled-flag/cache, and returns only a plain boolean — the caller must
     * never surface the underlying response/error to the browser.
     */
    public function testConnection(): bool
    {
        $apiKey = $this->apiKey();
        if (!$apiKey) {
            return false;
        }

        try {
            $response = Http::timeout(15)->get($this->baseUrl() . 'horoscope/planet-details', [
                'dob' => '15/08/1995',
                'tob' => '10:30',
                'tz' => '5.5',
                'lat' => '28.6139',
                'lon' => '77.2090',
                'lang' => 'en',
                'api_key' => $apiKey,
            ]);
        } catch (\Throwable $e) {
            Log::error('VedicAstrologyProvider: test connection failed.', ['error' => $e->getMessage()]);
            return false;
        }

        if (!$response->successful()) {
            return false;
        }

        $data = $response->json();

        return is_array($data) && (int) ($data['status'] ?? 0) === 200 && is_array($data['response'] ?? null);
    }

    private function apiKey(): ?string
    {
        if ($this->apiKey === null) {
            $flag = DB::table('systemflag')->where('name', 'vedicAstroAPI')->first();
            $this->apiKey = $flag->value ?? '';
        }

        return $this->apiKey ?: null;
    }

    public function getPlanetDetails(string $dob, string $tob, string $tz, $lat, $lon, string $lang = 'en'): ?array
    {
        return $this->call('horoscope/planet-details', [
            'dob' => $dob,
            'tob' => $tob,
            'tz' => $tz,
            'lat' => $lat,
            'lon' => $lon,
            'lang' => $lang,
        ]);
    }

    public function getDasha(string $dob, string $tob, string $tz, $lat, $lon, string $lang = 'en'): ?array
    {
        $params = ['dob' => $dob, 'tob' => $tob, 'tz' => $tz, 'lat' => $lat, 'lon' => $lon, 'lang' => $lang];

        $result = [
            'maha_dasha' => $this->call('dashas/maha-dasha', $params),
            'antar_dasha' => $this->call('dashas/antar-dasha', $params),
        ];

        if (empty($result['maha_dasha']) && empty($result['antar_dasha'])) {
            return null;
        }

        return $result;
    }

    public function getDosha(string $dob, string $tob, string $tz, $lat, $lon, string $lang = 'en'): ?array
    {
        $params = ['dob' => $dob, 'tob' => $tob, 'tz' => $tz, 'lat' => $lat, 'lon' => $lon, 'lang' => $lang];

        $result = [
            'manglik_dosh' => $this->call('dosha/manglik-dosh', $params),
            'mangal_dosh' => $this->call('dosha/mangal-dosh', $params),
            'kaalsarp_dosh' => $this->call('dosha/kaalsarp-dosh', $params),
        ];

        if (empty($result['manglik_dosh']) && empty($result['mangal_dosh']) && empty($result['kaalsarp_dosh'])) {
            return null;
        }

        return $result;
    }

    public function getPanchang(string $date, string $time, string $tz, $lat, $lon, string $lang = 'en'): ?array
    {
        return $this->call('panchang/panchang', [
            'date' => $date,
            'time' => $time,
            'tz' => $tz,
            'lat' => $lat,
            'lon' => $lon,
            'lang' => $lang,
        ]);
    }

    public function getMatching(array $boy, array $girl, string $lang = 'en'): ?array
    {
        if (empty($boy['dob']) || empty(($boy['tob'] ?? null)) || empty($girl['dob']) || empty(($girl['tob'] ?? null))) {
            return null;
        }

        return $this->call('matching/ashtakoot', array_merge([
            'boy_dob' => $boy['dob'], 'boy_tob' => $boy['tob'], 'boy_lat' => $boy['lat'] ?? null, 'boy_lon' => $boy['lon'] ?? null, 'boy_tz' => $boy['tz'] ?? null,
            'girl_dob' => $girl['dob'], 'girl_tob' => $girl['tob'], 'girl_lat' => $girl['lat'] ?? null, 'girl_lon' => $girl['lon'] ?? null, 'girl_tz' => $girl['tz'] ?? null,
            'lang' => $lang,
        ], []));
    }

    /**
     * VedicAstroAPI's native "chat-lite" endpoint (ai.vedicastroapi.com) —
     * separate host/product from the horoscope/dasha/dosha endpoints above,
     * but documented to share the same account api_key. It does its own
     * chart lookup + LLM reasoning server-side, so no separate grounding
     * step is needed; we just forward the birth details, the question, and
     * prior turns on each call (the API itself is stateless — there is no
     * session id to persist, unlike AstrologyApiProvider::chat()).
     */
    public function chat(string $message, array $birthData, array $conversationHistory = [], ?string $sessionId = null, string $lang = 'en'): ?array
    {
        if (!$this->isEnabled()) {
            Log::info('VedicAstrologyProvider: disabled via vedicAstroApiStatus systemflag, chat call skipped.');
            return null;
        }

        $apiKey = $this->apiKey();
        if (!$apiKey) {
            Log::error('VedicAstrologyProvider: vedicAstroAPI key not configured in systemflag.');
            return null;
        }

        $history = array_map(fn ($turn) => [
            'role' => $turn['role'] === 'ai' || $turn['role'] === 'model' ? 'model' : 'user',
            'message' => $turn['message'],
        ], $conversationHistory);

        $payload = [
            'api_key' => $apiKey,
            'astrology_type' => 'vedic',
            'prompt' => $message,
            'lang' => $lang,
            'birth_data' => [
                'person1' => [
                    'dob' => $birthData['dob'],
                    'tob' => $birthData['tob'],
                    'latlon' => [(float) $birthData['lat'], (float) $birthData['lon']],
                    'tz' => (float) $birthData['tz'],
                ],
            ],
            'style' => 'north',
            'conversation_history' => $history,
        ];

        $startedAt = microtime(true);

        try {
            $response = Http::timeout(45)->post('https://ai.vedicastroapi.com/chat/lite', $payload);
        } catch (\Throwable $e) {
            Log::error('VedicAstrologyProvider: chat request failed.', ['error' => $e->getMessage()]);
            $this->logUsage('chat/lite', false, $startedAt);
            return null;
        }

        if (!$response->successful()) {
            Log::error('VedicAstrologyProvider: chat non-2xx response.', ['http_status' => $response->status()]);
            $this->logUsage('chat/lite', false, $startedAt);
            return null;
        }

        $data = $response->json();
        $text = $data['response']['text'] ?? null;

        if (!is_array($data) || (int) ($data['status'] ?? 0) !== 200 || empty($text)) {
            Log::warning('VedicAstrologyProvider: chat API returned an error/empty response.', ['api_status' => $data['status'] ?? null]);
            $this->logUsage('chat/lite', false, $startedAt);
            return null;
        }

        $this->logUsage('chat/lite', true, $startedAt);

        return ['text' => $text, 'sessionId' => null];
    }

    /**
     * Call one Vedic API endpoint, caching successful responses (keyed by
     * endpoint + params, which already include the birth details — so a
     * changed DOB/time/place/lat/lon/tz naturally produces a fresh cache key
     * instead of needing explicit invalidation).
     */
    private function call(string $endpoint, array $params): ?array
    {
        if (!$this->isEnabled()) {
            Log::info('VedicAstrologyProvider: disabled via vedicAstroApiStatus systemflag, call skipped.', ['endpoint' => $endpoint]);
            return null;
        }

        $apiKey = $this->apiKey();
        if (!$apiKey) {
            Log::error('VedicAstrologyProvider: vedicAstroAPI key not configured in systemflag.');
            return null;
        }

        $cacheKey = 'vedic_api_' . md5($endpoint . '|' . json_encode($params));

        // Only ever cache successful responses — a failure must be retried on
        // the next request, never frozen in cache for the full TTL.
        $cached = Cache::get($cacheKey);
        if ($cached !== null) {
            return $cached;
        }

        $startedAt = microtime(true);

        try {
            $response = Http::timeout(20)->get($this->baseUrl() . $endpoint, array_merge($params, ['api_key' => $apiKey]));
        } catch (\Throwable $e) {
            Log::error('VedicAstrologyProvider: request failed.', ['endpoint' => $endpoint, 'error' => $e->getMessage()]);
            $this->logUsage($endpoint, false, $startedAt);
            return null;
        }

        if (!$response->successful()) {
            Log::error('VedicAstrologyProvider: non-2xx response.', ['endpoint' => $endpoint, 'http_status' => $response->status()]);
            $this->logUsage($endpoint, false, $startedAt);
            return null;
        }

        $data = $response->json();

        if (!is_array($data) || (int) ($data['status'] ?? 0) !== 200 || !is_array($data['response'] ?? null)) {
            Log::warning('VedicAstrologyProvider: API returned an error/unavailable status.', [
                'endpoint' => $endpoint,
                'api_status' => $data['status'] ?? null,
            ]);
            $this->logUsage($endpoint, false, $startedAt);
            return null;
        }

        Cache::put($cacheKey, $data['response'], self::CACHE_TTL_SECONDS);
        $this->logUsage($endpoint, true, $startedAt);

        return $data['response'];
    }

    /**
     * Phase 3 AI Reports: safe usage metadata only (endpoint, success flag,
     * response time) — never the API key, secret, or request/response body.
     * A logging failure must never break the astrology pipeline itself.
     */
    private function logUsage(string $endpoint, bool $success, float $startedAt): void
    {
        try {
            DB::table('vedic_api_usage_logs')->insert([
                'endpoint' => $endpoint,
                'is_success' => $success ? 1 : 0,
                'response_time_ms' => (int) round((microtime(true) - $startedAt) * 1000),
                'created_at' => now(),
            ]);
        } catch (\Throwable $e) {
            Log::warning('VedicAstrologyProvider: failed to record usage log.', ['error' => $e->getMessage()]);
        }
    }
}
