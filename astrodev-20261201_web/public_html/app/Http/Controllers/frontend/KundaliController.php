<?php

namespace App\Http\Controllers\frontend;

use App\Http\Controllers\Controller;
use App\Models\UserModel\Kundali;
use Carbon\Carbon;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Artisan;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Http;
use Stevebauman\Location\Facades\Location;
use Symfony\Component\HttpFoundation\Session\Session;

class KundaliController extends Controller
{
   public function getPanchang(Request $request)
    {
        // ── 1. Resolve & validate the requested date ──────────────────────────────
        $panchangDate = $request->input('panchangDate');

        if ($panchangDate) {
            try {
                $dateCarbon = Carbon::createFromFormat('Y-m-d', $panchangDate)->startOfDay();
            } catch (\Exception $e) {
                $dateCarbon = Carbon::today();
                $panchangDate = null;
            }
        } else {
            $dateCarbon = Carbon::today();
        }

        $dateForApi = $dateCarbon->format('d/m/Y');
        $dateForCache = $dateCarbon->format('Y-m-d');
        $year = $dateCarbon->year;
        $month = $dateCarbon->month;

        // ── 2. Geo-location ───────────────────────────────────────────────────────
        $reqLat = $request->input('lat') ?? $request->input('latitude');
        $reqLon = $request->input('lon') ?? $request->input('longitude');
        $reqCity = $request->input('city') ?? $request->input('cityName') ?? $request->input('city_name');
        $reqTimezone = $request->input('timezone') ?? $request->input('tz');
        $reqRegion = $request->input('region') ?? $request->input('regionName') ?? $request->input('region_name');
        $reqCountry = $request->input('country') ?? $request->input('countryName') ?? $request->input('country_name');

        $session = null;
        if (class_exists(Session::class)) {
            try {
                $session = new Session();
            } catch (\Exception $e) {
                // Ignore
            }
        }

        if ($reqLat && $reqLon) {
            $geoData = [
                'ip' => $request->ip(),
                'lat' => $reqLat,
                'lon' => $reqLon,
                'city' => $reqCity ?? 'Custom Location',
                'region' => $reqRegion ?? '',
                'country' => $reqCountry ?? '',
                'timezone' => $reqTimezone ?? 'Asia/Kolkata',
            ];
            if ($session) {
                $session->set('panchang_location', $geoData);
            }
        } elseif ($session && $session->has('panchang_location')) {
            $geoData = $session->get('panchang_location');
        } else {
            $ip = $request->server('HTTP_CF_CONNECTING_IP')
                ?? $request->server('HTTP_X_FORWARDED_FOR')
                ?? $request->ip();

            if (strpos($ip, ',') !== false) {
                $ip = explode(',', $ip)[0];
            }
            $ip = trim($ip);

            // Replace loopback / private IPs with a fallback public IP
            if (
                in_array($ip, ['127.0.0.1', '::1', ''], true) ||
                filter_var($ip, FILTER_VALIDATE_IP, FILTER_FLAG_NO_PRIV_RANGE | FILTER_FLAG_NO_RES_RANGE) === false
            ) {
                $ip = '103.238.108.209';  // New Delhi fallback
            }

            $defaultGeo = [
                'ip' => $ip,
                'lat' => '28.6139',
                'lon' => '77.2090',
                'city' => 'New Delhi',
                'region' => 'Delhi',
                'country' => 'India',
                'timezone' => 'Asia/Kolkata',
            ];

            $geoData = cache()->remember("geo_{$ip}", now()->addHours(24), function () use ($ip, $defaultGeo) {
                try {
                    $position = Location::get($ip);
                    if ($position) {
                        return [
                            'ip' => $ip,
                            'lat' => $position->latitude,
                            'lon' => $position->longitude,
                            'city' => $position->cityName,
                            'region' => $position->regionName,
                            'country' => $position->countryName,
                            'timezone' => $position->timezone,
                        ];
                    }
                } catch (\Exception $e) {
                    \Log::warning("Panchang geo lookup failed for IP {$ip}: " . $e->getMessage());
                }
                return $defaultGeo;
            });
        }

        $latitude = $geoData['lat'];
        $longitude = $geoData['lon'];
        $timezone = $geoData['timezone'];
        $tzOffset = $this->getTimezoneOffset($timezone);
        $time = Carbon::now($timezone)->format('H:i');

        // ── 3. API key (cached 6 h) ───────────────────────────────────────────────
        $apiKey = cache()->remember('vedic_astro_api_key_new', now()->addHours(6), function () {
            $row = DB::table('systemflag')->where('name', 'vedicAstroAPI')->first();
            return $row ? $row->value : null;
        });

        $googleMapApiKey = cache()->remember('google_map_api_key', now()->addHours(6), function () {
            $row = DB::table('systemflag')->where('name', 'googleMapApiKey')->first();
            return $row ? $row->value : null;
        });

        if (!$apiKey) {
            \Log::error('Panchang: vedicAstroAPI key not found in systemflag table.');
            return view('frontend.pages.panchang', [
                'getPanchang' => [],
                'geoData' => $geoData,
                'dateCarbon' => $dateCarbon,
                'professionTitle' => getProfessionTitle(),
                'error' => 'API configuration missing. Please contact support.',
                'googleMapApiKey' => $googleMapApiKey,
            ]);
        }

        // ── 4. Shared param groups ────────────────────────────────────────────────
        $locationParams = [
            'lat' => $latitude,
            'lon' => $longitude,
            'tz' => $tzOffset,
            'api_key' => $apiKey,
            'lang' => 'en',
        ];

        $dateTimeParams = array_merge($locationParams, [
            'date' => $dateForApi,
            'time' => $time,
        ]);

        // Round coordinate keys to 2 decimal places (~1.1km accuracy)
        // This dramatically increases cache hit rate across different users in the same region, preventing slow loads
        $latKey = round($latitude, 2);
        $lonKey = round($longitude, 2);

        // ── 5. All API calls — each cached at its own TTL ─────────────────────────

        // Main Panchang — 12 h per date + location
        $panchangCacheKey = "panchang_{$dateForCache}_{$latKey}_{$lonKey}";
        $getPanchang = cache()->remember($panchangCacheKey, now()->addHours(12), function () use ($dateTimeParams) {
            $data = $this->fetchVedicApi('panchang/panchang', $dateTimeParams);
            if (empty($data) || empty($data['response'])) {
                return [];
            }
            return $data;
        });

        // If cache contains an empty response, clear it so next load tries again
        if (empty($getPanchang) || empty($getPanchang['response'])) {
            cache()->forget($panchangCacheKey);
            $getPanchang = [];
        }

        // Debug: log the keys available in the panchang response for troubleshooting
        $panchangRes = $getPanchang['response'] ?? [];
        $panchangAdv = $panchangRes['advanced_details'] ?? [];

        // ── 6. Return view ────────────────────────────────────────────────────────
        return view('frontend.pages.panchang', [
            'getPanchang' => $getPanchang,
            'geoData' => $geoData,
            'dateCarbon' => $dateCarbon,
            'professionTitle' => getProfessionTitle(),
            'googleMapApiKey' => $googleMapApiKey,
        ]);
    }


    private function fetchVedicApi($endpoint, array $params)
    {
        try {
            $response = Http::timeout(20)
                ->get('https://api.vedicastroapi.com/v3-json/' . ltrim($endpoint, '/'), $params);

            if (!$response->successful()) {
                \Log::warning('VedicAstroAPI request failed', ['endpoint' => $endpoint, 'status' => $response->status()]);
                return [];
            }

            $data = $response->json();

            // The API answers HTTP 200 even for errors (e.g. status 402 "out of api calls"),
            // so only accept a real 200 payload with an array response.
            if (!is_array($data) || ($data['status'] ?? null) != 200 || !is_array($data['response'] ?? null)) {
                \Log::warning('VedicAstroAPI returned an error payload', ['endpoint' => $endpoint, 'status' => $data['status'] ?? null]);
                return [];
            }

            return $data;
        } catch (\Throwable $e) {
            \Log::error('VedicAstroAPI exception on ' . $endpoint . ': ' . $e->getMessage());
            return [];
        }
    }

    private function getTimezoneOffset($timezone)
    {
        $time = new \DateTime('now', new \DateTimeZone($timezone));
        return $time->getOffset() / 3600;  // Convert seconds to hours
    }

    public function getkundali(Request $request)
    {
        Artisan::call('cache:clear');

        $session = new Session();
        $token = $session->get('token');

        $getkundaliprice = Http::withoutVerifying()->post(url('/') . '/api/pdf/price', [
            'token' => $token,
        ])->json();

        $getkundali = Http::withoutVerifying()->post(url('/') . '/api/getkundali', [
            'token' => $token,
        ])->json();

        $getsystemflag = Http::withoutVerifying()->post(url('/') . '/api/getSystemFlag', [
            'token' => $token,
        ])->json();
        $getsystemflag = collect($getsystemflag['recordList']);
        $currency = $getsystemflag->where('name', 'currencySymbol')->first();
        // dd( $getkundaliprice);

        return view('frontend.pages.kundali', [
            'getkundali' => $getkundali,
            'getkundaliprice' => $getkundaliprice,
            'currency' => $currency,
        ]);
    }

    public function kundaliMatch(Request $request)
    {
        return view('frontend.pages.kundali-matching', []);
    }

    public function kundaliMatchReport(Request $request)
    {
        $KundaliMatching = Http::withoutVerifying()->post(url('/') . '/api/KundaliMatching/report', [
            'male_kundli_id' => $request->male_kundli_id,
            'female_kundli_id' => $request->female_kundli_id,
        ])->json();

        $user = authcheck();
        if (!$user || !kundaliOwnedBy($request->male_kundli_id, $user['id']) || !kundaliOwnedBy($request->female_kundli_id, $user['id'])) {
            abort(403, 'You are not allowed to view this kundali.');
        }
        $kundalimale = Kundali::where('id', $request->male_kundli_id)->first();
        $kundalifemale = Kundali::where('id', $request->female_kundli_id)->first();

        return view('frontend.pages.kundali-match-report', [
            'KundaliMatching' => $KundaliMatching,
            'kundalimale' => $kundalimale,
            'kundalifemale' => $kundalifemale,
            'matchingPdfPrice' => $this->vedicPdfPrice('matching', $user),
        ]);
    }

    public function kundaliReport(Request $request)
    {
        $user = authcheck();
        if (!$user) {
            return redirect()->route('front.home');
        }
        if (!kundaliOwnedBy($request->kundali_id, $user['id'])) {
            abort(403, 'You are not allowed to view this kundali.');
        }

        $chartStyle = strtolower((string) $request->style) === 'south' ? 'south' : 'north';
        $KundaliReport = $this->fetchKundaliReport($request, $chartStyle);

        $pdfPrices = [
            'small' => $this->vedicPdfPrice('small', $user),
            'large' => $this->vedicPdfPrice('large', $user),
            '12_month_prediction' => $this->vedicPdfPrice('12_month_prediction', $user),
        ];

        return view('frontend.pages.kundali-report', compact('KundaliReport', 'chartStyle', 'pdfPrices'));
    }

    // Download the kundali report as a PDF generated on this server (no Vedic PDF API).
    public function kundaliReportPdf(Request $request)
    {
        $user = authcheck();
        if (!$user) {
            return redirect()->route('front.home');
        }
        if (!kundaliOwnedBy($request->kundali_id, $user['id'])) {
            abort(403, 'You are not allowed to view this kundali.');
        }

        $chartStyle = strtolower((string) $request->style) === 'south' ? 'south' : 'north';
        $KundaliReport = $this->fetchKundaliReport($request, $chartStyle);
        if (empty($KundaliReport['recordList'])) {
            abort(404, 'Kundali report not available.');
        }

        $pdf = \Barryvdh\DomPDF\Facade\Pdf::loadView('frontend.pages.kundali-report-pdf', compact('KundaliReport', 'chartStyle'))
            ->setPaper('a4');

        $name = preg_replace('/[^A-Za-z0-9_-]+/', '_', (string) $KundaliReport['recordList']['name']);
        return $pdf->download('kundali_' . $name . '_' . $chartStyle . '.pdf');
    }

    // ---- Vedic API PDFs (Basic Horo / Detailed Horo / 12 Months Prediction) -------------------------------------------------
    // 1. generate: queue the PDF with Vedic (spends Vedic credits once per kundali/type/style/lang).
    // 2. status:   poll until the PDF file is actually available.
    // 3. charge:   deduct the admin-set price (kundali_prices) from the wallet once, then hand back the link
    //              (re-downloading a PDF already paid for is free).

    private function vedicPdfPrice(string $type, $user): ?float
    {
        $row = DB::table('kundali_prices')->where('type', $type)->first();
        if (!$row) {
            return null;
        }
        // Wallet balances are held in INR; non-Indian users are priced in USD.
        return ($user['countryCode'] ?? '') === '+91'
            ? (float) $row->price
            : (float) convertusdtoinr((float) $row->price_usd);
    }

    private function vedicPdfRequest(Request $request)
    {
        $user = authcheck();
        if (!$user) {
            abort(response()->json(['message' => 'Please sign in again.'], 401));
        }
        if (!kundaliOwnedBy($request->kundali_id, $user['id'])) {
            abort(response()->json(['message' => 'You are not allowed to download this kundali.'], 403));
        }
        $type = $request->pdf_type;
        if (!in_array($type, ['small', 'large', '12_month_prediction'], true)) {
            abort(response()->json(['message' => 'Invalid PDF type.'], 422));
        }
        return [
            $user,
            $type,
            strtolower((string) $request->style) === 'south' ? 'south' : 'north',
            preg_replace('/[^a-z\-]/i', '', (string) ($request->lang ?: 'en')) ?: 'en',
        ];
    }

    private function vedicPdfIsReady(string $link): bool
    {
        try {
            $r = Http::withoutVerifying()->timeout(15)->withHeaders(['Range' => 'bytes=0-1023'])->get($link);
            return in_array($r->status(), [200, 206], true) && str_starts_with(ltrim($r->body()), '%PDF');
        } catch (\Exception $e) {
            return false;
        }
    }

    public function vedicPdfGenerate(Request $request)
    {
        [$user, $type, $style, $lang] = $this->vedicPdfRequest($request);

        $key = ['kundali_id' => $request->kundali_id, 'pdf_type' => $type, 'style' => $style, 'lang' => $lang];
        $saved = DB::table('kundali_pdf_links')->where($key)->first();

        if (!$saved) {
            $k = Kundali::find($request->kundali_id);
            $flag = fn($n) => optional(DB::table('systemflag')->where('name', $n)->first())->value;
            try {
                $link = app(\App\Http\Controllers\API\User\KundaliController::class)->getKundliViaVedic(
                    $lang, $k->name, $k->latitude, $k->longitude, $k->birthDate, date('H:i', strtotime($k->birthTime)),
                    $k->timezone, $k->birthPlace, $type, $style,
                    $flag('AppName'), $flag('siteaddress'), env('APP_URL'), $flag('siteemail'), $flag('sitenumber')
                );
            } catch (\Exception $e) {
                \Log::error('Vedic PDF generation failed: ' . $e->getMessage());
                $link = false;
            }
            if (!$link || !is_string($link) || !preg_match('#^https?://#i', $link)) {
                \Log::error('Vedic PDF generation failed, API said: ' . json_encode($link));
                return response()->json(['message' => 'Could not start PDF generation. Please try again later.'], 502);
            }
            DB::table('kundali_pdf_links')->insert($key + ['link' => $link, 'created_at' => now(), 'updated_at' => now()]);
        }

        return response()->json(['queued' => true, 'price' => $this->vedicPdfPrice($type, $user)]);
    }

    public function vedicPdfStatus(Request $request)
    {
        [$user, $type, $style, $lang] = $this->vedicPdfRequest($request);
        $saved = DB::table('kundali_pdf_links')
            ->where(['kundali_id' => $request->kundali_id, 'pdf_type' => $type, 'style' => $style, 'lang' => $lang])->first();

        return response()->json(['ready' => $saved && $this->vedicPdfIsReady($saved->link)]);
    }

    public function vedicPdfCharge(Request $request)
    {
        [$user, $type, $style, $lang] = $this->vedicPdfRequest($request);
        $saved = DB::table('kundali_pdf_links')
            ->where(['kundali_id' => $request->kundali_id, 'pdf_type' => $type, 'style' => $style, 'lang' => $lang])->first();

        if (!$saved || !$this->vedicPdfIsReady($saved->link)) {
            return response()->json(['message' => 'Your PDF is still being generated. Please try again in a moment.'], 409);
        }

        // Already paid for this PDF: re-downloads are free.
        if ($saved->paid_at) {
            return response()->json(['url' => $saved->link, 'charged' => 0]);
        }

        $price = $this->vedicPdfPrice($type, $user);
        if ($price === null) {
            return response()->json(['message' => 'PDF price is not configured.'], 500);
        }

        if (!$this->chargeWalletForPdf($user, $price, 'kundali_pdf_links', $saved->id, $type)) {
            return response()->json(['message' => 'Insufficient wallet balance. Please recharge and try again.', 'recharge' => true], 402);
        }

        return response()->json(['url' => $saved->link, 'charged' => $price]);
    }

    // Deduct $price from the wallet and stamp paid_at on the given PDF-link row; false if the balance is too low.
    private function chargeWalletForPdf($user, float $price, string $table, int $rowId, string $label): bool
    {
        return DB::transaction(function () use ($user, $price, $table, $rowId, $label) {
            $wallet = DB::table('user_wallets')->where('userId', $user['id'])->lockForUpdate()->first();
            if (!$wallet || $wallet->amount < $price) {
                return false;
            }
            if ($price > 0) {
                DB::table('user_wallets')->where('userId', $user['id'])->update(['amount' => $wallet->amount - $price]);
                $rate = optional(DB::table('systemflag')->where('name', 'UsdtoInr')->first())->value ?? 1;
                DB::table('wallettransaction')->insert([
                    'userId' => $user['id'],
                    'amount' => $price,
                    'isCredit' => false,
                    'transactionType' => 'KundliView',
                    'created_at' => now(),
                    'updated_at' => now(),
                    'inr_usd_conversion_rate' => $rate,
                ]);
                // Whole PDF price is admin earning (shows in dashboard total + Admin Earnings).
                \App\Models\AdminModel\AdminGetCommission::recordKundaliPdf($label, $user['id'], $price, $rate);
            }
            DB::table($table)->where('id', $rowId)->update(['paid_at' => now()]);
            return true;
        });
    }

    // ---- Kundli Matching PDF (Vedic matching-queue) -------------------------------------
    // Same generate -> status -> charge flow as the horoscope PDFs, keyed by the boy/girl kundali pair.

    private function matchingPdfRequest(Request $request)
    {
        $user = authcheck();
        if (!$user) {
            abort(response()->json(['message' => 'Please sign in again.'], 401));
        }
        if (!kundaliOwnedBy($request->male_kundli_id, $user['id']) || !kundaliOwnedBy($request->female_kundli_id, $user['id'])) {
            abort(response()->json(['message' => 'You are not allowed to download this matching report.'], 403));
        }
        return [
            $user,
            [
                'male_kundali_id' => (int) $request->male_kundli_id,
                'female_kundali_id' => (int) $request->female_kundli_id,
                'style' => strtolower((string) $request->style) === 'south' ? 'south' : 'north',
                'lang' => preg_replace('/[^a-z\-]/i', '', (string) ($request->lang ?: 'en')) ?: 'en',
            ],
        ];
    }

    public function matchingPdfGenerate(Request $request)
    {
        [$user, $key] = $this->matchingPdfRequest($request);

        if (!DB::table('kundali_matching_pdf_links')->where($key)->exists()) {
            $flag = fn($n) => optional(DB::table('systemflag')->where('name', $n)->first())->value;
            try {
                $link = app(\App\Http\Controllers\API\User\KundaliController::class)->getMatchingPdfViaVedic(
                    $key['lang'], Kundali::find($key['male_kundali_id']), Kundali::find($key['female_kundali_id']), $key['style'],
                    $flag('AppName'), $flag('siteaddress'), env('APP_URL'), $flag('siteemail'), $flag('sitenumber')
                );
            } catch (\Exception $e) {
                \Log::error('Vedic matching PDF generation failed: ' . $e->getMessage());
                $link = false;
            }
            if (!$link || !is_string($link) || !preg_match('#^https?://#i', $link)) {
                \Log::error('Vedic matching PDF generation failed, API said: ' . json_encode($link));
                return response()->json(['message' => 'Could not start PDF generation. Please try again later.'], 502);
            }
            DB::table('kundali_matching_pdf_links')->insert($key + ['link' => $link, 'created_at' => now(), 'updated_at' => now()]);
        }

        return response()->json(['queued' => true, 'price' => $this->vedicPdfPrice('matching', $user)]);
    }

    public function matchingPdfStatus(Request $request)
    {
        [, $key] = $this->matchingPdfRequest($request);
        $saved = DB::table('kundali_matching_pdf_links')->where($key)->first();

        return response()->json(['ready' => $saved && $this->vedicPdfIsReady($saved->link)]);
    }

    public function matchingPdfCharge(Request $request)
    {
        [$user, $key] = $this->matchingPdfRequest($request);
        $saved = DB::table('kundali_matching_pdf_links')->where($key)->first();

        if (!$saved || !$this->vedicPdfIsReady($saved->link)) {
            return response()->json(['message' => 'Your PDF is still being generated. Please try again in a moment.'], 409);
        }

        // Already paid for this PDF: re-downloads are free.
        if ($saved->paid_at) {
            return response()->json(['url' => $saved->link, 'charged' => 0]);
        }

        $price = $this->vedicPdfPrice('matching', $user);
        if ($price === null) {
            return response()->json(['message' => 'PDF price is not configured.'], 500);
        }
        if (!$this->chargeWalletForPdf($user, $price, 'kundali_matching_pdf_links', $saved->id, 'matching')) {
            return response()->json(['message' => 'Insufficient wallet balance. Please recharge and try again.', 'recharge' => true], 402);
        }

        return response()->json(['url' => $saved->link, 'charged' => $price]);
    }

    private function fetchKundaliReport(Request $request, string $chartStyle)
    {
        // Initialize session
        $session = new Session();

        // Create unique session key based on request parameters
        $sessionKey = 'kundali_report_' . $request->kundali_id . '_' . ($request->lang ?? 'en') . ($chartStyle === 'south' ? '_south' : '');
        $cached = $session->has($sessionKey) ? $session->get($sessionKey) : null;

        // A report cached before the Mahadasha start-date fix won't have
        // this field — treat that as stale so returning visitors get the
        // corrected data instead of being stuck with their old session's
        // cached (missing-Start-Date) response indefinitely.
        $isStale = $cached !== null && (!isset($cached['mahaDasha']['response']['mahadasha_start_dates'])
            || !isset($cached['yoginiDashaMain']['response']['dasha_start_dates'])
            || ($cached['chartLabels'] ?? null) !== 'regional-v1');

        if ($cached !== null && !$isStale) {
            return $cached;
        }

        // Make API call if not in session (or cache is stale)
        $KundaliReport = Http::withoutVerifying()->withHeaders(internalApiHeaders())->post(url('/') . '/api/kundali/getKundaliReport', [
            'kundali_id' => $request->kundali_id,
            'lang' => $request->lang,
            'style' => $chartStyle
        ])->json();

        // Store in session for subsequent requests
        $session->set($sessionKey, $KundaliReport);

        return $KundaliReport;
    }
}
