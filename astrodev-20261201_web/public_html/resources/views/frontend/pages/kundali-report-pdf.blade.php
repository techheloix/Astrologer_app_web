<!DOCTYPE html>
<html>
<head>
    <meta charset="utf-8">
    <title>Kundali - {{ $KundaliReport['recordList']['name'] }}</title>
    <style>
        body { font-family: DejaVu Sans, sans-serif; font-size: 11px; color: #222; }
        h1 { text-align: center; color: #5E2329; font-size: 20px; margin: 0 0 4px; }
        h2 { color: #5E2329; font-size: 14px; border-bottom: 1px solid #d9a3a8; padding-bottom: 3px; margin: 18px 0 8px; }
        .sub { text-align: center; color: #666; margin-bottom: 10px; }
        table { width: 100%; border-collapse: collapse; }
        th, td { border: 1px solid #ccc; padding: 4px 6px; text-align: left; }
        th { background: #f8e9ea; }
        .label { font-weight: bold; width: 35%; background: #fafafa; }
        .half { width: 49%; vertical-align: top; }
        .charts td { border: none; width: 50%; text-align: center; padding: 6px 0; }
        .charts img { width: 250px; height: 250px; }
        .prediction { margin-bottom: 8px; page-break-inside: avoid; }
        .prediction p { margin: 2px 0 0; line-height: 1.5; text-align: justify; }
        .page-break { page-break-before: always; }
    </style>
</head>
<body>
@php
    $record = $KundaliReport['recordList'];
    $planetResponse = $KundaliReport['planet']['response'] ?? [];
    $panchang = $planetResponse['panchang'] ?? [];
    $planets = array_filter($planetResponse, fn($key) => is_int($key), ARRAY_FILTER_USE_KEY);
    $chartNames = [
        'D1' => 'Rasi', 'D2' => 'Hora', 'D3' => 'Drekkana', 'D4' => 'Chaturthamsa', 'D5' => 'Panchamamsa',
        'D7' => 'Saptamsa', 'D8' => 'Astamsa', 'D9' => 'Navamsa', 'D10' => 'Dasamsa', 'D12' => 'Dwadasamsa',
        'D16' => 'Shodasamsa', 'D20' => 'Vimsamsa', 'D24' => 'Siddhamsa', 'D27' => 'Nakshatramsa',
        'D30' => 'Trimsamsa', 'D40' => 'Khavedamsa', 'D45' => 'Akshavedamsa', 'D60' => 'Shastyamsa',
        'chalit' => 'Chalit', 'sun' => 'Sun', 'moon' => 'Moon', 'kp_chalit' => 'Kp Chalit',
    ];
    $mahaDasha = $KundaliReport['mahaDasha']['response'] ?? [];
@endphp

<h1>Janam Kundali</h1>
<div class="sub">{{ $record['name'] }} &middot; {{ $chartStyle === 'south' ? 'South Indian' : 'North Indian' }} chart</div>

<table>
    <tr>
        <td class="half" style="border:none; padding:0 6px 0 0;">
            <table>
                <tr><th colspan="2">Birth Details</th></tr>
                <tr><td class="label">Name</td><td>{{ $record['name'] }}</td></tr>
                <tr><td class="label">Birth Date</td><td>{{ date('d-m-Y', strtotime($record['birthDate'])) }}</td></tr>
                <tr><td class="label">Birth Time</td><td>{{ $record['birthTime'] }}</td></tr>
                <tr><td class="label">Birth Place</td><td>{{ $record['birthPlace'] }}</td></tr>
                <tr><td class="label">Latitude</td><td>{{ $record['latitude'] }}</td></tr>
                <tr><td class="label">Longitude</td><td>{{ $record['longitude'] }}</td></tr>
                <tr><td class="label">Timezone</td><td>{{ $record['timezone'] }}</td></tr>
                <tr><td class="label">Rasi</td><td>{{ $planetResponse['rasi'] ?? 'N/A' }}</td></tr>
            </table>
        </td>
        <td class="half" style="border:none; padding:0 0 0 6px;">
            <table>
                <tr><th colspan="2">Panchang Details</th></tr>
                <tr><td class="label">Tithi</td><td>{{ $panchang['tithi'] ?? 'N/A' }}</td></tr>
                <tr><td class="label">Yoga</td><td>{{ $panchang['yoga'] ?? 'N/A' }}</td></tr>
                <tr><td class="label">Karana</td><td>{{ $panchang['karana'] ?? 'N/A' }}</td></tr>
                <tr><td class="label">Sun Rise</td><td>{{ $panchang['sunrise_at_birth'] ?? 'N/A' }}</td></tr>
                <tr><td class="label">Sun Set</td><td>{{ $panchang['sunset_at_birth'] ?? 'N/A' }}</td></tr>
                <tr><td class="label">Ayanamsa</td><td>{{ $panchang['ayanamsa_name'] ?? 'N/A' }}</td></tr>
                <tr><td class="label">Hora</td><td>{{ $panchang['hora_lord'] ?? 'N/A' }}</td></tr>
                <tr><td class="label">Day Lord</td><td>{{ $panchang['day_lord'] ?? 'N/A' }}</td></tr>
            </table>
        </td>
    </tr>
</table>

<h2>Planetary Position</h2>
<table>
    <thead>
        <tr><th>Planet</th><th>C</th><th>R</th><th>Rashi</th><th>Local Degree</th><th>Global Degree</th><th>Nakshatra</th><th>Pada</th></tr>
    </thead>
    <tbody>
        @foreach ($planets as $p)
            <tr>
                <td>{{ $p['full_name'] ?? 'N/A' }}</td>
                <td>{{ !empty($p['is_combust']) ? 'C' : '' }}</td>
                <td>{{ !empty($p['retro']) ? 'R' : '' }}</td>
                <td>{{ $p['zodiac'] ?? 'N/A' }}</td>
                <td>{{ $p['local_degree'] ?? 'N/A' }}</td>
                <td>{{ $p['global_degree'] ?? 'N/A' }}</td>
                <td>{{ $p['nakshatra'] ?? 'N/A' }}</td>
                <td>{{ $p['nakshatra_pada'] ?? 'N/A' }}</td>
            </tr>
        @endforeach
    </tbody>
</table>

@if (!empty($mahaDasha['mahadasha']))
    <h2>Vimshottari Mahadasha</h2>
    <table>
        <thead><tr><th>Planet</th><th>Start Date</th><th>End Date</th></tr></thead>
        <tbody>
            @foreach ($mahaDasha['mahadasha'] as $i => $planet)
                <tr>
                    <td>{{ $planet }}</td>
                    <td>{{ !empty($mahaDasha['mahadasha_start_dates'][$i]) ? \Carbon\Carbon::parse($mahaDasha['mahadasha_start_dates'][$i])->format('d M Y') : '' }}</td>
                    <td>{{ !empty($mahaDasha['mahadasha_order'][$i]) ? \Carbon\Carbon::parse($mahaDasha['mahadasha_order'][$i])->format('d M Y') : '' }}</td>
                </tr>
            @endforeach
        </tbody>
    </table>
@endif

@php
    $ordinals = [1 => 'First', 2 => 'Second', 3 => 'Third', 4 => 'Fourth', 5 => 'Fifth', 6 => 'Sixth',
        7 => 'Seventh', 8 => 'Eighth', 9 => 'Ninth', 10 => 'Tenth', 11 => 'Eleventh', 12 => 'Twelfth'];
    $predictions = is_array($KundaliReport['personal']['response'] ?? null) ? $KundaliReport['personal']['response'] : [];
@endphp
@if (!empty($predictions))
    <div class="page-break"></div>
    <h2>Predictions</h2>
    @foreach ($predictions as $index => $prediction)
        @if (!empty($prediction['personalised_prediction']))
            <div class="prediction">
                <strong>{{ $ordinals[$index + 1] ?? ($index + 1) }} House</strong>
                <p>{{ $prediction['personalised_prediction'] }}</p>
            </div>
        @endif
    @endforeach
@endif

<div class="page-break"></div>
<h2>Horoscope Charts ({{ $chartStyle === 'south' ? 'South Indian' : 'North Indian' }})</h2>
@php
    $charts = [];
    foreach (($KundaliReport['charts'] ?? []) as $key => $svg) {
        if (is_string($svg) && str_starts_with($svg, '<svg')) {
            $charts[$key] = 'data:image/svg+xml;base64,' . base64_encode($svg);
        }
    }
@endphp
<table class="charts">
    @foreach (array_chunk($charts, 2, true) as $row)
        <tr>
            @foreach ($row as $key => $src)
                <td>
                    <strong>{{ $chartNames[$key] ?? $key }}</strong><br>
                    <img src="{{ $src }}">
                </td>
            @endforeach
            @if (count($row) < 2)
                <td></td>
            @endif
        </tr>
    @endforeach
</table>
</body>
</html>
