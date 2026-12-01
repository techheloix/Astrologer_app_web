<?php

namespace App\Services\Astrology;

/**
 * Converts raw api.vedicastroapi.com responses into one standard shape:
 * {rashi, nakshatra, nakshatra_pada, lagna, planets, houses, dasha, dosha, panchang}.
 *
 * Only fields the API actually returned are populated — everything else is
 * left null (never a guessed/default value).
 */
class VedicAstrologyNormalizer
{
    public function normalize(?array $planetDetails, ?array $dasha, ?array $dosha, ?array $panchang): array
    {
        $result = [
            'rashi' => null,
            'nakshatra' => null,
            'nakshatra_pada' => null,
            'lagna' => null,
            'planets' => null,
            'houses' => null,
            'dasha' => null,
            'dosha' => null,
            'panchang' => null,
        ];

        if (is_array($planetDetails)) {
            $moon = $this->findPlanet($planetDetails, 'Mo');
            $ascendant = $this->findPlanet($planetDetails, 'As');

            if ($moon) {
                $result['rashi'] = $moon['zodiac'] ?? null;
                $result['nakshatra'] = $moon['nakshatra'] ?? null;
                $result['nakshatra_pada'] = $moon['nakshatra_pada'] ?? null;
            }

            if ($ascendant) {
                $result['lagna'] = $ascendant['zodiac'] ?? null;
            }

            $planets = [];
            $houses = [];
            foreach ($planetDetails as $entry) {
                if (!is_array($entry) || empty($entry['full_name'])) {
                    continue;
                }
                $planets[$entry['full_name']] = [
                    'sign' => $entry['zodiac'] ?? null,
                    'house' => $entry['house'] ?? null,
                    'degree' => $entry['local_degree'] ?? null,
                    'nakshatra' => $entry['nakshatra'] ?? null,
                    'nakshatra_pada' => $entry['nakshatra_pada'] ?? null,
                    'retrograde' => $entry['retro'] ?? null,
                ];
                if (isset($entry['house'])) {
                    $houses[$entry['house']][] = $entry['full_name'];
                }
            }
            $result['planets'] = $planets ?: null;
            $result['houses'] = $houses ?: null;
        }

        if (is_array($dasha) && (!empty($dasha['maha_dasha']) || !empty($dasha['antar_dasha']))) {
            $result['dasha'] = array_filter([
                'maha_dasha' => $dasha['maha_dasha'] ?? null,
                'antar_dasha' => $dasha['antar_dasha'] ?? null,
            ]);
        }

        if (is_array($dosha) && (!empty($dosha['manglik_dosh']) || !empty($dosha['mangal_dosh']) || !empty($dosha['kaalsarp_dosh']))) {
            $result['dosha'] = array_filter([
                'manglik_dosh' => $dosha['manglik_dosh'] ?? null,
                'mangal_dosh' => $dosha['mangal_dosh'] ?? null,
                'kaalsarp_dosh' => $dosha['kaalsarp_dosh'] ?? null,
            ]);
        }

        if (is_array($panchang)) {
            $result['panchang'] = $panchang;
        }

        return $result;
    }

    private function findPlanet(array $planetDetails, string $shortName): ?array
    {
        foreach ($planetDetails as $entry) {
            if (is_array($entry) && ($entry['name'] ?? null) === $shortName) {
                return $entry;
            }
        }

        return null;
    }
}
