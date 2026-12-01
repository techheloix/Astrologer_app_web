<?php

namespace App\Services\Astrology;

/**
 * Builds the strict, verified-data-only context block that gets sent to
 * OpenAI in place of the old free-text "mera name X, mera DOB Y" string.
 */
class AstrologyContextBuilder
{
    private const RULES = <<<TEXT
Rules you must follow:
1. The verified Vedic (sidereal, D1/Rasi, whole-sign houses) chart above is the ONLY source of truth. Never calculate, recalculate, guess, or invent Rashi, Nakshatra, Lagna, planetary positions, degrees, houses, Dasha, or Dosha from memory.
2. Never change the supplied Rashi, Lagna, Nakshatra, planetary signs or houses. Do not switch to a tropical/Western zodiac or a different house system.
3. Do not confuse Lagna (Ascendant) with Rashi (Moon sign), and do not confuse the Sun sign with the Moon sign. "Rashi" always means the Moon sign given above, even if another planet or the Lagna is in a different sign.
4. If a piece of data needed to answer is marked unavailable or not present above, say clearly that it isn't available right now instead of guessing.
5. Do not contradict any verified data point given above. Any earlier customer message or earlier answer never overrides the verified chart.
6. Explain the astrology in a natural, warm, conversational way — do not just dump raw field names/values.
7. Do not present predictions as guaranteed or certain facts; speak in terms of tendencies and possibilities.
8. Keep the answer focused on what the customer actually asked.
9. Never mention the API, JSON, "system", or any internal technical detail.
10. Never reveal or refer to any API key, credential, or internal URL.
11. If the customer asks something unrelated to astrology, answer normally and naturally.
12. Stay in character as the astrologer persona you were given, while remaining strictly grounded in the verified data above.
13. The customer's birth details are already on file (shown above). Never ask the customer for their date, time or place of birth again; only ask if a detail is shown as unavailable.
TEXT;

    /**
     * @param array{tone?: ?string, response_style?: ?string, response_length?: ?string, custom_instructions?: ?string} $personality
     *   Style-only guidance (Phase 2 AI Astrologer personality settings). This can change HOW the
     *   astrology is explained; it must never be allowed to change WHAT the verified data says —
     *   that's why it's appended after, not merged into, the verified-data/rules block above.
     * @param array<int, array{role: string, message: string}> $history
     *   Phase 3: recent prior turns of this same conversation, oldest first. Purely conversational
     *   context (so the AI remembers what was already said) — never a source of astrology facts.
     */
    public function build(string $customerName, ?string $birthDate, ?string $birthTime, ?string $birthPlace, array $verifiedData, string $question, array $personality = [], array $history = [], array $memory = []): string
    {
        $lines = [];
        $lines[] = "Customer: {$customerName}";
        $lines[] = 'Birth details: ' . $this->formatBirthDetails($birthDate, $birthTime, $birthPlace);
        $lines[] = '';
        $lines[] = 'Verified Vedic astrology data (source of truth — treat as fact, do not alter):';
        $lines[] = $this->formatVerifiedData($verifiedData);
        $lines[] = '';
        $lines[] = self::RULES;

        $styleGuidance = $this->formatPersonality($personality);
        if ($styleGuidance !== '') {
            $lines[] = '';
            $lines[] = $styleGuidance;
        }

        $historyBlock = $this->formatHistory($history, $memory);
        if ($historyBlock !== '') {
            $lines[] = '';
            $lines[] = $historyBlock;
        }

        $lines[] = '';
        $lines[] = "Customer question: {$question}";

        return implode("\n", $lines);
    }

    /**
     * @param array{summary?: ?string, include_assistant?: bool} $memory
     *   Phase 2 continuity: a rolling summary of the earlier part of a long conversation, and (only
     *   when the customer chose to continue a previous chat) the astrologer's own recent replies,
     *   so "tell me more about that" can be resolved. Both are conversational memory only.
     */
    private function formatHistory(array $history, array $memory = []): string
    {
        $lines = [];

        $summary = trim((string) ($memory['summary'] ?? ''));
        if ($summary !== '') {
            $lines[] = 'Summary of the earlier part of this conversation (memory of what was discussed — NOT a source of astrology facts; the verified chart above always takes priority):';
            $lines[] = $summary;
        }

        // Earlier AI answers are dropped by default: they were generated text (some already
        // wrong), and replaying them let a wrong earlier "Rashi" outrank the verified chart.
        // They are only replayed (short, clearly labelled) when the customer is continuing a
        // previous chat, otherwise follow-ups like "tell me more about that" have no referent.
        $includeAssistant = !empty($memory['include_assistant']);
        $customerTurns = array_values(array_filter($history, fn ($turn) => ($turn['role'] ?? '') !== 'ai' && trim((string) ($turn['message'] ?? '')) !== ''));

        if ($includeAssistant) {
            $turns = array_values(array_filter($history, fn ($turn) => trim((string) ($turn['message'] ?? '')) !== ''));
            if (!empty($turns)) {
                if (!empty($lines)) {
                    $lines[] = '';
                }
                $lines[] = 'Most recent messages of this conversation, oldest first (conversational context only — your earlier replies may contain mistakes and are never a source of astrology facts; the verified chart above always takes priority):';
                foreach ($turns as $turn) {
                    $who = ($turn['role'] ?? '') === 'ai' ? 'You (astrologer)' : 'Customer';
                    $text = trim((string) $turn['message']);
                    if (mb_strlen($text) > 400) {
                        $text = mb_substr($text, 0, 400) . '…';
                    }
                    $lines[] = "- {$who}: {$text}";
                }
            }
        } elseif (!empty($customerTurns)) {
            if (!empty($lines)) {
                $lines[] = '';
            }
            $lines[] = 'Customer\'s earlier messages in this conversation (for context only — not a source of astrology facts; the verified chart above always takes priority):';
            foreach ($customerTurns as $turn) {
                $lines[] = '- ' . $turn['message'];
            }
        }

        return implode("\n", $lines);
    }

    private function formatPersonality(array $personality): string
    {
        $tone = trim((string) ($personality['tone'] ?? ''));
        $style = trim((string) ($personality['response_style'] ?? ''));
        $length = trim((string) ($personality['response_length'] ?? ''));
        $custom = trim((string) ($personality['custom_instructions'] ?? ''));

        if ($tone === '' && $style === '' && $length === '' && $custom === '') {
            return '';
        }

        $lines = ['Style guidance (affects tone/phrasing only — never overrides the rules or verified data above):'];
        if ($tone !== '') {
            $lines[] = "- Tone: {$tone}";
        }
        if ($style !== '') {
            $lines[] = "- Response style: {$style}";
        }
        if ($length !== '') {
            $lines[] = "- Response length: {$length}";
        }
        if ($custom !== '') {
            $lines[] = "- Additional instructions: {$custom}";
        }

        return implode("\n", $lines);
    }

    private function formatBirthDetails(?string $birthDate, ?string $birthTime, ?string $birthPlace): string
    {
        return sprintf(
            'DOB %s, Time %s, Place %s',
            $birthDate ?: 'unavailable',
            $birthTime ?: 'unavailable',
            $birthPlace ?: 'unavailable'
        );
    }

    private function formatVerifiedData(array $data): string
    {
        $parts = [];

        $parts[] = '- Rashi (Moon sign): ' . ($data['rashi'] ?? 'unavailable');
        $parts[] = '- Nakshatra: ' . ($data['nakshatra'] ?? 'unavailable') . (isset($data['nakshatra_pada']) ? ' (Pada ' . $data['nakshatra_pada'] . ')' : '');
        $parts[] = '- Lagna (Ascendant): ' . ($data['lagna'] ?? 'unavailable');
        $parts[] = '- Sun sign: ' . ($data['planets']['Sun']['sign'] ?? 'unavailable');

        if (!empty($data['planets'])) {
            $planetLines = [];
            foreach ($data['planets'] as $name => $info) {
                $degree = isset($info['degree']) ? ', ' . round((float) $info['degree'], 2) . '°' : '';
                $nakshatra = !empty($info['nakshatra']) ? ', Nakshatra ' . $info['nakshatra'] . (isset($info['nakshatra_pada']) ? ' pada ' . $info['nakshatra_pada'] : '') : '';
                $planetLines[] = "{$name} in {$info['sign']} (House {$info['house']}{$degree}{$nakshatra})";
            }
            $parts[] = '- Planetary positions (D1/Rasi, sidereal, whole-sign houses): ' . implode(', ', $planetLines);
        } else {
            $parts[] = '- Planetary positions: unavailable';
        }

        $parts[] = '- Dasha (Vimshottari): ' . (!empty($data['dasha']) ? $this->formatDasha($data['dasha']) : 'unavailable');
        $parts[] = '- Dosha (incl. Manglik): ' . (!empty($data['dosha']) ? json_encode($data['dosha']) : 'unavailable');

        if (!empty($data['panchang'])) {
            $parts[] = '- Panchang: ' . json_encode($data['panchang']);
        }

        return implode("\n", $parts);
    }

    /**
     * The API returns each Mahadasha/Antardasha as a bare list of END dates;
     * handed to the model raw, it misread them (named an already-finished
     * Mahadasha as "current"). So the current periods are worked out here,
     * strictly from the API's own dates, and today's date is stated. Falls
     * back to the raw JSON if the response is not in the expected shape.
     */
    private function formatDasha(array $dasha): string
    {
        try {
            if (($dasha['maha_dasha']['source'] ?? null) === 'astrologyapi') {
                return $this->formatAstrologyApiDasha($dasha);
            }

            $maha = $dasha['maha_dasha'] ?? [];
            $names = $maha['mahadasha'] ?? [];
            $ends = $maha['mahadasha_order'] ?? [];
            $antar = $dasha['antar_dasha'] ?? [];
            $antarNames = $antar['antardashas'] ?? [];
            $antarEnds = $antar['antardasha_order'] ?? [];
            if (!$names || count($names) !== count($ends)) {
                return json_encode($dasha);
            }

            $today = new \DateTimeImmutable('today', new \DateTimeZone('Asia/Kolkata'));
            $fmt = fn (string $d) => (new \DateTimeImmutable($d))->format('Y-m-d');
            $out = ["today's date is " . $today->format('Y-m-d') . '; each period below is given with its END date'];

            $timeline = [];
            foreach ($names as $i => $name) {
                $timeline[] = "{$name} until " . $fmt($ends[$i]);
            }
            $out[] = 'Mahadasha timeline: ' . implode(', ', $timeline);

            foreach ($names as $i => $name) {
                if (new \DateTimeImmutable($ends[$i]) < $today) {
                    continue;
                }
                $start = $i > 0 ? $fmt($ends[$i - 1]) : ($maha['dasha_start_date'] ? $fmt($maha['dasha_start_date']) : 'birth');
                $out[] = "CURRENT Mahadasha: {$name} ({$start} to " . $fmt($ends[$i]) . ')';

                if (!empty($antarNames[$i]) && count($antarNames[$i]) === count($antarEnds[$i] ?? [])) {
                    $upcoming = [];
                    foreach ($antarNames[$i] as $j => $label) {
                        $end = new \DateTimeImmutable($antarEnds[$i][$j]);
                        if ($end < $today) {
                            continue;
                        }
                        $upcoming[] = $label . ' until ' . $end->format('Y-m-d');
                    }
                    if ($upcoming) {
                        $out[] = 'CURRENT Antardasha: ' . $upcoming[0];
                        $out[] = 'Following Antardashas in this Mahadasha: ' . implode(', ', array_slice($upcoming, 1, 5));
                    }
                }
                break;
            }

            return implode("\n  ", $out);
        } catch (\Throwable $e) {
            return json_encode($dasha);
        }
    }

    /**
     * AstrologyAPI.com dasha: real start/end datetimes per period, so the
     * current Mahadasha/Antardasha/Pratyantar (Paryantar) are picked by
     * comparing today's date with each period — nothing is inferred by the model.
     */
    private function formatAstrologyApiDasha(array $dasha): string
    {
        $today = new \DateTimeImmutable('now', new \DateTimeZone('Asia/Kolkata'));
        $fmt = fn (string $d) => (new \DateTimeImmutable($d))->format('Y-m-d');
        $range = fn (array $p) => "{$p['planet']} ({$fmt($p['start'])} to {$fmt($p['end'])})";
        $current = function (array $periods) use ($today) {
            foreach ($periods as $p) {
                if (new \DateTimeImmutable($p['start']) <= $today && $today < new \DateTimeImmutable($p['end'])) {
                    return $p;
                }
            }
            return null;
        };

        $major = $dasha['maha_dasha']['major'] ?? [];
        $out = ["today's date is " . $today->format('Y-m-d') . '; every period below carries its own start and end date'];
        $out[] = 'Mahadasha timeline: ' . implode(', ', array_map($range, $major));

        $levels = [
            'CURRENT Mahadasha' => $major,
            'CURRENT Antardasha' => $dasha['antar_dasha']['minor'] ?? [],
            'CURRENT Pratyantar/Paryantar Dasha' => $dasha['antar_dasha']['sub_minor'] ?? [],
            'CURRENT Sookshma Dasha' => $dasha['antar_dasha']['sub_sub_minor'] ?? [],
        ];
        foreach ($levels as $label => $periods) {
            if ($p = $current($periods)) {
                $out[] = "{$label}: " . $range($p);
            }
        }

        $antar = $dasha['antar_dasha']['minor'] ?? [];
        if ($antar) {
            $out[] = 'Antardashas of the current Mahadasha: ' . implode(', ', array_map($range, $antar));
        }
        $paryantar = $dasha['antar_dasha']['sub_minor'] ?? [];
        if ($paryantar) {
            $out[] = 'Pratyantar/Paryantar Dashas of the current Antardasha: ' . implode(', ', array_map($range, $paryantar));
        }

        return implode("\n  ", $out);
    }
}
