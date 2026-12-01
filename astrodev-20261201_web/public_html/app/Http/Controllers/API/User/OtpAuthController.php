<?php

namespace App\Http\Controllers\API\User;

use App\Http\Controllers\Controller;
use App\Services\TwoFactorService;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Validator;

/**
 * Phone OTP login, backed by 2Factor SMS OTP.
 *
 * Flow: Flutter -> /api/otp/send -> 2Factor sends SMS
 *       Flutter -> /api/otp/verify -> on success, delegates to the existing
 *       UserController::loginAppUser() so login/registration logic is not duplicated.
 *
 * The 2Factor API key and the 2Factor session id never reach the client — Flutter
 * only ever deals with `contactNo` and `otp`.
 */
class OtpAuthController extends Controller
{
    protected TwoFactorService $twoFactor;

    /** Minimum seconds between two OTP sends for the same number. */
    protected int $resendCooldownSeconds = 30;

    /** How long a session id stays valid for verification. */
    protected int $sessionTtlSeconds = 600;

    /** Max wrong-OTP attempts allowed per session before it is invalidated. */
    protected int $maxVerifyAttempts = 5;

    public function __construct(TwoFactorService $twoFactor)
    {
        $this->twoFactor = $twoFactor;
    }

    public function sendOtp(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'contactNo' => ['required', 'digits_between:10,10'],
        ]);

        if ($validator->fails()) {
            return response()->json(['error' => $validator->errors(), 'status' => 400], 400);
        }

        $contactNo = $request->contactNo;
        $countryCode = $this->normalizeCountryCode($request->countryCode);
        $phone = $countryCode . $contactNo;

        $cooldownKey = "otp_cooldown_{$contactNo}";
        if (Cache::store('otp')->has($cooldownKey)) {
            return response()->json([
                'error' => true,
                'message' => 'Please wait before requesting another OTP.',
                'status' => 429,
            ], 429);
        }

        if ($this->isTestNumber($contactNo)) {
            Cache::store('otp')->put("otp_session_{$contactNo}", 'TEST_SESSION', $this->sessionTtlSeconds);
            return response()->json(['success' => true, 'message' => 'OTP sent successfully.', 'status' => 200], 200);
        }

        $result = $this->twoFactor->sendOtp($phone);

        if (!$result['success']) {
            return response()->json(['error' => true, 'message' => $result['message'], 'status' => 502], 502);
        }

        $this->storeSession($contactNo, $result['session_id']);
        Cache::store('otp')->put($cooldownKey, true, $this->resendCooldownSeconds);

        return response()->json([
            'success' => true,
            'message' => 'OTP sent successfully.',
            'status' => 200,
        ], 200);
    }

    public function resendOtp(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'contactNo' => ['required', 'digits_between:10,10'],
        ]);

        if ($validator->fails()) {
            return response()->json(['error' => $validator->errors(), 'status' => 400], 400);
        }

        $contactNo = $request->contactNo;
        $countryCode = $this->normalizeCountryCode($request->countryCode);
        $phone = $countryCode . $contactNo;

        $cooldownKey = "otp_cooldown_{$contactNo}";
        if (Cache::store('otp')->has($cooldownKey)) {
            return response()->json([
                'error' => true,
                'message' => 'Please wait before requesting another OTP.',
                'status' => 429,
            ], 429);
        }

        if ($this->isTestNumber($contactNo)) {
            Cache::store('otp')->put("otp_session_{$contactNo}", 'TEST_SESSION', $this->sessionTtlSeconds);
            return response()->json(['success' => true, 'message' => 'OTP sent successfully.', 'status' => 200], 200);
        }

        $result = $this->twoFactor->resendOtp($phone);

        if (!$result['success']) {
            return response()->json(['error' => true, 'message' => $result['message'], 'status' => 502], 502);
        }

        $this->storeSession($contactNo, $result['session_id']);
        Cache::store('otp')->put($cooldownKey, true, $this->resendCooldownSeconds);

        return response()->json([
            'success' => true,
            'message' => 'OTP resent successfully.',
            'status' => 200,
        ], 200);
    }

    public function verifyOtp(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'contactNo' => ['required', 'digits_between:10,10'],
            'otp' => ['required', 'digits_between:4,6'],
        ]);

        if ($validator->fails()) {
            return response()->json(['error' => $validator->errors(), 'status' => 400], 400);
        }

        $contactNo = $request->contactNo;
        $sessionKey = "otp_session_{$contactNo}";
        $attemptsKey = "otp_attempts_{$contactNo}";

        $sessionId = Cache::store('otp')->get($sessionKey);
        if (!$sessionId) {
            return response()->json([
                'error' => true,
                'message' => 'OTP expired or not requested. Please request a new OTP.',
                'status' => 400,
            ], 400);
        }

        $attempts = (int) Cache::store('otp')->get($attemptsKey, 0);
        if ($attempts >= $this->maxVerifyAttempts) {
            Cache::store('otp')->forget($sessionKey);
            Cache::store('otp')->forget($attemptsKey);
            return response()->json([
                'error' => true,
                'message' => 'Too many incorrect attempts. Please request a new OTP.',
                'status' => 429,
            ], 429);
        }

        if ($this->isTestNumber($contactNo)) {
            $result = ['success' => hash_equals((string) config('services.two_factor.test_otp'), (string) $request->otp), 'message' => 'Invalid OTP.'];
        } else {
            $result = $this->twoFactor->verifyOtp($sessionId, $request->otp);
        }

        if (!$result['success']) {
            Cache::store('otp')->put($attemptsKey, $attempts + 1, $this->sessionTtlSeconds);
            return response()->json(['error' => true, 'message' => $result['message'], 'status' => 401], 401);
        }

        Cache::store('otp')->forget($sessionKey);
        Cache::store('otp')->forget($attemptsKey);

        // OTP is verified — hand off to the existing login/registration flow so we
        // don't duplicate user-creation, token issuance or device-detail logic.
        return app(UserController::class)->loginAppUser($request);
    }

    protected function isTestNumber(string $contactNo): bool
    {
        $list = array_filter(array_map('trim', explode(',', (string) config('services.two_factor.test_numbers'))));
        return config('services.two_factor.test_otp') && in_array($contactNo, $list, true);
    }

    protected function storeSession(string $contactNo, string $sessionId): void
    {
        Cache::store('otp')->put("otp_session_{$contactNo}", $sessionId, $this->sessionTtlSeconds);
        Cache::store('otp')->forget("otp_attempts_{$contactNo}");
    }

    protected function normalizeCountryCode($countryCode): string
    {
        $countryCode = $countryCode ? ltrim($countryCode, '+') : '91';
        return $countryCode ?: '91';
    }
}
