<?php

namespace App\Http\Controllers\Frontend\AiAstrologer;

use App\Http\Controllers\Controller;
use App\Services\Astrology\AstrologyApiProvider;
use App\Services\Astrology\VedicAstrologyProvider;
use Auth;
use DB;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Log;

/**
 * Phase 2 admin screens: "AI Astrologer -> Vedic API Settings" and
 * "AI Astrologer -> AI Provider Settings". These only read/write the
 * existing vedicAstroAPI / OpenAiKey systemflag rows plus the small set of
 * Phase 2 systemflag rows added alongside them (provider label, base URL,
 * model, temperature, max tokens, enabled toggles) — no separate
 * configuration system, no credentials ever sent to the browser unmasked.
 */
class AstrologySettingsController extends Controller
{
    private const SETTABLE_FLAGS = [
        'vedic' => ['vedicAstroApiProvider', 'vedicAstroApiBaseUrl', 'vedicAstroApiStatus'],
        'ai' => ['openAiProvider', 'openAiModel', 'openAiTemperature', 'openAiMaxTokens', 'openAiStatus'],
    ];

    public function vedicApiSettings()
    {
        if (!Auth::guard('web')->check()) {
            return redirect('/');
        }

        $flags = DB::table('systemflag')
            ->whereIn('name', array_merge(self::SETTABLE_FLAGS['vedic'], ['vedicAstroAPI']))
            ->pluck('value', 'name');

        $settings = [
            'provider' => $flags['vedicAstroApiProvider'] ?? 'VedicAstroAPI',
            'base_url' => $flags['vedicAstroApiBaseUrl'] ?? '',
            'status' => ($flags['vedicAstroApiStatus'] ?? '1') == '1',
            'api_key_masked' => $this->mask($flags['vedicAstroAPI'] ?? ''),
        ];

        return view('pages.ai-astrologer.vedic-api-settings', compact('settings'));
    }

    public function saveVedicApiSettings(Request $request)
    {
        if (!Auth::guard('web')->check()) {
            return response()->json(['error' => 'Access Denied.'], 403);
        }

        $request->validate([
            'provider' => 'nullable|string|max:255',
            'base_url' => 'nullable|url|max:255',
            'status' => 'nullable|boolean',
        ]);

        DB::table('systemflag')->where('name', 'vedicAstroApiProvider')->update(['value' => $request->provider]);
        DB::table('systemflag')->where('name', 'vedicAstroApiBaseUrl')->update(['value' => $request->base_url]);
        DB::table('systemflag')->where('name', 'vedicAstroApiStatus')->update(['value' => $request->boolean('status') ? '1' : '0']);

        // Never accept a new API key through this form's response payload or
        // logs — key rotation stays a direct DB/env change, not a web field.
        return response()->json(['success' => 'Vedic API settings saved.']);
    }

    public function testVedicApiConnection(Request $request)
    {
        if (!Auth::guard('web')->check()) {
            return response()->json(['error' => 'Access Denied.'], 403);
        }

        try {
            $ok = (new VedicAstrologyProvider())->testConnection();
        } catch (\Throwable $e) {
            Log::error('AstrologySettingsController: Vedic API test connection threw.', ['error' => $e->getMessage()]);
            $ok = false;
        }

        return $ok
            ? response()->json(['success' => 'Vedic Astrology API connection successful.'])
            : response()->json(['error' => 'Unable to connect to Vedic Astrology API.'], 200);
    }

    public function aiProviderSettings()
    {
        if (!Auth::guard('web')->check()) {
            return redirect('/');
        }

        $flags = DB::table('systemflag')
            ->whereIn('name', array_merge(self::SETTABLE_FLAGS['ai'], ['OpenAiKey']))
            ->pluck('value', 'name');

        $settings = [
            'provider' => $flags['openAiProvider'] ?? 'OpenAI',
            'model' => $flags['openAiModel'] ?? 'gpt-4.1',
            'temperature' => $flags['openAiTemperature'] ?? '0.5',
            'max_tokens' => $flags['openAiMaxTokens'] ?? '200',
            'status' => ($flags['openAiStatus'] ?? '1') == '1',
            'api_key_masked' => $this->mask($flags['OpenAiKey'] ?? ''),
        ];

        return view('pages.ai-astrologer.ai-provider-settings', compact('settings'));
    }

    public function saveAiProviderSettings(Request $request)
    {
        if (!Auth::guard('web')->check()) {
            return response()->json(['error' => 'Access Denied.'], 403);
        }

        $request->validate([
            'provider' => 'nullable|string|max:255',
            'model' => 'nullable|string|max:100',
            'temperature' => 'nullable|numeric|min:0|max:2',
            'max_tokens' => 'nullable|integer|min:1|max:4000',
            'status' => 'nullable|boolean',
        ]);

        DB::table('systemflag')->where('name', 'openAiProvider')->update(['value' => $request->provider]);
        DB::table('systemflag')->where('name', 'openAiModel')->update(['value' => $request->model]);
        DB::table('systemflag')->where('name', 'openAiTemperature')->update(['value' => $request->temperature]);
        DB::table('systemflag')->where('name', 'openAiMaxTokens')->update(['value' => $request->max_tokens]);
        DB::table('systemflag')->where('name', 'openAiStatus')->update(['value' => $request->boolean('status') ? '1' : '0']);

        return response()->json(['success' => 'AI provider settings saved.']);
    }

    public function astrologyApiSettings()
    {
        if (!Auth::guard('web')->check()) {
            return redirect('/');
        }

        $flags = DB::table('systemflag')
            ->whereIn('name', ['AstrologyApiUserId', 'AstrologyApiKey', 'astrologyApiBaseUrl', 'astrologyApiStatus', 'activeAstrologyProvider', 'astrologyFallbackEnabled'])
            ->pluck('value', 'name');

        $settings = [
            'user_id_masked' => $this->mask($flags['AstrologyApiUserId'] ?? ''),
            'base_url' => $flags['astrologyApiBaseUrl'] ?? '',
            'status' => ($flags['astrologyApiStatus'] ?? '0') == '1',
            'api_key_masked' => $this->mask($flags['AstrologyApiKey'] ?? ''),
            'active_provider' => $flags['activeAstrologyProvider'] ?? 'vedic',
            'fallback_enabled' => ($flags['astrologyFallbackEnabled'] ?? '0') == '1',
        ];

        return view('pages.ai-astrologer.astrology-api-settings', compact('settings'));
    }

    public function saveAstrologyApiSettings(Request $request)
    {
        if (!Auth::guard('web')->check()) {
            return response()->json(['error' => 'Access Denied.'], 403);
        }

        $request->validate([
            'base_url' => 'nullable|url|max:255',
            'status' => 'nullable|boolean',
            'active_provider' => 'required|in:vedic,astrologyapi',
            'fallback_enabled' => 'nullable|boolean',
        ]);

        DB::table('systemflag')->where('name', 'astrologyApiBaseUrl')->update(['value' => $request->base_url]);
        DB::table('systemflag')->where('name', 'astrologyApiStatus')->update(['value' => $request->boolean('status') ? '1' : '0']);
        DB::table('systemflag')->where('name', 'activeAstrologyProvider')->update(['value' => $request->active_provider]);
        DB::table('systemflag')->where('name', 'astrologyFallbackEnabled')->update(['value' => $request->boolean('fallback_enabled') ? '1' : '0']);

        // User ID / API Key rotation stays a direct DB/env change, never
        // accepted through this form's payload or logged — same rule as
        // the existing Vedic API key.
        return response()->json(['success' => 'AstrologyAPI settings saved.']);
    }

    public function testAstrologyApiConnection(Request $request)
    {
        if (!Auth::guard('web')->check()) {
            return response()->json(['error' => 'Access Denied.'], 403);
        }

        try {
            $ok = (new AstrologyApiProvider())->testConnection();
        } catch (\Throwable $e) {
            Log::error('AstrologySettingsController: AstrologyAPI test connection threw.', ['error' => $e->getMessage()]);
            $ok = false;
        }

        return $ok
            ? response()->json(['success' => 'AstrologyAPI connection successful.'])
            : response()->json(['error' => 'Unable to connect to AstrologyAPI.'], 200);
    }

    private function mask(string $value): string
    {
        if ($value === '') {
            return 'Not configured';
        }

        $tail = substr($value, -4);
        return str_repeat('*', max(0, strlen($value) - 4)) . $tail;
    }
}
