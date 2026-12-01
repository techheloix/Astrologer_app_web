<?php

namespace App\Services\Astrology;

/**
 * Server-side, keyword-based router: decides what Vedic data (if any) a
 * customer's free-text question needs. OpenAI is never used for this
 * decision — it only interprets data this router has already fetched.
 */
class AstrologyQueryRouter
{
    // Split by intent (not just one flat "general" bucket) so the reply
    // picked for each one actually fits — "You're welcome" for "thanks" is
    // right, but was wrongly going out for "Hello" too before this split.
    private const GREETING_PHRASES = [
        'hi', 'hii', 'hiii', 'hello', 'hey', 'namaste', 'namaskar',
        'good morning', 'good evening', 'good night',
    ];
    private const THANKS_PHRASES = ['thanks', 'thank you', 'thankyou', 'dhanyavad', 'shukriya'];
    private const ACK_PHRASES = ['ok', 'okay'];
    private const BYE_PHRASES = ['bye'];
    private const HOWAREYOU_PHRASES = ['how are you', 'kaise ho', 'kaisi ho'];

    private const GENERAL_PHRASE_GROUPS = [
        'thanks' => self::THANKS_PHRASES,
        'bye' => self::BYE_PHRASES,
        'howareyou' => self::HOWAREYOU_PHRASES,
        'greeting' => self::GREETING_PHRASES,
        'ack' => self::ACK_PHRASES,
    ];

    private const KEYWORD_MAP = [
        'rashi' => ['rashi', 'raashi', 'zodiac sign', 'moon sign', 'rasi'],
        'nakshatra' => ['nakshatra', 'nakshtra', 'birth star', 'janam nakshatra'],
        'lagna' => ['lagna', 'ascendant', 'lagan'],
        'career' => ['career', 'job', 'naukri', 'profession', 'business', 'kaam', 'vyapar'],
        'marriage' => ['marriage', 'shaadi', 'shadi', 'vivah', 'spouse', 'partner', 'love life'],
        'dasha' => ['dasha', 'mahadasha', 'antardasha', 'antar dasha', 'maha dasha'],
        'dosha' => ['dosha', 'manglik', 'mangal dosh', 'kaalsarp', 'kaal sarp', 'dosh'],
        'kundli' => ['kundli', 'kundali', 'horoscope', 'birth chart', 'janam patri', 'janampatri'],
    ];

    /**
     * @return array{is_general: bool, general_type: ?string, needs: string[]}
     */
    public function route(string $message): array
    {
        $normalized = mb_strtolower(trim($message));
        $normalized = preg_replace('/[^\p{L}\p{N}\s]/u', ' ', $normalized);

        $generalType = $this->generalType($normalized);
        if ($generalType !== null) {
            return ['is_general' => true, 'general_type' => $generalType, 'needs' => []];
        }

        $needs = [];

        foreach (self::KEYWORD_MAP as $topic => $keywords) {
            foreach ($keywords as $keyword) {
                if ($this->matchesKeyword($normalized, $keyword)) {
                    $needs = array_merge($needs, $this->dataNeededFor($topic));
                    continue 2;
                }
            }
        }

        if (empty($needs)) {
            // Astrology-sounding but unmatched question — fetch everything
            // available so OpenAI has verified data to reason from rather
            // than nothing at all, without ever inventing it.
            $needs = ['rashi', 'nakshatra', 'lagna', 'planets', 'dasha', 'dosha'];
        }

        return ['is_general' => false, 'general_type' => null, 'needs' => array_values(array_unique($needs))];
    }

    /**
     * Returns which small-talk category the message matches ('greeting',
     * 'thanks', 'ack', 'bye', 'howareyou'), or null if it's a real question.
     */
    private function generalType(string $normalized): ?string
    {
        if ($normalized === '') {
            return 'greeting';
        }

        // The chat UI auto-sends "Send me a greeting..." the moment a chat
        // page opens — that's small talk, not an astrology question, however
        // many words it has, so it's checked before the short-message rule.
        if (str_starts_with($normalized, 'send me a greeting')) {
            return 'greeting';
        }

        // Short messages (<=4 words) that match a known greeting/small-talk
        // phrase skip the Vedic pipeline; anything longer or unmatched is
        // treated as a real question so we never silently skip a real one.
        if (str_word_count($normalized) > 4) {
            return null;
        }

        $words = preg_split('/\s+/', $normalized, -1, PREG_SPLIT_NO_EMPTY);

        foreach (self::GENERAL_PHRASE_GROUPS as $type => $phrases) {
            if ($this->matchesAnyPhrase($normalized, $words, $phrases)) {
                return $type;
            }
        }

        return null;
    }

    private function matchesAnyPhrase(string $normalized, array $words, array $phrases): bool
    {
        foreach ($phrases as $phrase) {
            // Whole-word/whole-phrase match only — substring matching would
            // wrongly flag words like "Rashi" (contains "hi") as a greeting.
            if (str_contains($phrase, ' ')) {
                if (str_contains($normalized, $phrase)) {
                    return true;
                }
                continue;
            }

            if (in_array($phrase, $words, true)) {
                return true;
            }

            // Typo tolerance (e.g. "Thannks") — a 1-letter slip otherwise
            // sent the message down the real-question path, where a vague/
            // unmatched prompt comes back as a full Panchang dump instead
            // of the short acknowledgment this was clearly meant to get.
            // Only for longer words (>=5 chars): at "hi"/"ok"/"bye" length,
            // a 1-edit match is too likely to be a real, unrelated word.
            if (mb_strlen($phrase) >= 5) {
                foreach ($words as $word) {
                    if (abs(mb_strlen($word) - mb_strlen($phrase)) <= 1
                        && levenshtein($word, $phrase) <= 1) {
                        return true;
                    }
                }
            }
        }

        return false;
    }

    private function matchesKeyword(string $normalized, string $keyword): bool
    {
        if (str_contains($keyword, ' ')) {
            return str_contains($normalized, $keyword);
        }

        return (bool) preg_match('/(?:^|\s)' . preg_quote($keyword, '/') . '(?:$|\s)/u', $normalized);
    }

    private function dataNeededFor(string $topic): array
    {
        return match ($topic) {
            'rashi' => ['rashi'],
            'nakshatra' => ['nakshatra'],
            'lagna' => ['lagna'],
            'career' => ['planets', 'dasha'],
            'marriage' => ['planets', 'houses', 'dasha'],
            'dasha' => ['dasha'],
            'dosha' => ['dosha'],
            'kundli' => ['rashi', 'nakshatra', 'lagna', 'planets', 'dasha', 'dosha'],
            default => [],
        };
    }
}
