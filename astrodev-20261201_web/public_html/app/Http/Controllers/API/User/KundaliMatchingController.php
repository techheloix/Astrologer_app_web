<?php

namespace App\Http\Controllers\API\User;

use App\Http\Controllers\Controller;
use App\Models\UserModel\Kundali;
use App\Models\UserModel\KundaliMatching;
use Carbon\Carbon;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Validator;

class KundaliMatchingController extends Controller
{
    public function addKundaliMatching(Request $req)
    {
        try {
            // Get a id of user
            if (!Auth::guard('api')->user()) {
                return response()->json(['error' => 'Unauthorized', 'status' => 401], 401);
            } else {
                $id = Auth::guard('api')->user()->id;
            }

            $data = $req->only(
                'boyName',
                'boyBirthDate',
                'boyBirthTime',
                'boyBirthPlace',
                'girlName',
                'girlBirthDate',
                'girlBirthTime',
                'girlBirthPlace',
            );

            // Validate the data
            $validator = Validator::make($data, [
                'boyName' => 'required',
                'boyBirthDate' => 'required',
                'boyBirthTime' => 'required',
                'boyBirthPlace' => 'required',
                'girlName' => 'required',
                'girlBirthDate' => 'required',
                'girlBirthTime' => 'required',
                'girlBirthPlace' => 'required',
            ]);

            // Send failed response if request is not valid
            if ($validator->fails()) {
                return response()->json(['error' => $validator->messages(), 'status' => 400], 400);
            }

            // Create kundali
            $kundaliMatching = KundaliMatching::create([
                'boyName' => $req->boyName,
                'boyBirthDate' => $req->boyBirthDate,
                'boyBirthTime' => $req->boyBirthTime ?? '12:00',
                'boyBirthPlace' => $req->boyBirthPlace,
                'girlName' => $req->girlName,
                'girlBirthDate' => $req->girlBirthDate,
                'girlBirthTime' => $req->girlBirthTime ?? '12:00',
                'girlBirthPlace' => $req->girlBirthPlace,
                'createdBy' => $id,
                'modifiedBy' => $id,
            ]);

            return response()->json([
                'message' => 'Boys and girls details add sucessfully',
                'recordList' => $kundaliMatching,
                'status' => 200,
            ], 200);
        } catch (\Exception $e) {
            return response()->json([
                'error' => false,
                'message' => $e->getMessage(),
                'status' => 500,
            ], 500);
        }
    }

    public function getMatchReport(Request $req)
    {
        try {
            $data = $req->only(
                'male_kundli_id',
                'female_kundli_id'
            );

            $api_key = DB::table('systemflag')->where('name', 'vedicAstroAPI')->first();

            $maleKundliId = $req->male_kundli_id;
            $femaleKundliId = $req->female_kundli_id;
            $maleRcd = Kundali::where('id', $maleKundliId)->first();
            $femaleRcd = Kundali::where('id', $femaleKundliId)->first();
            $responses = Http::pool(function (\Illuminate\Http\Client\Pool $pool) use ($maleRcd, $femaleRcd, $api_key) {
                $poolArray = [
                    $pool->as('girlMangalikRpt')->get('https://api.vedicastroapi.com/v3-json/dosha/manglik-dosh', [
                        'dob' => date('d/m/Y', strtotime($maleRcd->birthDate)),
                        'tob' => date('H:i', strtotime($maleRcd->birthTime)),
                        'tz' => $maleRcd->timezone,
                        'lat' => $maleRcd->latitude,
                        'lon' => $maleRcd->longitude,
                        'api_key' => $api_key->value,
                        'lang' => 'en'
                    ]),
                    $pool->as('boyManaglikRpt')->get('https://api.vedicastroapi.com/v3-json/dosha/manglik-dosh', [
                        'dob' => date('d/m/Y', strtotime($femaleRcd->birthDate)),
                        'tob' => date('H:i', strtotime($femaleRcd->birthTime)),
                        'tz' => $femaleRcd->timezone,
                        'lat' => $femaleRcd->latitude,
                        'lon' => $femaleRcd->longitude,
                        'api_key' => $api_key->value,
                        'lang' => 'en'
                    ])
                ];

                if (strtolower($femaleRcd->match_type) == strtolower('North')) {
                    $poolArray[] = $pool->as('dailyHorscope')->get('https://api.vedicastroapi.com/v3-json/matching/ashtakoot', [
                        'boy_dob' => date('d/m/Y', strtotime($maleRcd->birthDate)),
                        'boy_tob' => date('H:i', strtotime($maleRcd->birthTime)),
                        'boy_tz' => $maleRcd->timezone,
                        'boy_lat' => $maleRcd->latitude,
                        'boy_lon' => $maleRcd->longitude,
                        'girl_dob' => date('d/m/Y', strtotime($femaleRcd->birthDate)),
                        'girl_tob' => date('H:i', strtotime($femaleRcd->birthTime)),
                        'girl_tz' => $femaleRcd->timezone,
                        'girl_lat' => $femaleRcd->latitude,
                        'girl_lon' => $femaleRcd->longitude,
                        'api_key' => $api_key->value,
                        'lang' => 'en'
                    ]);
                } else {
                    $poolArray[] = $pool->as('dailyHorscope')->get('https://api.vedicastroapi.com/v3-json/matching/dashakoot', [
                        'boy_dob' => date('d/m/Y', strtotime($maleRcd->birthDate)),
                        'boy_tob' => date('H:i', strtotime($maleRcd->birthTime)),
                        'boy_tz' => $maleRcd->timezone,
                        'boy_lat' => $maleRcd->latitude,
                        'boy_lon' => $maleRcd->longitude,
                        'girl_dob' => date('d/m/Y', strtotime($femaleRcd->birthDate)),
                        'girl_tob' => date('H:i', strtotime($femaleRcd->birthTime)),
                        'girl_tz' => $femaleRcd->timezone,
                        'girl_lat' => $femaleRcd->latitude,
                        'girl_lon' => $femaleRcd->longitude,
                        'api_key' => $api_key->value,
                        'lang' => 'en'
                    ]);
                }

                return $poolArray;
            });

            $girlMangalikRpt = $responses['girlMangalikRpt'];
            $boyManaglikRpt = $responses['boyManaglikRpt'];
            $dailyHorscope = $responses['dailyHorscope'];
            $data = $dailyHorscope->json();

            return response()->json([
                'message' => 'Boys and girls matching details fetched sucessfully',
                'recordList' => $data,
                'girlMangalikRpt' => $girlMangalikRpt->json(),
                'boyManaglikRpt' => $boyManaglikRpt->json(),
                'status' => 200,
            ], 200);
        } catch (\Exception $e) {
            return response()->json([
                'error' => false,
                'message' => $e->getMessage(),
                'status' => 500,
            ], 500);
        }
    }

    // The chart API labels planets with 2 letters (Su, Mo...) and places them with
    // that width in mind. Clients want 3-letter labels, so rewrite the labels and then
    // re-space each row of neighbouring labels (slightly smaller font, even gaps,
    // same centre) so the wider text doesn't overlap.
    /**
     * The chart API returns a fixed width/height SVG with no viewBox, so it can't
     * shrink: on a phone it overflows its column and runs into the next chart.
     * A viewBox lets CSS scale it down while keeping the layout intact.
     */
    private function addChartViewBox(string $svg): string
    {
        if (stripos($svg, 'viewBox') !== false || !preg_match('/<svg\b[^>]*>/i', $svg, $tag)) {
            return $svg;
        }
        if (!preg_match('/\bwidth="([\d.]+)"/', $tag[0], $w) || !preg_match('/\bheight="([\d.]+)"/', $tag[0], $h)) {
            return $svg;
        }
        $newTag = preg_replace('/<svg\b/i', '<svg viewBox="0 0 ' . $w[1] . ' ' . $h[1] . '"', $tag[0], 1);
        return substr_replace($svg, $newTag, strpos($svg, $tag[0]), strlen($tag[0]));
    }

    // 3-letter labels drawn inside the charts: the first 3 letters of the regional planet
    // name. North Indian uses the Hindi/Sanskrit names, South Indian the Tamil/Telugu ones
    // (see the Rasi & Hora chart reference table). Mars and Mandhi/Gulika differ per region,
    // and North Indian Mandhi uses "Gul" so it can't be confused with Mangal ("Man").
    private const CHART_LABELS = [
        'north' => [
            'As' => 'Lag', 'Su' => 'Sur', 'Mo' => 'Cha', 'Ma' => 'Man', 'Me' => 'Bud',
            'Ju' => 'Gur', 'Ve' => 'Shu', 'Sa' => 'Sha', 'Ra' => 'Rah', 'Ke' => 'Ket',
            'Md' => 'Gul', 'Gk' => 'Gul',
        ],
        'south' => [
            'As' => 'Lag', 'Su' => 'Sur', 'Mo' => 'Cha', 'Ma' => 'Sev', 'Me' => 'Bud',
            'Ju' => 'Gur', 'Ve' => 'Suk', 'Sa' => 'San', 'Ra' => 'Rah', 'Ke' => 'Ket',
            'Md' => 'Man', 'Gk' => 'Man',
        ],
    ];

    private function expandChartPlanetLabels(string $svg, string $style = 'north'): string
    {
        $labels = self::CHART_LABELS[$style] ?? self::CHART_LABELS['north'];
        $pattern = '/<text\b[^>]*>\s*(As|Su|Mo|Ma|Me|Ju|Ve|Sa|Ra|Ke|Md|Gk)(<tspan\b[^>]*>[^<]*<\/tspan>)?\s*<\/text>/';

        if (!preg_match_all($pattern, $svg, $found, PREG_SET_ORDER)) {
            return $svg;
        }

        // Collect label positions (x is the left edge of the text).
        $items = [];
        foreach ($found as $idx => $m) {
            if (!preg_match('/\bx="([\d.\-]+)"/', $m[0], $xm) || !preg_match('/\by=\s*"([\d.\-]+)"/', $m[0], $ym)) {
                continue;
            }
            $items[] = ['idx' => $idx, 'x' => (float) $xm[1], 'y' => (float) $ym[1], 'retro' => !empty($m[2])];
        }

        // Cluster labels that sit on the same row and are close together.
        usort($items, fn($a, $b) => [round($a['y']), $a['x']] <=> [round($b['y']), $b['x']]);
        $clusters = [];
        foreach ($items as $item) {
            $last = count($clusters) - 1;
            if ($last >= 0) {
                $prev = end($clusters[$last]);
                // Items arrive sorted by row then x; a negative gap means a new row/box, not a neighbour.
                if (abs($prev['y'] - $item['y']) < 3 && $item['x'] >= $prev['x'] && $item['x'] - $prev['x'] < 30) {
                    $clusters[$last][] = $item;
                    continue;
                }
            }
            $clusters[] = [$item];
        }

        $layout = [];
        foreach ($clusters as $cluster) {
            $count = count($cluster);
            $fontSize = $count > 3 ? 9.5 : 10.5;
            $width = $count > 3 ? 18 : 20;
            $retroWidth = 11;
            $commaWidth = 4;
            $total = 0;
            foreach ($cluster as $i => $item) {
                $total += $width + ($item['retro'] ? $retroWidth : 0) + ($i < $count - 1 ? $commaWidth : 0);
            }
            // South-Indian houses are only ~75 units wide: shrink crowded rows so they stay inside the box.
            $maxRow = 62;
            if ($total > $maxRow) {
                $k = $maxRow / $total;
                $width *= $k;
                $retroWidth *= $k;
                $commaWidth *= $k;
                $fontSize = max(8, round($fontSize * $k, 1));
                $total = $maxRow;
            }
            $centre = (reset($cluster)['x'] + end($cluster)['x'] + 15) / 2;
            $x = $centre - $total / 2;
            foreach ($cluster as $i => $item) {
                // Planets sharing a house are separated with commas ("Lag, Cha, Bud") so they read as distinct.
                $comma = $i < $count - 1;
                $layout[$item['idx']] = ['x' => $x, 'font' => $fontSize, 'comma' => $comma];
                $x += $width + ($item['retro'] ? $retroWidth : 0) + ($comma ? $commaWidth : 0);
            }
        }

        $n = -1;
        return preg_replace_callback($pattern, function ($m) use ($labels, &$n, $layout) {
            $n++;
            $el = $m[0];
            $el = preg_replace('/(<text\b[^>]*>\s*)' . $m[1] . '/', '${1}' . $labels[$m[1]], $el, 1);
            if (isset($layout[$n])) {
                $open = strpos($el, '>') + 1;
                $head = substr($el, 0, $open);
                $head = preg_replace('/\bx="[\d.\-]+"/', 'x="' . round($layout[$n]['x'], 2) . '"', $head, 1);
                $head = preg_replace('/font-size:\s*[\d.]+px/', 'font-size: ' . $layout[$n]['font'] . 'px', $head, 1);
                $el = $head . substr($el, $open);
                if (!empty($layout[$n]['comma'])) {
                    $el = preg_replace('/\s*<\/text>$/', ',</text>', $el, 1);
                }
            }
            return $el;
        }, $svg);
    }

    // Get Kundali Report

    public function getKundaliReport(Request $req)
    {
        // Callers must be this app's own server (web pages, after their own
        // ownership check) or the signed-in owner of the kundali. Anyone else
        // could otherwise enumerate kundali_id / userId.
        $internal = hash_equals(internalApiHeaders()['X-Internal-Key'], (string) $req->header('X-Internal-Key'));
        if (!$internal) {
            $apiUser = \Illuminate\Support\Facades\Auth::guard('api')->user();
            if (!$apiUser || !kundaliOwnedBy($req->kundali_id, $apiUser->id)) {
                return response()->json(['message' => 'Unauthorized', 'status' => 403], 403);
            }
            $req->merge(['userId' => $apiUser->id]);
        }

        try {
            $cacheKey = 'api_kundali_report_' . ($req->kundali_id ?? '0') . '_' . ($req->userId ?? '0') . '_' . ($req->lang ?? 'en')
                . '_' . (strtolower((string) $req->style) === 'south' ? 'south' : 'north');
            if (\Illuminate\Support\Facades\Cache::has($cacheKey)) {
                $cachedReport = \Illuminate\Support\Facades\Cache::get($cacheKey);
                // A report cached (24h TTL) before the Mahadasha start-date fix
                // won't have this field — treat it as stale and regenerate
                // rather than serving the old (missing-Start-Date) response
                // for up to a day after every future fix like this one.
                if (isset($cachedReport['mahaDasha']['response']['mahadasha_start_dates'])
                    && isset($cachedReport['yoginiDashaMain']['response']['dasha_start_dates'])
                    && ($cachedReport['chartLabels'] ?? null) === 'regional-v1') {
                    return response()->json($cachedReport, 200);
                }
            }
            // Fetching input data
            $data = $req->only(['kundali_id', 'lang', 'userId']);

            // Fetching API key from the database
            $api_key = DB::table('systemflag')->where('name', 'vedicAstroAPI')->first();

            // Fetching the user's kundali details
            $maleRcd = Kundali::where('id', $req->kundali_id)->first();

            $intakeForm = DB::table('intakeform')->where('userId', $req->userId)->latest()->first();

            if ($intakeForm && $intakeForm->latitude && $intakeForm->longitude && $intakeForm->timezone) {
                $maleRcd = (object) [
                    'name' => $intakeForm->name,
                    'gender' => $intakeForm->gender,
                    'birthDate' => $intakeForm->birthDate,
                    'birthTime' => date('H:i', strtotime($intakeForm->birthTime)),
                    'latitude' => $intakeForm->latitude,
                    'longitude' => $intakeForm->longitude,
                    'birthPlace' => $intakeForm->birthPlace,
                    'timezone' => $intakeForm->timezone,
                ];
            }

            // List of divisional charts to retrieve
            $divs = [
                'D1', 'D2', 'D3', 'D4', 'D5', 'D7', 'D8', 'D9', 'D10',
                'D12', 'D16', 'D20', 'D24', 'D27', 'D40', 'D45', 'D60', 'D30',
                'chalit', 'sun', 'moon', 'kp_chalit'
            ];
            $chartStyle = strtolower((string) $req->style) === 'south' ? 'south' : 'north';
            $chartsPool = Http::pool(function (\Illuminate\Http\Client\Pool $pool) use ($divs, $maleRcd, $api_key, $req, $chartStyle) {
                $requests = [];
                foreach ($divs as $div) {
                    $requests[] = $pool->as($div)->get('https://api.vedicastroapi.com/v3-json/horoscope/chart-image', [
                        'name' => $maleRcd->name,
                        'dob' => date('d/m/Y', strtotime($maleRcd->birthDate)),
                        'tob' => date('H:i', strtotime($maleRcd->birthTime)),
                        'lat' => $maleRcd->latitude,
                        'lon' => $maleRcd->longitude,
                        'tz' => $maleRcd->timezone,
                        'div' => $div,
                        'api_key' => $api_key->value,
                        'lang' => $req->lang ?? 'en',
                        'font_size' => 14,
                        'font_style' => 'roboto',
                        'style' => $chartStyle,
                        'color' => '#F0D08D',
                        'size' => '300',
                        'stroke' => 2,
                        'colorful_planets' => 1
                    ]);
                }
                return $requests;
            });

            $results = [];
            foreach ($divs as $div) {
                $response = $chartsPool[$div];
                if ($response->successful()) {
                    if (preg_match('/<svg.*?<\/svg>/s', $response->body(), $matches)) {
                        $results[$div] = $this->addChartViewBox($this->expandChartPlanetLabels($matches[0], $chartStyle));
                    } else {
                        $results[$div] = "No SVG found for div $div";
                    }
                } else {
                    $results[$div] = "Error fetching chart for div $div";
                }
            }

            // Fetch other horoscope details
            $reportPool = Http::pool(function (\Illuminate\Http\Client\Pool $pool) use ($maleRcd, $api_key, $req) {
                $dob = date('d/m/Y', strtotime($maleRcd->birthDate));
                $tob = date('H:i', strtotime($maleRcd->birthTime));
                $tobCarbon = \Carbon\Carbon::parse($maleRcd->birthTime)->format('H:i');

                $baseParams = [
                    'dob' => $dob, 'tob' => $tob, 'tz' => $maleRcd->timezone,
                    'lat' => $maleRcd->latitude, 'lon' => $maleRcd->longitude,
                    'api_key' => $api_key->value, 'lang' => $req->lang ?? 'en'
                ];
                $baseParamsCarbon = array_merge($baseParams, ['tob' => $tobCarbon]);

                return [
                    $pool->as('personal')->get('https://api.vedicastroapi.com/v3-json/horoscope/personal-characteristics', $baseParams),
                    $pool->as('ascendant')->get('https://api.vedicastroapi.com/v3-json/horoscope/ascendant-report', $baseParams),
                    $pool->as('ashtakvarga')->get('https://api.vedicastroapi.com/v3-json/horoscope/ashtakvarga', $baseParams),
                    $pool->as('binnashtakvarga')->get('https://api.vedicastroapi.com/v3-json/horoscope/binnashtakvarga', array_merge($baseParamsCarbon, ['planet' => 'Sun'])),
                    $pool->as('planet')->get('https://api.vedicastroapi.com/v3-json/horoscope/planet-details', $baseParamsCarbon),
                    $pool->as('maha_dasha')->get('https://api.vedicastroapi.com/v3-json/dashas/maha-dasha', $baseParamsCarbon),
                    $pool->as('maha_dasha_predictions')->get('https://api.vedicastroapi.com/v3-json/dashas/maha-dasha-predictions', $baseParamsCarbon),
                    $pool->as('antar_dasha')->get('https://api.vedicastroapi.com/v3-json/dashas/antar-dasha', $baseParamsCarbon),
                    $pool->as('char_dasha')->get('https://api.vedicastroapi.com/v3-json/dashas/char-dasha-current', $baseParamsCarbon),
                    $pool->as('char_dasha_main')->get('https://api.vedicastroapi.com/v3-json/dashas/char-dasha-main', $baseParamsCarbon),
                    $pool->as('yogini_dasha_main')->get('https://api.vedicastroapi.com/v3-json/dashas/yogini-dasha-main', $baseParamsCarbon),
                    $pool->as('yogini_dasha_sub')->get('https://api.vedicastroapi.com/v3-json/dashas/yogini-dasha-sub', $baseParamsCarbon),
                    $pool->as('paryantar_dasha')->get('https://api.vedicastroapi.com/v3-json/dashas/paryantar-dasha', $baseParamsCarbon),
                    $pool->as('mangal_dosh')->get('https://api.vedicastroapi.com/v3-json/dosha/mangal-dosh', $baseParamsCarbon),
                    $pool->as('kaalsarp_dosh')->get('https://api.vedicastroapi.com/v3-json/dosha/kaalsarp-dosh', $baseParamsCarbon),
                    $pool->as('manglik_dosh')->get('https://api.vedicastroapi.com/v3-json/dosha/manglik-dosh', $baseParamsCarbon),
                    $pool->as('pitra_dosh')->get('https://api.vedicastroapi.com/v3-json/dosha/pitra-dosh', $baseParamsCarbon),
                    $pool->as('papasamaya')->get('https://api.vedicastroapi.com/v3-json/dosha/papasamaya', $baseParamsCarbon),
                ];
            });

            $planetss = ['Sun', 'Moon', 'Mercury', 'Venus', 'Mars', 'Saturn', 'Jupiter', 'Rahu', 'Ketu'];
            $planetPool = Http::pool(function (\Illuminate\Http\Client\Pool $pool) use ($planetss, $maleRcd, $api_key, $req) {
                $requests = [];
                $baseParamsCarbon = [
                    'dob' => date('d/m/Y', strtotime($maleRcd->birthDate)),
                    'tob' => \Carbon\Carbon::parse($maleRcd->birthTime)->format('H:i'),
                    'tz' => $maleRcd->timezone,
                    'lat' => $maleRcd->latitude,
                    'lon' => $maleRcd->longitude,
                    'api_key' => $api_key->value,
                    'lang' => $req->language ?? 'en',
                ];
                foreach ($planetss as $planet) {
                    $requests[] = $pool->as($planet)->get('https://api.vedicastroapi.com/v3-json/horoscope/planet-report', array_merge($baseParamsCarbon, ['planet' => $planet]));
                }
                return $requests;
            });

            $planet_reports = [];
            foreach ($planetss as $planet) {
                $planet_reports[$planet] = $planetPool[$planet]->json();
            }

            // The maha-dasha endpoint only returns each dasha's END date
            // ("Date array given is the end date of the dasha" per its own
            // developer_note) — there is no per-row start date in the
            // response, which is what made the table look like it was
            // showing the wrong date. Each dasha runs back-to-back, so a
            // row's start is simply the previous row's end; the first row's
            // start is shown as the person's birth date (the astronomical
            // start of that dasha cycle can be years before birth, which
            // isn't meaningful to display).
            // Chains a flat list of end dates into start dates: row[0] starts
            // at $seedStart (the parent period's own start), every later row
            // starts where the previous one ended.
            $chainStartDates = function (array $endDates, string $seedStart): array {
                $previousEnd = $seedStart;
                $startDates = [];
                foreach ($endDates as $endDate) {
                    $startDates[] = $previousEnd;
                    $previousEnd = $endDate;
                }
                return $startDates;
            };

            $mahaDashaData = $reportPool['maha_dasha']->json();
            $mahadashaStartDates = [];
            if (!empty($mahaDashaData['response']['mahadasha_order'])) {
                $mahadashaStartDates = $chainStartDates(
                    $mahaDashaData['response']['mahadasha_order'],
                    date('D M d Y', strtotime($maleRcd->birthDate))
                );
                $mahaDashaData['response']['mahadasha_start_dates'] = $mahadashaStartDates;
            }

            // Antar Dasha and Paryantar Dasha (antar-dasha/paryantar-dasha
            // endpoints) have the exact same "array given is the end date"
            // behavior as maha-dasha, just nested one and two levels deeper
            // (per-mahadasha, then per-antardasha). Each level's row 0 starts
            // when its parent period (already computed above) started.
            $antarDashaData = $reportPool['antar_dasha']->json();
            if (!empty($antarDashaData['response']['antardasha_order'])) {
                // mahaIndex 0 is the mahadasha already running at birth — its
                // own displayed start is clipped to the birth date, but its
                // antardasha sub-periods began years earlier (per the real
                // dasha cycle), so seeding row 0 with the birth date would
                // make an antardasha "end" before it "starts". Seed index 0
                // with the API's true (unclipped) dasha_start_date instead;
                // every later mahadasha already starts after birth, so its
                // own start date is correct as the seed there.
                $trueFirstMahaStart = $mahaDashaData['response']['dasha_start_date']
                    ?? ($mahadashaStartDates[0] ?? date('D M d Y', strtotime($maleRcd->birthDate)));

                $antarStartDates = [];
                foreach ($antarDashaData['response']['antardasha_order'] as $mahaIndex => $endDates) {
                    $seed = $mahaIndex === 0 ? $trueFirstMahaStart : ($mahadashaStartDates[$mahaIndex] ?? date('D M d Y', strtotime($maleRcd->birthDate)));
                    $antarStartDates[] = $chainStartDates($endDates, $seed);
                }
                $antarDashaData['response']['antardasha_start_dates'] = $antarStartDates;
            }

            $paryantarDashaData = $reportPool['paryantar_dasha']->json();
            if (!empty($paryantarDashaData['response']['paryantardasha_order']) && !empty($antarDashaData['response']['antardasha_start_dates'])) {
                $paryantarStartDates = [];
                foreach ($paryantarDashaData['response']['paryantardasha_order'] as $mahaIndex => $antarLevels) {
                    $paryantarStartDates[$mahaIndex] = [];
                    foreach ($antarLevels as $antarIndex => $endDates) {
                        $seed = $antarDashaData['response']['antardasha_start_dates'][$mahaIndex][$antarIndex]
                            ?? date('D M d Y', strtotime($maleRcd->birthDate));
                        $paryantarStartDates[$mahaIndex][] = $chainStartDates($endDates, $seed);
                    }
                }
                $paryantarDashaData['response']['paryantardasha_start_dates'] = $paryantarStartDates;
            }

            // Yogini dasha: the API only returns end dates, so derive start dates the
            // same way as the Mahadasha above (first row starts at birth, each later
            // row starts where the previous one ended). Sub dashas are seeded with the
            // API's own sub_dasha_start_date.
            $yoginiMainData = $reportPool['yogini_dasha_main']->json();
            if (!empty($yoginiMainData['response']['dasha_end_dates'])) {
                $yoginiMainData['response']['dasha_start_dates'] = $chainStartDates(
                    $yoginiMainData['response']['dasha_end_dates'],
                    date('D M d Y', strtotime($maleRcd->birthDate))
                );
            }
            $yoginiSubData = $reportPool['yogini_dasha_sub']->json();
            if (!empty($yoginiSubData['response']) && is_array($yoginiSubData['response'])) {
                foreach ($yoginiSubData['response'] as $i => $sub) {
                    if (!empty($sub['sub_dasha_end_dates']) && !empty($sub['sub_dasha_start_date'])) {
                        $yoginiSubData['response'][$i]['sub_dasha_start_dates'] = $chainStartDates(
                            $sub['sub_dasha_end_dates'],
                            $sub['sub_dasha_start_date']
                        );
                    }
                }
            }

            $responseData = [
                'message' => 'Kundali Report Fetched Successfully',
                'recordList' => $maleRcd,
                'personal' => $reportPool['personal']->json(),
                'ashtakvarga' => $reportPool['ashtakvarga']->json(),
                'binnashtakvarga' => $reportPool['binnashtakvarga']->json(),
                'planet' => $reportPool['planet']->json(),
                'charts' => $results,
                'chartLabels' => 'regional-v1',
                'mahaDasha' => $mahaDashaData,
                'mahaDashaPrediction' => $reportPool['maha_dasha_predictions']->json(),
                'antarDasha' => $antarDashaData,
                'charDashaCurrent' => $reportPool['char_dasha']->json(),
                'charDashaMain' => $reportPool['char_dasha_main']->json(),
                'yoginiDashaMain' => $yoginiMainData,
                'yoginiDashaSub' => $yoginiSubData,
                'paryantarDasha' => $paryantarDashaData,
                'mangalDosh' => $reportPool['mangal_dosh']->json(),
                'kaalsarpDosh' => $reportPool['kaalsarp_dosh']->json(),
                'manglikDosh' => $reportPool['manglik_dosh']->json(),
                'pitraDosh' => $reportPool['pitra_dosh']->json(),
                'papasamayaDosh' => $reportPool['papasamaya']->json(),
                'ascendantReport' => $reportPool['ascendant']->json(),
                'planetReport' => $planet_reports,
                'status' => 200,
            ];


             \Illuminate\Support\Facades\Cache::put($cacheKey, $responseData, now()->addHours(24));
             return response()->json($responseData, 200);
        } catch (\Exception $e) {
            return response()->json([
                'error' => true,
                'message' => $e->getMessage(),
                'status' => 500,
            ], 500);
        }
    }
}
