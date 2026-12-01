<?php

namespace App\Services;

use Illuminate\Http\Client\ConnectionException;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;
use Throwable;

/**
 * Thin wrapper around 2Factor's SMS OTP API.
 *
 * Docs (SMS OTP, not Voice OTP):
 *   Send   : GET {base}/{api_key}/SMS/{phone}/AUTOGEN[/{template}]
 *   Resend : GET {base}/{api_key}/SMS/{phone}/AUTOGEN2[/{template}]
 *   Verify : GET {base}/{api_key}/SMS/VERIFY/{session_id}/{otp}
 *
 * The API key and 2Factor session id never leave this service/controller layer;
 * callers only ever deal with a phone number and an OTP.
 */
class TwoFactorService
{
    protected string $apiKey;
    protected string $baseUrl;
    protected ?string $template;
    protected int $timeout = 10;
    protected int $connectTimeout = 5;

    public function __construct()
    {
        $this->apiKey = (string) config('services.two_factor.api_key');
        $this->baseUrl = rtrim((string) config('services.two_factor.base_url'), '/');
        $this->template = config('services.two_factor.otp_template') ?: null;
    }

    public function sendOtp(string $phone): array
    {
        return $this->requestOtp($phone, 'AUTOGEN');
    }

    public function resendOtp(string $phone): array
    {
        return $this->requestOtp($phone, 'AUTOGEN2');
    }

    /**
     * Send a plain (non-OTP) transactional SMS via 2Factor's DLT-templated Addon Service.
     *
     * IMPORTANT: TRAI (India) requires every transactional SMS to use a DLT-registered
     * template. $templateName must match a template already approved in the 2Factor
     * account, and $vars must fill that template's {#var#} placeholders in order — an
     * unregistered/mismatched template will simply be rejected by the carrier.
     *
     * Docs: GET {base}/{api_key}/ADDON_SERVICES/SEND/TSMS?From=...&To=...&TemplateName=...&VAR1=...
     */
    public function sendTransactionalSms(string $phone, string $templateName, string $senderId, array $vars = []): array
    {
        if (!$this->apiKey) {
            Log::error('TwoFactorService: API key is not configured.');
            return ['success' => false, 'message' => 'SMS service is not configured.'];
        }

        if (!$templateName || !$senderId) {
            Log::warning('TwoFactorService: transactional SMS skipped — no DLT template/sender configured.');
            return ['success' => false, 'message' => 'SMS template/sender not configured.'];
        }

        $query = [
            'From' => $senderId,
            'To' => $phone,
            'TemplateName' => $templateName,
        ];
        foreach (array_values($vars) as $i => $value) {
            $query['VAR' . ($i + 1)] = $value;
        }

        $url = sprintf('%s/%s/ADDON_SERVICES/SEND/TSMS', $this->baseUrl, $this->apiKey);

        try {
            $response = Http::timeout($this->timeout)
                ->connectTimeout($this->connectTimeout)
                ->get($url, $query);
        } catch (ConnectionException $e) {
            Log::error('TwoFactorService: connection error while sending transactional SMS.', ['phone' => $this->maskPhone($phone)]);
            return ['success' => false, 'message' => 'Could not reach SMS service.'];
        } catch (Throwable $e) {
            Log::error('TwoFactorService: unexpected error while sending transactional SMS.', ['phone' => $this->maskPhone($phone)]);
            return ['success' => false, 'message' => 'Something went wrong while sending SMS.'];
        }

        if (!$response->successful()) {
            Log::warning('TwoFactorService: transactional SMS request failed.', ['phone' => $this->maskPhone($phone), 'status' => $response->status()]);
            return ['success' => false, 'message' => 'Could not send SMS right now.'];
        }

        $body = $response->json();
        if (($body['Status'] ?? null) === 'Success') {
            return ['success' => true];
        }

        Log::warning('TwoFactorService: transactional SMS rejected by provider.', ['phone' => $this->maskPhone($phone), 'details' => $body['Details'] ?? null]);
        return ['success' => false, 'message' => $body['Details'] ?? 'SMS rejected by provider.'];
    }

    /**
     * Normalize a phone number (with or without country code / symbols) down to its
     * last 10 digits, so the same number always maps to the same OTP session cache key
     * regardless of which caller formatted it differently.
     */
    public static function normalizePhoneKey(string $phone): string
    {
        $digits = preg_replace('/\D/', '', $phone);
        return substr($digits, -10);
    }

    public function verifyOtp(string $sessionId, string $otp): array
    {
        if (!$this->apiKey) {
            Log::error('TwoFactorService: API key is not configured.');
            return ['success' => false, 'message' => 'OTP service is not configured.'];
        }

        // Defensive trim — a stray space/newline from a form field would
        // otherwise silently break the URL path segment 2Factor expects.
        $sessionId = trim($sessionId);
        $otp = trim($otp);

        $url = sprintf('%s/%s/SMS/VERIFY/%s/%s', $this->baseUrl, $this->apiKey, rawurlencode($sessionId), rawurlencode($otp));

        try {
            $response = Http::timeout($this->timeout)
                ->connectTimeout($this->connectTimeout)
                ->get($url);
        } catch (ConnectionException $e) {
            Log::error('TwoFactorService: connection error while verifying OTP.', ['phone' => $this->maskPhone($sessionId, true)]);
            return ['success' => false, 'message' => 'Could not reach OTP service. Please try again.'];
        } catch (Throwable $e) {
            Log::error('TwoFactorService: unexpected error while verifying OTP.');
            return ['success' => false, 'message' => 'Something went wrong while verifying OTP.'];
        }

        if (!$response->successful()) {
            // Body is logged too (2Factor's error text has no secrets in it —
            // the key/session id themselves are never included) so the exact
            // provider-side reason is visible next time this happens instead
            // of only the bare HTTP status.
            Log::warning('TwoFactorService: verify OTP request failed.', [
                'status' => $response->status(),
                'body' => $response->body(),
                'session_id_masked' => $this->maskPhone($sessionId, true),
            ]);
            return ['success' => false, 'message' => 'Could not verify OTP right now. Please try again.'];
        }

        $body = $response->json();

        if (($body['Status'] ?? null) === 'Success') {
            return ['success' => true, 'message' => 'OTP verified successfully.'];
        }

        // 2Factor returns Status=Error with Details like "OTP Mismatch" / "Session Expired".
        return [
            'success' => false,
            'message' => $this->humanizeVerifyError($body['Details'] ?? null),
        ];
    }

    protected function requestOtp(string $phone, string $module): array
    {
        if (!$this->apiKey) {
            Log::error('TwoFactorService: API key is not configured.');
            return ['success' => false, 'message' => 'OTP service is not configured.'];
        }

        $url = sprintf('%s/%s/SMS/%s/%s', $this->baseUrl, $this->apiKey, $phone, $module);
        if ($this->template) {
            $url .= '/' . $this->template;
        }

        try {
            $response = Http::timeout($this->timeout)
                ->connectTimeout($this->connectTimeout)
                ->get($url);
        } catch (ConnectionException $e) {
            Log::error('TwoFactorService: connection error while sending OTP.', ['phone' => $this->maskPhone($phone)]);
            return ['success' => false, 'message' => 'Could not reach OTP service. Please try again.'];
        } catch (Throwable $e) {
            Log::error('TwoFactorService: unexpected error while sending OTP.', ['phone' => $this->maskPhone($phone)]);
            return ['success' => false, 'message' => 'Something went wrong while sending OTP.'];
        }

        if (!$response->successful()) {
            Log::warning('TwoFactorService: send OTP request failed.', ['phone' => $this->maskPhone($phone), 'status' => $response->status()]);
            return ['success' => false, 'message' => 'Could not send OTP right now. Please try again.'];
        }

        $body = $response->json();

        if (($body['Status'] ?? null) === 'Success' && !empty($body['Details'])) {
            return ['success' => true, 'session_id' => $body['Details']];
        }

        Log::warning('TwoFactorService: send OTP rejected by provider.', ['phone' => $this->maskPhone($phone)]);

        return ['success' => false, 'message' => 'Could not send OTP to this number.'];
    }

    protected function humanizeVerifyError(?string $details): string
    {
        return match ($details) {
            'OTP Mismatch' => 'The OTP you entered is incorrect.',
            'Session Expired' => 'This OTP has expired. Please request a new one.',
            default => 'OTP verification failed. Please try again.',
        };
    }

    /**
     * Never log the raw phone number / session id — only a masked tail, for correlating
     * log lines without exposing anything sensitive.
     */
    protected function maskPhone(string $value, bool $isSessionId = false): string
    {
        $len = strlen($value);
        if ($len <= 4) {
            return str_repeat('*', $len);
        }
        return str_repeat('*', $len - 4) . substr($value, -4);
    }
}
