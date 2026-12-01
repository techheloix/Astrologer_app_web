<?php

namespace App\Http\Controllers\frontend;

use App\Http\Controllers\Controller;
use App\Models\UserModel\UserDeviceDetail;
use App\Services\TwoFactorService;
use Carbon\Carbon;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Http;
use Symfony\Component\HttpFoundation\Session\Session;

class AuthController extends Controller
{
    public function logout(Request $request)
    {
        if (!authcheck())
            return redirect()->route('front.home');

        $session = new Session();
        $token = $session->get('token');
        $logout = Http::withoutVerifying()->post(url('/') . '/api/logout', [
            'token' => $token,
        ])->json();

        $userDeviceDetail = UserDeviceDetail::where('userId', authcheck()['id'])->first();
        if ($userDeviceDetail) {
            $userDeviceDetail->subscription_id_web = null;
            $userDeviceDetail->fcmToken = null;
            $userDeviceDetail->updated_at = Carbon::now()->timestamp;
            $userDeviceDetail->update();
        }
        $session = new Session();
        $session->remove('token');

        return response()->json([
            'message' => 'Logout User Successfully',
        ], 200);
    }

    public function userLogin(Request $request)
    {
        if (astroauthcheck()) {
            return redirect()->back()->with('error', 'An astrologer is already logged in.');
        }
        return view('frontend.pages.user-login');
    }

    /**
     * First-time users (profile not filled yet) are sent to the sign-up/profile form and, once it is
     * saved, on to the AI astrologer list where their free 5-minute chat is waiting. Returning users
     * and anyone whose free chat is gone get null, i.e. the page just reloads.
     */
    private function newUserRedirect(array $login): ?string
    {
        $userId = $login['recordList']['id'] ?? null;
        if (!$userId) {
            return null;
        }
        $user = DB::table('users')->where('id', $userId)->first(['birthDate', 'birthPlace']);
        $profileDone = $user && $user->birthDate && $user->birthDate !== '1970-01-01' && $user->birthPlace;
        if ($profileDone) {
            return null;
        }
        // Everyone with an incomplete profile lands on the profile form; only those with the free
        // chat still waiting continue to the AI astrologer list afterwards (else the home page).
        $params = ['newuser' => 1];
        if (app(\App\Services\AiChatSessionService::class)->freeChatAvailable((int) $userId)) {
            $params['return'] = route('ai.chat.list', [], false);
        }
        return route('front.getMyAccount', $params);
    }

    public function verifyOTL(Request $request)
    {
        if (astroauthcheck()) {
            return response()->json([
                'status' => 400,
                'message' => 'An astrologer is already logged in. Please logout before logging in as a user.',
            ], 400);
        }

        if (!empty($request->fromWeb)) {
            $countryCode = !empty($request->countryCode) ? $request->countryCode : '+91';
            $session = new Session();
            $reftoken = $session->get('referrel_token');

            if (!empty($request->isGoogleLogin)) {
                $login = Http::withoutVerifying()->post(url('/') . '/api/loginAppUser', [
                    'email' => $request->email,
                    'name' => $request->name,
                    'countryCode' => $countryCode,
                    'country' => $countryCode == '+91' ? 'india' : $request->country,
                    'name' => $request->name,
                    'referral_token' => $reftoken,
                ])->json();

                if ($login['status'] != 400) {
                    $session = new Session();
                    $session->set('token', $login['token']);
                    return response()->json([
                        'status' => 200,
                        'message' => 'Login Successfully',
                        'redirect' => $this->newUserRedirect($login),
                    ], 200);
                } else {
                    $errorMsg = isset($login['error']['email'][0]) ? $login['error']['email'][0] : ($login['message'] ?? 'Login failed');
                    return response()->json([
                        'status' => 400,
                        'message' => $errorMsg,
                    ], 400);
                }
            } else {
                $countryCode = ltrim($request->countryCode, '+');
                $key = TwoFactorService::normalizePhoneKey($request->contactNo);
                $otpCacheKey = 'otp_session_' . $key;
                $sessionId = Cache::store('otp')->get($otpCacheKey);

                if (!$sessionId) {
                    return response()->json([
                        'status' => 400,
                        'message' => 'OTP expired or not requested. Please request a new OTP.',
                    ], 400);
                }

                if ($sessionId === 'TEST' && $request->otp === '111111') {
                    $verified = true;
                } else {
                    $verified = app(TwoFactorService::class)->verifyOtp($sessionId, $request->otp)['success'];
                }

                if ($verified) {
                    Cache::store('otp')->forget($otpCacheKey);
                    $login = Http::withoutVerifying()->post(url('/') . '/api/loginAppUser', [
                        'contactNo' => $request->contactNo,
                        'countryCode' => $countryCode,
                        'country' => $countryCode == '+91' ? 'india' : $request->country,
                        'referral_token' => $reftoken,
                    ])->json();

                    if ($login['status'] != 400) {
                        $session = new Session();
                        $session->set('token', $login['token']);
                        // return redirect()->back();
                        return response()->json([
                            'status' => 200,
                            'message' => 'Login Successfully',
                            'redirect' => $this->newUserRedirect($login),
                        ], 200);
                    } else {
                        // return redirect()->route('front.home', ['error' => $login['error']['contactNo'][0]]);
                        $errorMsg = isset($login['error']['contactNo'][0]) ? $login['error']['contactNo'][0] : ($login['message'] ?? 'Login failed');
                        return response()->json([
                            'status' => 400,
                            'message' => $errorMsg,
                        ], 400);
                    }
                } else {
                    return response()->json([
                        'status' => 400,
                        'message' => 'Failed to verify OTP',
                    ], 400);
                }
            }
        }
    }
}
