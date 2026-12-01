<?php

namespace App\Services;

use App\Models\AdminModel\SystemFlag;
use GuzzleHttp\Client;
use Exception;
use App\Models\AiAstrologerModel\AiAstrologer;
use App\Models\AiAstrologerModel\AiConversation;
use App\Models\AiAstrologerModel\AiMessage;
use App\Models\User;
use App\Services\Astrology\AstrologyContextBuilder;
use App\Services\Astrology\AstrologyQueryRouter;
use App\Services\Astrology\VedicAstrologyNormalizer;
use App\Services\Astrology\AstrologyProviderFactory;
use Carbon\Carbon;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;

class OpenAIService
{
    protected $client;
    protected $apiKey;

    private const VEDIC_UNAVAILABLE_MESSAGE = "I'm currently unable to retrieve your verified astrology information. Please try again shortly.";
    private const INCOMPLETE_BIRTH_DATA_MESSAGE = 'Please complete your date of birth, birth time and birth place so I can check your astrology details accurately.';
    private const AI_DISABLED_MESSAGE = 'AI Astrologer chat is temporarily unavailable. Please try again shortly.';

    private ?array $aiConfig = null;

    public function __construct()
    {
        $this->client = new Client();
        $api_key=SystemFlag::where('name','OpenAiKey')->first();
        $this->apiKey = $api_key->value;
        if (!$this->apiKey) {
            \Log::error('OpenAI API Key not found');
            throw new Exception('API Key not found.');
        }
    }

    public function askChatGPT($message, $astrologerId, bool $isGreeting = false, ?string $language = null)
    {
        if (!$this->aiConfig()['enabled']) {
            return self::AI_DISABLED_MESSAGE;
        }

        $astrologer = AiAstrologer::find($astrologerId);
        if (!$astrologer || !$astrologer->isActive) {
            return 'This AI Astrologer is currently unavailable.';
        }

        $userId = $this->resolveCustomerId();
        $user = User::where('id', $userId)->select(['id', 'name', 'birthDate', 'birthTime', 'birthPlace'])->first();

        return $this->processChat($user, $message, $astrologer, 200, $isGreeting, $language);
    }

    public function askChatGPTMaster($message, bool $isGreeting = false, ?string $language = null)
    {
        if (!$this->aiConfig()['enabled']) {
            return self::AI_DISABLED_MESSAGE;
        }

        $astrologer = AiAstrologer::where('type','master')->first();
        $userId = $this->resolveCustomerId();
        $user = User::where('id', $userId)->select(['id', 'name', 'birthDate', 'birthTime', 'birthPlace'])->first();

        return $this->processChat($user, $message, $astrologer, 350, $isGreeting, $language);
    }

    /**
     * Shared by askChatGPT/askChatGPTMaster (Phase 3): resolves/creates the
     * conversation, persists the customer message, runs the existing Phase 1
     * grounding pipeline (now conversation-aware), calls OpenAI, and persists
     * the AI response with its status/tokens/timing — then returns the same
     * plain string the two public methods always returned, so none of their
     * callers (web, mobile, master bot) need to change.
     */
    private function processChat(User $user, string $message, ?AiAstrologer $astrologer, int $defaultMaxTokens, bool $isGreeting = false, ?string $language = null): string
    {
        $astrologerId = $astrologer->id ?? 0;
        // Language the customer picked in the site's language dropdown
        // (null = none sent, keep the legacy "match the customer's message"
        // behaviour). Resolved to a display name via the languages table.
        $languageName = $this->resolveLanguageName($language);
        $assistantContent = $this->buildSystemPrompt($astrologer, $languageName);

        $conversation = $this->getOrCreateConversation($user->id, $astrologerId);
        $memory = $this->conversationMemory($conversation);
        $history = $this->recentConversationHistory($conversation->id, $memory['include_assistant'] ? 8 : 6);
        // The auto-greeting request ("Send me a greeting. My name is ...") is an
        // internal trigger, not something the customer typed — persisting it as a
        // 'customer' message meant it got replayed verbatim as chat history on the
        // customer's next visit, looking like a stray message they'd sent.
        if (!$isGreeting) {
            $this->recordMessage($conversation->id, $user->id, $astrologerId, 'customer', $message, 'completed');
        }
        $aiMessageId = $this->recordMessage($conversation->id, $user->id, $astrologerId, 'ai', '', 'processing');

        // Astrologers with a configured provider (AstroDev -> vedic, AstroDev Guru
        // -> astrologyapi) get plain small talk answered locally; everything else
        // goes through the grounded pipeline below, same as the Master bot.
        if ($astrologer && $astrologer->type !== 'master' && !empty($astrologer->astrology_provider)) {
            // Both providers' native chat products (VedicAstroAPI chat-lite,
            // AstrologyAPI "Personalized Astro Chat") run their own LLM and
            // gave wrong charts / 401s. Every provider-backed astrologer now
            // uses the grounded pipeline below: the astrologer's own provider
            // supplies the deterministic chart (resolveAstrologyContext() ->
            // AstrologyProviderFactory::make($astrologer->astrology_provider)),
            // OpenAI only interprets it. Plain small talk is still answered
            // locally without any API call.
            // The canned replies are English-only, so for any other selected
            // language let the model answer (it receives the language rule).
            $smallTalk = $this->isEnglishOrUnset($languageName)
                ? $this->localSmallTalkReply($user, $message, $astrologer, $aiMessageId, $history, microtime(true))
                : null;
            if ($smallTalk !== null) {
                return $smallTalk;
            }
        }

        $resolved = $this->resolveAstrologyContext($user, $message, $astrologerId, $astrologer, $history, $memory);
        if ($resolved['shortCircuit'] !== null) {
            $this->finalizeMessage($aiMessageId, 'failed', $resolved['shortCircuit'], [], $resolved['errorCode']);
            return $resolved['shortCircuit'];
        }
        $finalMessage = $resolved['finalMessage'];
        if ($languageName !== null) {
            // Repeated at the end of the user turn, where models weight it
            // most, so chart context/history in other languages can't pull
            // the reply into a mix.
            $finalMessage .= "\n\n" . $this->languageRule($languageName);
        }

        $startedAt = microtime(true);
        try {
            $response = $this->client->post('https://api.openai.com/v1/chat/completions', [

                'headers' => [
                    'Authorization' => 'Bearer ' . $this->apiKey,
                    'Content-Type'  => 'application/json',
                ],
                'json' => [
                    'model' => $this->aiConfig()['model'],
                    'messages' => [
                        ['role' => 'system', 'content' => $assistantContent],
                        ['role' => 'user', 'content' => $finalMessage],
                    ],
                    'max_tokens' => $this->maxTokensFor($astrologer, $defaultMaxTokens) * ($this->isEnglishOrUnset($languageName) ? 1 : 3),
                    'temperature' => $this->aiConfig()['temperature'],
                    'top_p' => 0.7,
                    'frequency_penalty'=>0,
                    'presence_penalty'=>0,
                ],
            ]);

            $data = json_decode($response->getBody(), true);
            $content = $data['choices'][0]['message']['content'] ?? null;
            if ($content === null) {
                throw new Exception('OpenAI response did not include a message.');
            }
            $content = $this->stopAtLastPeriod($content);
            $usage = $data['usage'] ?? [];

            $this->finalizeMessage($aiMessageId, 'completed', $content, [
                'provider' => $this->aiConfig()['provider'],
                'model' => $this->aiConfig()['model'],
                'input_tokens' => $usage['prompt_tokens'] ?? null,
                'output_tokens' => $usage['completion_tokens'] ?? null,
                'total_tokens' => $usage['total_tokens'] ?? null,
                'response_time' => (int) round((microtime(true) - $startedAt) * 1000),
            ], null);

            return $content;
        } catch (\GuzzleHttp\Exception\RequestException $e) {
            Log::error('OpenAIService: OpenAI request failed.', ['error' => $e->getMessage()]);
            $safe = 'I could not process your request right now. Please try again shortly.';
            $this->finalizeMessage($aiMessageId, 'failed', $safe, [
                'response_time' => (int) round((microtime(true) - $startedAt) * 1000),
            ], 'OPENAI_REQUEST_FAILED');
            return $safe;
        } catch (\Throwable $e) {
            Log::error('OpenAIService: unexpected error.', ['error' => $e->getMessage()]);
            $safe = 'Something went wrong while processing your request. Please try again.';
            $this->finalizeMessage($aiMessageId, 'failed', $safe, [
                'response_time' => (int) round((microtime(true) - $startedAt) * 1000),
            ], 'OPENAI_UNEXPECTED_ERROR');
            return $safe;
        }
    }

    /**
     * Finds the customer's currently-open conversation with this astrologer,
     * or starts a new one. Reused across page loads/messages so "reopening a
     * conversation" (Phase 3) means resuming the same row, not creating a
     * new one on every message.
     */
    private function getOrCreateConversation(int $customerId, int $astrologerId): AiConversation
    {
        $conversation = AiConversation::where('customer_id', $customerId)
            ->where('ai_astrologer_id', $astrologerId)
            ->where('status', 'active')
            ->latest('id')
            ->first();

        if ($conversation) {
            return $conversation;
        }

        return AiConversation::create([
            'customer_id' => $customerId,
            'ai_astrologer_id' => $astrologerId,
            'status' => 'active',
            'started_at' => now(),
        ]);
    }

    /**
     * Last few completed turns of the conversation, oldest first — used only
     * as conversational context (Phase 3 section 5), never as a source of
     * astrology facts, and fetched BEFORE the current message is inserted so
     * it never duplicates the question being asked right now.
     */
    private function recentConversationHistory(int $conversationId, int $limit = 6): array
    {
        $messages = AiMessage::where('conversation_id', $conversationId)
            ->where('status', 'completed')
            ->latest('id')
            ->limit($limit)
            ->get(['sender_type', 'message'])
            ->reverse();

        return $messages->map(fn ($m) => ['role' => $m->sender_type === 'ai' ? 'ai' : 'customer', 'message' => $m->message])->values()->all();
    }

    /**
     * Conversational memory for the current conversation: its rolling summary (if one was
     * built) and whether the customer is continuing an earlier chat (then the astrologer's
     * recent replies are replayed too). Pure conversation memory — verified birth/chart
     * data is always resolved separately and takes priority.
     *
     * @return array{summary: ?string, include_assistant: bool}
     */
    private function conversationMemory(AiConversation $conversation): array
    {
        $summary = null;
        $includeAssistant = false;
        try {
            $summary = DB::table('ai_conversation_summaries')->where('conversation_id', $conversation->id)->value('summary') ?: null;
            // More than one paid session on this conversation = the customer chose to continue it.
            $includeAssistant = DB::table('ai_chat_sessions')->where('conversation_id', $conversation->id)->count() > 1;
        } catch (\Throwable $e) {
            Log::warning('OpenAIService: conversation memory unavailable.', ['error' => $e->getMessage()]);
        }

        return ['summary' => $summary, 'include_assistant' => $includeAssistant];
    }

    /**
     * Keeps a short rolling summary of a long conversation so it can be continued later
     * without replaying (or paying for) the whole transcript. Runs when a paid session
     * ends; only calls the model once enough new messages have piled up. The summary is
     * told to leave out astrology placements — those always come from the verified chart.
     */
    public function summarizeConversationIfNeeded(int $conversationId): void
    {
        try {
            if (!$this->aiConfig()['enabled']) {
                return;
            }

            $existing = DB::table('ai_conversation_summaries')->where('conversation_id', $conversationId)->first();
            $afterId = (int) ($existing->last_message_id ?? 0);

            $new = AiMessage::where('conversation_id', $conversationId)
                ->where('status', 'completed')
                ->where('id', '>', $afterId)
                ->orderBy('id')
                ->get(['id', 'sender_type', 'message']);

            // Keep the last 6 messages out of the summary: they are always sent verbatim.
            if ($new->count() < 14) {
                return;
            }
            $toSummarize = $new->slice(0, $new->count() - 6)->take(60);
            $lastId = (int) $toSummarize->last()->id;

            $transcript = $toSummarize->map(function ($m) {
                $who = $m->sender_type === 'ai' ? 'Astrologer' : 'Customer';
                return $who . ': ' . mb_substr(trim((string) $m->message), 0, 500);
            })->implode("\n");

            $prompt = "Update the running summary of a conversation between a customer and an astrologer.\n"
                . "Write at most 150 words, as short bullet points: the topics discussed, what the customer asked or worried about, "
                . "their stated preferences or circumstances, and any advice given.\n"
                . "Do NOT state any astrology facts (Rashi, Lagna, Nakshatra, planetary positions, houses, Dasha, Dosha) — leave them out; they come from a verified chart elsewhere.\n\n"
                . ($existing ? "Previous summary:\n{$existing->summary}\n\n" : '')
                . "New messages:\n{$transcript}";

            $response = $this->client->post('https://api.openai.com/v1/chat/completions', [
                'headers' => ['Authorization' => 'Bearer ' . $this->apiKey, 'Content-Type' => 'application/json'],
                'json' => [
                    'model' => $this->aiConfig()['model'],
                    'messages' => [['role' => 'user', 'content' => $prompt]],
                    'max_tokens' => 300,
                    'temperature' => 0.2,
                ],
                'timeout' => 30,
            ]);
            $data = json_decode($response->getBody(), true);
            $summary = trim((string) ($data['choices'][0]['message']['content'] ?? ''));
            if ($summary === '') {
                return;
            }

            DB::table('ai_conversation_summaries')->updateOrInsert(
                ['conversation_id' => $conversationId],
                ['summary' => $summary, 'last_message_id' => $lastId, 'updated_at' => now(), 'created_at' => $existing->created_at ?? now()]
            );
        } catch (\Throwable $e) {
            // Never let a summary failure affect billing or the chat.
            Log::warning('OpenAIService: conversation summary failed.', ['conversation_id' => $conversationId, 'error' => $e->getMessage()]);
        }
    }

    private function recordMessage(int $conversationId, int $customerId, int $astrologerId, string $senderType, string $message, string $status): int
    {
        return AiMessage::create([
            'conversation_id' => $conversationId,
            'customer_id' => $customerId,
            'ai_astrologer_id' => $astrologerId,
            'sender_type' => $senderType,
            'message' => $message,
            'status' => $status,
        ])->id;
    }

    private function finalizeMessage(int $messageId, string $status, string $message, array $extra, ?string $errorCode): void
    {
        AiMessage::where('id', $messageId)->update(array_merge([
            'status' => $status,
            'message' => $message,
            'error_code' => $errorCode,
        ], $extra));
    }

    /**
     * authcheck() (web session / mobile JWT-in-session) covers the existing
     * callers; Auth::guard('api') is added as a fallback so a stateless
     * Bearer-token API request resolves the same customer id instead of
     * fataling on authcheck()['id'] — this is additive, the original web
     * behavior is unchanged.
     */
    private function resolveCustomerId(): int
    {
        $auth = authcheck();
        if ($auth) {
            return $auth['id'];
        }

        return Auth::guard('api')->user()->id;
    }

    /**
     * Reads the Phase 2 "AI Provider Settings" systemflag rows, falling back
     * to the exact values this service used before those flags existed so
     * behavior never changes unless an admin explicitly edits them.
     */
    private function aiConfig(): array
    {
        if ($this->aiConfig === null) {
            $flags = DB::table('systemflag')
                ->whereIn('name', ['openAiProvider', 'openAiModel', 'openAiTemperature', 'openAiMaxTokens', 'openAiStatus'])
                ->pluck('value', 'name');

            $this->aiConfig = [
                'provider' => $flags['openAiProvider'] ?? 'OpenAI',
                'model' => $flags['openAiModel'] ?? 'gpt-4.1',
                'temperature' => isset($flags['openAiTemperature']) ? (float) $flags['openAiTemperature'] : 0.5,
                'max_tokens' => isset($flags['openAiMaxTokens']) ? (int) $flags['openAiMaxTokens'] : null,
                'enabled' => ($flags['openAiStatus'] ?? '1') == '1',
            ];
        }

        return $this->aiConfig;
    }

    /**
     * response_length (Phase 2 personality field) scales the systemflag/default
     * token budget instead of replacing it outright, so an empty/"Balanced"
     * value keeps existing behavior unchanged.
     */
    private function maxTokensFor(?AiAstrologer $astrologer, int $default): int
    {
        $configured = $this->aiConfig()['max_tokens'];
        $base = $configured ?: $default;

        return match ($astrologer->response_length ?? null) {
            'Short' => (int) round($base * 0.6),
            'Detailed' => (int) round($base * 1.75),
            default => $base,
        };
    }

    /**
     * Combines the astrologer's existing system_intruction with the Phase 2
     * personality fields (tone/response style/custom instructions/languages).
     * Empty personality fields fall back to the existing default behavior.
     */
    private function buildSystemPrompt(?AiAstrologer $astrologer, ?string $languageName = null): string
    {
        $base = $astrologer?->system_intruction;
        if (empty($base)) {
            $base = "You are an experienced astrologer. Your role is to provide insightful and personalized
          astrological readings based on users' birth details. Use your knowledge of astrology to interpret planetary
           positions, aspects, and transits to help users understand their past, present, and future. Be empathetic
            and supportive in your responses.";
        }

        if (!$astrologer) {
            return $languageName !== null ? $base . "\n\n" . $this->languageRule($languageName) : $base;
        }

        $extra = [];
        if (!empty($astrologer->tone)) {
            $extra[] = "Tone: {$astrologer->tone}.";
        }
        if (!empty($astrologer->custom_instructions)) {
            $extra[] = $astrologer->custom_instructions;
        }
        $languageNames = !empty($astrologer->languages) ? $this->languageNames($astrologer->languages) : [];
        // Reply in whichever language the customer actually writes in
        // (Hindi, Hinglish, English, etc.) instead of forcing every reply
        // into one fixed language regardless of how the customer wrote —
        // that read as the bot ignoring the customer. The astrologer's
        // configured languages (if any) are the set it should stay within,
        // not a single language to force onto every reply.
        $extra[] = $languageName !== null
            ? $this->languageRule($languageName)
            : ($languageNames
            ? 'Reply in the same language the customer used in their message, choosing from the languages you support: ' . implode(', ', $languageNames) . '. If their message mixes languages (e.g. Hinglish), match that style.'
            : 'Reply in the same language the customer used in their message (e.g. Hindi, Hinglish, English) — never switch to a different language than the one they wrote in.');

        return $extra ? $base . "\n\n" . implode("\n", $extra) : $base;
    }

    /**
     * Maps the language code sent by the front end (the site dropdown's
     * Google Translate code: en, hi, ta, te, ...) to its name via the
     * languages table. Unknown/missing codes return null.
     */
    private function resolveLanguageName(?string $code): ?string
    {
        $code = strtolower(trim((string) $code));
        if ($code === '' || !preg_match('/^[a-z]{2,3}(-[a-z]{2,4})?$/', $code)) {
            return null;
        }

        $name = DB::table('languages')->whereRaw('LOWER(languageCode) = ?', [$code])->value('languageName');

        return $name ?: null;
    }

    private function isEnglishOrUnset(?string $languageName): bool
    {
        return $languageName === null || $languageName === 'English';
    }

    private function languageRule(string $languageName): string
    {
        return "LANGUAGE RULE: The customer selected {$languageName}. Write your ENTIRE reply in {$languageName} only, using its native script. "
            . "Do not mix in any other language or script (no English or Hinglish words, except unavoidable proper nouns, "
            . "and planet/sign names should be written in {$languageName}). This applies even if the customer's message or earlier chat turns were in a different language.";
    }

    private function languageNames(string $csvIds): array
    {
        $ids = array_filter(array_map('trim', explode(',', $csvIds)));
        if (!$ids) {
            return [];
        }

        return DB::table('languages')->whereIn('id', $ids)->pluck('languageName')->all();
    }

    /**
     * Devanagari script, or Hindi written in Roman letters ("Hinglish") —
     * detected by common Hindi function words that rarely appear in
     * English, so an English sentence that happens to contain "hai" as
     * part of another word isn't misflagged. Used to *tell* the native
     * provider which language to reply in (see processChatViaNativeProvider)
     * rather than asking it to detect the language itself, which this
     * particular API follows inconsistently.
     */
    private function detectsHindi(string $message): bool
    {
        if (preg_match('/\p{Devanagari}/u', $message)) {
            return true;
        }

        $hindiWords = [
            'hai', 'hoga', 'hogi', 'honge', 'kab', 'kya', 'kyun', 'kyu', 'kaise',
            'kaisa', 'kaisi', 'kaun', 'kahan', 'mera', 'meri', 'mujhe', 'muje',
            'aap', 'apka', 'apki', 'tumhara', 'shaadi', 'shadi', 'vivah',
            'naukri', 'paisa', 'paise', 'rahega', 'rahegi', 'batao', 'bataiye',
            'namaste', 'namaskar', 'dhanyavad', 'shukriya', 'acha', 'theek',
            'nahi', 'haan', 'karo', 'karen', 'chahiye',
        ];

        $words = preg_split('/\s+/', mb_strtolower(trim($message)), -1, PREG_SPLIT_NO_EMPTY);
        foreach ($words as $word) {
            $word = preg_replace('/[^\p{L}]/u', '', $word);
            if ($word !== '' && in_array($word, $hindiWords, true)) {
                return true;
            }
        }

        return false;
    }

    /**
     * AstroDev / AstroDev Guru path: the astrologer's own configured provider
     * (VedicAstroAPI or AstrologyAPI) does its own chart lookup + LLM
     * reasoning in one call, so this bypasses resolveAstrologyContext() and
     * the OpenAI request entirely. Mirrors the same incomplete-birth-data
     * short-circuit and message bookkeeping as the OpenAI path so behavior
     * looks identical to the customer either way.
     */
    /**
     * Single source of truth for a customer's birth data (Part 3 of the
     * audit): previously, DOB/time/place came from the `users` table while
     * latitude/longitude/timezone came separately from the customer's latest
     * `intakeform` row. Those two rows can drift out of sync — e.g. a user
     * edits their profile DOB on My Account without the intake form being
     * re-geocoded, or vice versa — silently producing a chart for a
     * birth-date-and-place combination that was never actually submitted
     * together. The intake form is geocoded specifically for ITS OWN
     * birthDate/birthTime/birthPlace, so once one exists, every field is
     * taken from that single row instead of being split across two tables.
     */
    private function resolveNormalizedBirthData(User $user): ?array
    {
        $intake = DB::table('intakeform')->where('userId', $user->id)->latest()->first();

        if (!$intake || $intake->latitude === null || $intake->longitude === null || !$intake->timezone) {
            return null;
        }

        $birthDate = $intake->birthDate ?: $user->birthDate;
        $birthTime = $intake->birthTime ?: $user->birthTime;
        $birthPlace = $intake->birthPlace ?: $user->birthPlace;

        if (!$birthDate || !$birthTime || !$birthPlace) {
            return null;
        }

        try {
            $dob = Carbon::parse($birthDate)->format('d/m/Y');
            $tob = Carbon::parse($birthTime)->format('H:i');
        } catch (\Throwable $e) {
            Log::warning('OpenAIService: stored birth date/time could not be parsed.', ['user_id' => $user->id]);
            return null;
        }

        $genderRow = DB::table('users')->where('id', $user->id)->select('gender')->first();

        return [
            'name' => $user->name,
            'dob' => $dob,
            'tob' => $tob,
            'lat' => $intake->latitude,
            'lon' => $intake->longitude,
            'tz' => $intake->timezone,
            'gender' => $genderRow->gender ?? 'male',
            'place' => $birthPlace,
            'country' => 'India',
        ];
    }

    private function processChatViaNativeProvider(User $user, string $message, AiAstrologer $astrologer, AiConversation $conversation, int $aiMessageId, array $history): string
    {
        $startedAt = microtime(true);

        $smallTalk = $this->localSmallTalkReply($user, $message, $astrologer, $aiMessageId, $history, $startedAt);
        if ($smallTalk !== null) {
            return $smallTalk;
        }

        return $this->nativeProviderChat($user, $message, $astrologer, $conversation, $aiMessageId, $history, $startedAt);
    }

    /**
     * A plain "Hi"/"Namaste" sent to VedicAstroAPI's chat-lite (and
     * AstrologyAPI's chat) reliably comes back as a full Panchang table
     * plus a month of auspicious-date listings — the model appears to
     * treat any vague prompt as "give me today's panchang" by default,
     * and it does not respect a length/topic instruction folded into the
     * prompt (tested directly against the API). Greetings never need
     * real chart data anyway, so skip the paid API call entirely for
     * them and reply locally instead. Returns null for a real question.
     */
    private function localSmallTalkReply(User $user, string $message, AiAstrologer $astrologer, int $aiMessageId, array $history, float $startedAt): ?string
    {
        $route = (new AstrologyQueryRouter())->route($message);
        if ($route['is_general']) {
            // Only a brand-new conversation (no prior messages) gets the
            // self-introduction. The same small-talk classification also
            // fires mid-conversation (e.g. "thanks" after a real answer, or
            // "hello" again later) — each general_type gets a reply that
            // actually fits it instead of every one of them getting the
            // same "You're welcome", which read as a broken non-sequitur
            // when the message was actually "Hello" or "Bye".
            $greeting = empty($history)
                ? "Hello {$user->name}! I'm {$astrologer->name}, your Vedic astrologer. Ask me about your career, relationships, health, or anything else on your chart — I'm here to help."
                : match ($route['general_type']) {
                    'thanks' => "You're welcome! Feel free to ask me anything else about your career, relationships, health, or chart.",
                    'bye' => "Take care, {$user->name}! Come back anytime you have a question about your chart.",
                    'howareyou' => "I'm doing well, thank you! How can I help you with your chart today?",
                    'ack' => "Alright! Let me know if you'd like to ask about your career, relationships, health, or chart.",
                    default => "Hello again, {$user->name}! What would you like to know about your chart?",
                };
            $this->finalizeMessage($aiMessageId, 'completed', $greeting, [
                'provider' => $astrologer->astrology_provider,
                'response_time' => (int) round((microtime(true) - $startedAt) * 1000),
            ], null);
            return $greeting;
        }

        return null;
    }

    private function nativeProviderChat(User $user, string $message, AiAstrologer $astrologer, AiConversation $conversation, int $aiMessageId, array $history, float $startedAt): string
    {
        $birthData = $this->resolveNormalizedBirthData($user);
        if ($birthData === null) {
            $this->finalizeMessage($aiMessageId, 'failed', self::INCOMPLETE_BIRTH_DATA_MESSAGE, [], 'INCOMPLETE_BIRTH_DATA');
            return self::INCOMPLETE_BIRTH_DATA_MESSAGE;
        }

        Log::info('AI chat: normalized birth data resolved.', [
            'user_id' => $user->id,
            'astrologer_id' => $astrologer->id,
            'provider' => $astrologer->astrology_provider,
            'birth_data' => array_merge($birthData, ['name' => '[redacted]']),
        ]);

        // Unlike the OpenAI path, these native chat endpoints have no
        // max_tokens-style parameter — a vague question ("tell me more")
        // can otherwise return a huge, multi-topic dump (e.g. a full
        // Panchang table for the next two weeks). Fold the astrologer's
        // existing response_length admin setting into the prompt itself so
        // length is still under the same control as before.
        $wordLimit = match ($astrologer->response_length ?? null) {
            'Short' => 80,
            'Detailed' => 250,
            default => 130,
        };
        // Detecting the language ourselves and simply *telling* the model
        // which one to use is far more reliable than asking it to detect
        // the language and comply in the same step — this native API's
        // instruction-following is weak (see note above on word limits),
        // and letting it "decide" was seen picking Tamil for a plain
        // English message, or English for a Hindi one, inconsistently
        // across otherwise-identical requests.
        $isHindi = $this->detectsHindi($message);
        $lang = $isHindi ? 'hi' : 'en';
        $languageInstruction = $isHindi
            ? 'The customer wrote this message in Hindi. Reply only in Hindi (Devanagari script).'
            : 'The customer wrote this message in English. Reply only in English.';
        $promptWithLengthGuidance = $message . "\n\n(Answer only what was asked, in at most {$wordLimit} words. Do not add unrelated topics or extra tables unless specifically asked. {$languageInstruction} Never reply in Tamil, Telugu, Malayalam, Kannada, or any other language.)";

        $provider = AstrologyProviderFactory::make($astrologer->astrology_provider);
        // Passing $lang as its own field (not just folded into the prompt
        // text) — see AstrologyProviderInterface::chat() — is the more
        // reliable signal; the in-prompt instruction above is kept as a
        // second, redundant nudge in case a provider ignores the field.
        $result = $provider->chat($promptWithLengthGuidance, $birthData, $history, $conversation->provider_session_id, $lang);

        $responseTimeMs = (int) round((microtime(true) - $startedAt) * 1000);

        if ($result === null || empty($result['text'])) {
            $safe = 'I could not process your request right now. Please try again shortly.';
            $this->finalizeMessage($aiMessageId, 'failed', $safe, ['response_time' => $responseTimeMs], 'NATIVE_PROVIDER_CHAT_FAILED');
            return $safe;
        }

        if (!empty($result['sessionId']) && $result['sessionId'] !== $conversation->provider_session_id) {
            $conversation->update(['provider_session_id' => $result['sessionId']]);
        }

        $this->finalizeMessage($aiMessageId, 'completed', $result['text'], [
            'provider' => $astrologer->astrology_provider,
            'response_time' => $responseTimeMs,
        ], null);

        return $result['text'];
    }

    /**
     * Vedic API grounding pipeline: User Message -> customer/birth details ->
     * AstrologyQueryRouter -> VedicAstrologyProvider -> VedicAstrologyNormalizer
     * -> AstrologyContextBuilder. Never lets OpenAI see a message without
     * either verified data or an explicit "unavailable" marker — it never
     * guesses astrology facts itself.
     *
     * @param array<int, array{role: string, message: string}> $history Recent prior turns (Phase 3), oldest first.
     * @return array{shortCircuit: ?string, finalMessage: ?string, errorCode: ?string}
     */
    private function resolveAstrologyContext(User $user, string $message, $astrologerId, ?AiAstrologer $astrologer = null, array $history = [], array $memory = []): array
    {
        $startedAt = microtime(true);
        $route = (new AstrologyQueryRouter())->route($message);

        if ($route['is_general']) {
            Log::info('AI astrologer query: general conversation, Vedic API skipped.', [
                'user_id' => $user->id,
                'astrologer_id' => $astrologerId,
            ]);

            $historyPrefix = '';
            if (!empty($memory['summary'])) {
                $historyPrefix .= "Summary of the earlier part of this conversation (memory only, not a source of astrology facts): {$memory['summary']}\n";
            }
            // The customer's verified birth details are on file; say so even on a plain
            // follow-up, otherwise the model asks for the date of birth again.
            $profile = $this->resolveNormalizedBirthData($user);
            if ($profile !== null) {
                $historyPrefix .= "Customer's verified birth details on file (never ask for them again): DOB {$profile['dob']}, Time {$profile['tob']}, Place {$profile['place']}.\n";
            }
            foreach ($history as $turn) {
                $role = $turn['role'] === 'ai' ? 'AI' : 'Customer';
                $historyPrefix .= "{$role}: {$turn['message']}\n";
            }

            return [
                'shortCircuit' => null,
                'finalMessage' => $historyPrefix . "Customer name: {$user->name}. {$message}",
                'errorCode' => null,
            ];
        }

        $birthData = $this->resolveNormalizedBirthData($user);
        if ($birthData === null) {
            Log::info('AI astrologer query: incomplete/mismatched birth details, Vedic API not called.', [
                'user_id' => $user->id,
                'astrologer_id' => $astrologerId,
                'query_type' => $route['needs'],
            ]);

            return ['shortCircuit' => self::INCOMPLETE_BIRTH_DATA_MESSAGE, 'finalMessage' => null, 'errorCode' => 'INCOMPLETE_BIRTH_DATA'];
        }

        $dob = $birthData['dob'];
        $tob = $birthData['tob'];
        $lat = $birthData['lat'];
        $lon = $birthData['lon'];
        $tz = $birthData['tz'];

        $needs = $route['needs'];
        // Each AI Astrologer can be configured (admin panel) to use its own
        // provider; astrologers without an explicit choice (and the Master
        // bot, which has no such field) fall back to the global systemflag.
        $providerName = $astrologer?->astrology_provider;
        $provider = AstrologyProviderFactory::make($providerName);

        $needsPlanetDetails = array_intersect($needs, ['rashi', 'nakshatra', 'lagna', 'planets', 'houses']) !== [];
        $planetDetails = $needsPlanetDetails ? $provider->getPlanetDetails($dob, $tob, (string) $tz, $lat, $lon) : null;
        $dasha = in_array('dasha', $needs, true) ? $provider->getDasha($dob, $tob, (string) $tz, $lat, $lon) : null;
        $dosha = in_array('dosha', $needs, true) ? $provider->getDosha($dob, $tob, (string) $tz, $lat, $lon) : null;

        // If the primary provider couldn't supply something the question
        // needs (e.g. a plan-restricted endpoint), and an admin has opted
        // into fallback, retry just the missing pieces with the other
        // configured provider — never called unless the primary already failed.
        $fallbackProvider = AstrologyProviderFactory::fallback($providerName);
        if ($fallbackProvider) {
            if ($needsPlanetDetails && $planetDetails === null) {
                $planetDetails = $fallbackProvider->getPlanetDetails($dob, $tob, (string) $tz, $lat, $lon);
            }
            if (in_array('dasha', $needs, true) && $dasha === null) {
                $dasha = $fallbackProvider->getDasha($dob, $tob, (string) $tz, $lat, $lon);
            }
            if (in_array('dosha', $needs, true) && $dosha === null) {
                $dosha = $fallbackProvider->getDosha($dob, $tob, (string) $tz, $lat, $lon);
            }
        }

        $responseTimeMs = (int) ((microtime(true) - $startedAt) * 1000);
        $vedicSucceeded = $planetDetails !== null || $dasha !== null || $dosha !== null;

        Log::info('AI astrologer query processed.', [
            'user_id' => $user->id,
            'astrologer_id' => $astrologerId,
            'query_type' => $needs,
            'vedic_api_success' => $vedicSucceeded,
            'response_time_ms' => $responseTimeMs,
        ]);

        if (!$vedicSucceeded) {
            return ['shortCircuit' => self::VEDIC_UNAVAILABLE_MESSAGE, 'finalMessage' => null, 'errorCode' => 'VEDIC_API_UNAVAILABLE'];
        }

        $normalized = (new VedicAstrologyNormalizer())->normalize($planetDetails, $dasha, $dosha, null);

        // Use the SAME normalized birth data that produced the chart facts
        // above — telling the AI a different birthDate/birthPlace than the
        // one the chart was actually calculated for was the other half of
        // the "wrong astrology details" bug (data correct, description of
        // it inconsistent).
        $context = (new AstrologyContextBuilder())->build(
            $birthData['name'],
            $birthData['dob'],
            $birthData['tob'],
            $birthData['place'],
            $normalized,
            $message,
            [
                'tone' => $astrologer?->tone,
                'response_style' => $astrologer?->response_style,
                'response_length' => $astrologer?->response_length,
                'custom_instructions' => $astrologer?->custom_instructions,
            ],
            $history,
            $memory
        );

        return ['shortCircuit' => null, 'finalMessage' => $context, 'errorCode' => null];
    }

    private function stopAtLastPeriod($content)
    {
        // Trim any extra spaces from the response
        $content = trim($content);

        // Find the position of the last sentence end: "." or the Devanagari
        // danda "।" (Hindi replies were being cut mid-word because only "."
        // was recognised).
        $lastPeriodPos = max(
            (int) mb_strrpos($content, '.', 0, 'UTF-8'),
            (int) mb_strrpos($content, '।', 0, 'UTF-8')
        );

        // If a sentence end is found, truncate everything after it
        if ($lastPeriodPos > 0) {
            $content = mb_substr($content, 0, $lastPeriodPos + 1, 'UTF-8');
        }

        // Return the trimmed content
        return $content;
    }


}
