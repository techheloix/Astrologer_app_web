<?php

namespace App\Services\Astrology;

/**
 * Contract for a Vedic astrology data source. Every method returns the raw
 * decoded API response (or null when the data is unavailable) — callers must
 * run the result through VedicAstrologyNormalizer before using it, and must
 * never fabricate a value when a method returns null.
 */
interface AstrologyProviderInterface
{
    public function getPlanetDetails(string $dob, string $tob, string $tz, $lat, $lon, string $lang = 'en'): ?array;

    public function getDasha(string $dob, string $tob, string $tz, $lat, $lon, string $lang = 'en'): ?array;

    public function getDosha(string $dob, string $tob, string $tz, $lat, $lon, string $lang = 'en'): ?array;

    public function getPanchang(string $date, string $time, string $tz, $lat, $lon, string $lang = 'en'): ?array;

    public function getMatching(array $boy, array $girl, string $lang = 'en'): ?array;

    /**
     * Send one turn to the provider's own native AI chat endpoint (the
     * provider does its own chart lookup + LLM reasoning — this bypasses the
     * getPlanetDetails/getDasha/getDosha + OpenAI grounding pipeline
     * entirely). Returns null on any failure so the caller can fall back.
     *
     * $birthData: ['name','dob' (DD/MM/YYYY),'tob' (HH:mm),'lat','lon','tz','gender','place','country']
     * $conversationHistory: prior turns, oldest first, each ['role' => 'user'|'model', 'message' => string]
     * $sessionId: the provider's own session/conversation id from a previous
     *             call (null on the first turn) — providers that don't need
     *             one simply ignore it.
     *
     * $lang: 'en' or 'hi' — passed as a structured field on the request
     *        (not just folded into $message) since these native chat
     *        endpoints follow it far more reliably that way than a plain
     *        in-prompt instruction.
     *
     * Returns ['text' => string, 'sessionId' => ?string] on success.
     */
    public function chat(string $message, array $birthData, array $conversationHistory = [], ?string $sessionId = null, string $lang = 'en'): ?array;
}
