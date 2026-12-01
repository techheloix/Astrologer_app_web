<?php

namespace App\Services;

use App\Models\AdminModel\AdminGetCommission;
use App\Models\AiAstrologerModel\AiAstrologer;
use App\Models\AiAstrologerModel\AiChatSession;
use App\Models\AiAstrologerModel\AiConversation;
use App\Models\AiAstrologerModel\AiMessage;
use Carbon\Carbon;
use Illuminate\Database\QueryException;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Str;

/**
 * Single, server-trusted place for AI chat sessions and billing.
 *
 *  - The price always comes from the astrologer's CURRENT configured chat_charge
 *    (nothing is hardcoded) and is frozen on the session row when it is created.
 *  - Duration/time is measured by the server (started_at / validated_till); a
 *    client-reported duration is never used for billing.
 *  - Before a session starts the wallet must cover rate x selected minutes.
 *  - At the end the customer is billed for the minutes actually used
 *    (capped at the selected minutes), exactly once.
 *  - "Continue" re-opens an old conversation but ALWAYS creates a new paid
 *    session; "New chat" creates a new conversation.
 */
class AiChatSessionService
{
    public const FREE_FLAG = 'AiFirstFiveMinFreeChat';
    public const FREE_SECONDS = 300;
    public const MIN_SECONDS = 60;
    public const MAX_SECONDS = 7200;

    // ------------------------------------------------------------------ pricing

    /**
     * @return array{configured_rate: float, rate_per_minute: float, conversion_rate: int, selected_minutes: int, total: float, is_free: bool, balance: float, sufficient: bool}
     */
    public function quote(int $customerId, AiAstrologer $astrologer, int $durationSeconds): array
    {
        $durationSeconds = $this->normalizeDuration($durationSeconds);
        $minutes = intdiv($durationSeconds, 60);
        $configured = (float) $astrologer->chat_charge;
        $conversion = (int) (DB::table('systemflag')->where('name', 'UsdtoInr')->value('value') ?: 1);

        // +91 customers pay the configured (INR) rate; everyone else is charged the
        // same rate converted with the admin's UsdtoInr flag (same as the web chat).
        $isIndia = DB::table('users')->where('id', $customerId)->where('countryCode', '+91')->exists();
        $rate = $isIndia ? $configured : ($conversion > 0 ? $configured / $conversion : $configured);

        $isFree = $this->freeChatAvailable($customerId);
        if ($isFree) {
            $durationSeconds = min($durationSeconds, self::FREE_SECONDS);
            $minutes = intdiv($durationSeconds, 60);
        }

        $total = $isFree ? 0.0 : round($rate * $minutes, 4);
        $balance = (float) (DB::table('user_wallets')->where('userId', $customerId)->value('amount') ?? 0);

        return [
            'configured_rate' => $configured,
            'rate_per_minute' => round($rate, 4),
            'conversion_rate' => $conversion,
            'selected_seconds' => $durationSeconds,
            'selected_minutes' => $minutes,
            'total' => $total,
            'is_free' => $isFree,
            'balance' => $balance,
            'sufficient' => $isFree || $balance + 1e-9 >= $total,
        ];
    }

    /**
     * Admin switch (Settings > "First 5 minutes AI chat free"). A missing row counts as
     * enabled so behaviour is unchanged until the flag row exists.
     */
    public static function freeChatEnabled(): bool
    {
        $flag = DB::table('systemflag')->where('name', self::FREE_FLAG)->value('value');

        return $flag === null || (int) $flag === 1;
    }

    public function freeChatAvailable(int $customerId): bool
    {
        if (!self::freeChatEnabled()) {
            return false;
        }

        return !DB::table('ai_chat_histories')->where('user_id', $customerId)->exists()
            && !AiChatSession::where('customer_id', $customerId)->exists();
    }

    private function normalizeDuration(int $seconds): int
    {
        $seconds = max(self::MIN_SECONDS, min(self::MAX_SECONDS, $seconds));

        return (int) (ceil($seconds / 60) * 60);
    }

    // ------------------------------------------------------- previous conversation

    /**
     * Most recent previous conversation with THIS astrologer that can be continued:
     * same customer, same astrologer, finished (completed, or left 'active' with no
     * live session), and holding at least one real customer message. Only the
     * latest one is ever offered.
     */
    public function eligibleConversation(int $customerId, int $astrologerId): ?AiConversation
    {
        $liveConversationIds = AiChatSession::where('customer_id', $customerId)
            ->where('ai_astrologer_id', $astrologerId)
            ->where('status', 'active')
            ->where('validated_till', '>', now())
            ->pluck('conversation_id')
            ->filter()
            ->all();

        return AiConversation::where('customer_id', $customerId)
            ->where('ai_astrologer_id', $astrologerId)
            ->whereIn('status', ['completed', 'active'])
            ->whereNotIn('id', $liveConversationIds)
            ->whereExists(function ($q) {
                $q->select(DB::raw(1))
                    ->from('ai_messages')
                    ->whereColumn('ai_messages.conversation_id', 'ai_conversations.id')
                    ->where('ai_messages.sender_type', 'customer')
                    ->where('ai_messages.status', 'completed')
                    ->whereRaw("TRIM(ai_messages.message) <> ''");
            })
            ->latest('id')
            ->first();
    }

    // ----------------------------------------------------------------- start

    /**
     * Read-only: what the "start chat" screen needs (price, balance, whether to
     * show the continue/new popup).
     */
    public function preview(int $customerId, int $astrologerId, int $durationSeconds): array
    {
        $astrologer = AiAstrologer::find($astrologerId);
        if (!$astrologer || !$astrologer->isActive) {
            return ['ok' => false, 'code' => 'ASTROLOGER_UNAVAILABLE', 'message' => 'This AI Astrologer is currently unavailable.'];
        }

        $this->settleExpiredFor($customerId);
        $quote = $this->quote($customerId, $astrologer, $durationSeconds);
        $live = $this->liveSession($customerId, $astrologerId);
        $previous = $live ? null : $this->eligibleConversation($customerId, $astrologerId);

        return [
            'ok' => true,
            'quote' => $quote,
            'has_live_session' => (bool) $live,
            'live_session_token' => $live?->session_token,
            'previous' => $previous ? $this->describeConversation($previous) : null,
        ];
    }

    /**
     * Creates (or idempotently returns) the paid session.
     *
     * @param string|null $mode 'continue' | 'new' | null. When a previous conversation is
     *                          eligible and no mode is given, nothing is created and
     *                          code MODE_REQUIRED is returned so the UI can ask.
     * @return array{ok: bool, code?: string, message?: string, session?: AiChatSession, resumed?: bool, quote?: array}
     */
    public function start(int $customerId, int $astrologerId, int $durationSeconds, ?string $mode = null): array
    {
        $astrologer = AiAstrologer::find($astrologerId);
        if (!$astrologer || !$astrologer->isActive) {
            return ['ok' => false, 'code' => 'ASTROLOGER_UNAVAILABLE', 'message' => 'This AI Astrologer is currently unavailable.'];
        }
        if ($mode !== null && !in_array($mode, ['continue', 'new'], true)) {
            return ['ok' => false, 'code' => 'BAD_MODE', 'message' => 'Invalid chat mode.'];
        }

        $this->settleExpiredFor($customerId);

        try {
            return DB::transaction(function () use ($customerId, $astrologer, $astrologerId, $durationSeconds, $mode) {
                // Serialises concurrent starts for the same customer (double click, 2 tabs, retries).
                DB::table('user_wallets')->where('userId', $customerId)->lockForUpdate()->first();

                $live = AiChatSession::where('customer_id', $customerId)
                    ->where('ai_astrologer_id', $astrologerId)
                    ->where('status', 'active')
                    ->lockForUpdate()
                    ->first();
                if ($live && $live->isLive()) {
                    return ['ok' => true, 'session' => $live, 'resumed' => true];
                }

                $quote = $this->quote($customerId, $astrologer, $durationSeconds);
                if (!$quote['sufficient']) {
                    return [
                        'ok' => false,
                        'code' => 'INSUFFICIENT_BALANCE',
                        'message' => 'Balance too low! Please top up your wallet to proceed.',
                        'quote' => $quote,
                    ];
                }

                $previous = $this->eligibleConversation($customerId, $astrologerId);
                if ($previous && $mode === null) {
                    return ['ok' => false, 'code' => 'MODE_REQUIRED', 'message' => 'Choose to continue the previous chat or start a new one.', 'quote' => $quote];
                }

                // Any leftover open conversation for this pair is closed first, so exactly one
                // conversation is 'active' (the one OpenAIService will resume).
                AiConversation::closeActive($customerId, $astrologerId);

                if ($mode === 'continue' && $previous) {
                    $previous->update(['status' => 'active', 'ended_at' => null]);
                    $conversation = $previous;
                    $effectiveMode = 'continue';
                } else {
                    $conversation = AiConversation::create([
                        'customer_id' => $customerId,
                        'ai_astrologer_id' => $astrologerId,
                        'status' => 'active',
                        'started_at' => now(),
                    ]);
                    $effectiveMode = 'new';
                }

                $startedAt = now();
                $session = AiChatSession::create([
                    'session_token' => (string) Str::uuid(),
                    'customer_id' => $customerId,
                    'ai_astrologer_id' => $astrologerId,
                    'conversation_id' => $conversation->id,
                    'mode' => $effectiveMode,
                    'configured_rate' => $quote['configured_rate'],
                    'rate_per_minute' => $quote['rate_per_minute'],
                    'inr_usd_conversion_rate' => $quote['conversion_rate'],
                    'selected_duration' => $quote['selected_seconds'],
                    'total_amount' => $quote['total'],
                    'is_free' => $quote['is_free'],
                    'status' => 'active',
                    'billing_status' => 'pending',
                    'active_lock' => $this->lockKey($customerId, $astrologerId),
                    'started_at' => $startedAt,
                    'validated_till' => $startedAt->copy()->addSeconds($quote['selected_seconds']),
                ]);

                return ['ok' => true, 'session' => $session, 'resumed' => false, 'quote' => $quote];
            });
        } catch (QueryException $e) {
            // The unique active_lock fired: another request created the session first.
            if (($e->errorInfo[0] ?? '') === '23000') {
                $existing = $this->liveSession($customerId, $astrologerId);
                if ($existing) {
                    return ['ok' => true, 'session' => $existing, 'resumed' => true];
                }
            }
            throw $e;
        }
    }

    public function liveSession(int $customerId, int $astrologerId): ?AiChatSession
    {
        return AiChatSession::where('customer_id', $customerId)
            ->where('ai_astrologer_id', $astrologerId)
            ->where('status', 'active')
            ->where('validated_till', '>', now())
            ->latest('id')
            ->first();
    }

    public function findForCustomer(string $token, int $customerId): ?AiChatSession
    {
        return AiChatSession::where('session_token', $token)->where('customer_id', $customerId)->first();
    }

    private function lockKey(int $customerId, int $astrologerId): string
    {
        return $customerId . ':' . $astrologerId;
    }

    // ------------------------------------------------------------- settlement

    /** Settles every session of this customer whose time ran out without an explicit end. */
    public function settleExpiredFor(int $customerId): void
    {
        AiChatSession::where('customer_id', $customerId)
            ->where('status', 'active')
            ->where('validated_till', '<=', now())
            ->get()
            ->each(fn ($s) => $this->settle($s, 'expired'));
    }

    /** For the scheduled command: settles every expired session of every customer. */
    public function settleAllExpired(): int
    {
        $count = 0;
        AiChatSession::where('status', 'active')
            ->where('validated_till', '<=', now())
            ->orderBy('id')
            ->each(function ($s) use (&$count) {
                $this->settle($s, 'expired');
                $count++;
            });

        return $count;
    }

    /**
     * Ends and bills a session exactly once (idempotent: a second call, a retry,
     * or another tab finds billing_status = billed and changes nothing).
     *
     * @param string $reason 'user' = customer pressed End / timer hit zero (billed by
     *                       server clock time); 'expired' = nobody ended it (tab closed),
     *                       billed only up to the customer's last message.
     */
    public function settle(AiChatSession $session, string $reason = 'user'): AiChatSession
    {
        return DB::transaction(function () use ($session, $reason) {
            $s = AiChatSession::whereKey($session->id)->lockForUpdate()->first();
            if (!$s || $s->billing_status === 'billed') {
                return $s ?? $session;
            }

            $now = now();
            $end = ($s->validated_till && $now->gt($s->validated_till)) ? $s->validated_till->copy() : $now->copy();

            if ($reason === 'expired') {
                $lastCustomerMessage = AiMessage::where('conversation_id', $s->conversation_id)
                    ->where('sender_type', 'customer')
                    ->where('status', 'completed')
                    ->where('created_at', '>=', $s->started_at)
                    ->max('created_at');
                $end = $lastCustomerMessage
                    ? Carbon::parse($lastCustomerMessage)->min($end)
                    : $s->started_at->copy();
            }

            $seconds = max(0, $end->getTimestamp() - $s->started_at->getTimestamp());

            return $this->bill($s, $seconds, $end);
        });
    }

    /**
     * Bills a session for $seconds of use. Must run inside a transaction with $s locked.
     */
    private function bill(AiChatSession $s, int $seconds, Carbon $endedAt): AiChatSession
    {
        $selectedMinutes = intdiv((int) $s->selected_duration, 60);
        $minutes = min((int) ceil($seconds / 60), $selectedMinutes);
        $amount = $s->is_free ? 0.0 : round($minutes * (float) $s->rate_per_minute, 4);
        $billedSeconds = min($seconds, (int) $s->selected_duration);
        $customerId = (int) $s->customer_id;

        $orderId = null;
        $historyId = DB::table('ai_chat_histories')->insertGetId([
            'user_id' => $customerId,
            'ai_astrologer_id' => $s->ai_astrologer_id,
            'chat_min' => (string) $selectedMinutes,
            'chat_rate' => $s->rate_per_minute,
            'deduction' => $amount,
            'chat_duration' => (string) $billedSeconds,
            'is_free' => $s->is_free ? 1 : 0,
            'inr_usd_conversion_rate' => $s->inr_usd_conversion_rate,
            'created_at' => now(),
            'updated_at' => now(),
        ]);

        if ($amount > 0) {
            $walletExists = DB::table('user_wallets')->where('userId', $customerId)->exists();
            if (!$walletExists) {
                Log::error('AiChatSessionService: wallet missing, session closed without charge.', ['session_id' => $s->id]);
                $amount = 0.0;
            } else {
                $orderId = DB::table('order_request')->insertGetId([
                    'userId' => $customerId,
                    'orderType' => 'aiChat',
                    'totalPayable' => $amount,
                    'orderStatus' => 'Complete',
                    'aiAstrologerId' => $s->ai_astrologer_id,
                    'totalMin' => $minutes,
                    'inr_usd_conversion_rate' => $s->inr_usd_conversion_rate,
                    'created_at' => now(),
                    'updated_at' => now(),
                ]);
                DB::table('wallettransaction')->insert([
                    'userId' => $customerId,
                    'amount' => $amount,
                    'isCredit' => false,
                    'transactionType' => 'aiChat',
                    'orderId' => $orderId,
                    'aiAstrologerId' => $s->ai_astrologer_id,
                    'created_at' => now(),
                    'updated_at' => now(),
                    'inr_usd_conversion_rate' => $s->inr_usd_conversion_rate,
                ]);
                AdminGetCommission::recordAiChat($orderId, $customerId, $amount, $s->inr_usd_conversion_rate);
                DB::table('user_wallets')->where('userId', $customerId)->decrement('amount', $amount);
            }
        }

        $s->forceFill([
            'status' => 'completed',
            'billing_status' => 'billed',
            'active_lock' => null,
            'ended_at' => $endedAt,
            'billed_at' => now(),
            'billed_seconds' => $billedSeconds,
            'amount_charged' => $amount,
            'order_id' => $orderId,
            'ai_chat_history_id' => $historyId,
        ])->save();

        $this->closeConversationIfIdle($s);

        if ($s->conversation_id) {
            $conversationId = (int) $s->conversation_id;
            dispatch(function () use ($conversationId) {
                // lowercase namespace on purpose: that is the only form that autoloads (file lives in app/services)
                app(\App\services\OpenAIService::class)->summarizeConversationIfNeeded($conversationId);
            })->afterResponse();
        }

        return $s;
    }

    private function closeConversationIfIdle(AiChatSession $s): void
    {
        if (!$s->conversation_id) {
            return;
        }
        $otherLive = AiChatSession::where('conversation_id', $s->conversation_id)
            ->where('status', 'active')
            ->where('id', '!=', $s->id)
            ->exists();
        if (!$otherLive) {
            AiConversation::where('id', $s->conversation_id)->where('status', 'active')
                ->update(['status' => 'completed', 'ended_at' => now()]);
        }
    }

    /**
     * End-of-chat call from the customer for a known session (token). The client
     * sends no duration; the server clock decides.
     */
    public function endByToken(string $token, int $customerId): ?AiChatSession
    {
        $session = $this->findForCustomer($token, $customerId);

        return $session ? $this->settle($session, 'user') : null;
    }

    // ----------------------------------------------------------- legacy clients

    /**
     * Old clients (mobile app, master chat page) only call an "end chat" endpoint with a
     * self-reported duration and never start a session. Those calls now come here:
     * a live session (if any) is ended by the server clock; otherwise the duration is
     * the smaller of the claim and what the stored messages prove (the claim can lower
     * the bill but can no longer inflate it). Same pricing, same single billing path.
     */
    public function settleLegacy(int $customerId, int $astrologerId, int $claimedSeconds, ?int $selectedMinutes = null): array
    {
        $astrologer = AiAstrologer::find($astrologerId);
        if (!$astrologer) {
            return ['ok' => false, 'code' => 'ASTROLOGER_UNAVAILABLE', 'message' => 'AI Astrologer not found.'];
        }

        $this->settleExpiredFor($customerId);

        return DB::transaction(function () use ($customerId, $astrologerId, $astrologer, $claimedSeconds, $selectedMinutes) {
            DB::table('user_wallets')->where('userId', $customerId)->lockForUpdate()->first();

            $live = AiChatSession::where('customer_id', $customerId)
                ->where('ai_astrologer_id', $astrologerId)
                ->where('status', 'active')
                ->lockForUpdate()
                ->first();
            if ($live) {
                return ['ok' => true, 'session' => $this->settle($live, 'user')];
            }

            $claimed = max(0, $claimedSeconds);
            if ($selectedMinutes) {
                $claimed = min($claimed, $selectedMinutes * 60);
            }

            $conversation = AiConversation::where('customer_id', $customerId)
                ->where('ai_astrologer_id', $astrologerId)
                ->where('status', 'active')
                ->latest('id')
                ->first();

            $provable = 0;
            if ($conversation && $claimed > 0) {
                $firstInWindow = AiMessage::where('conversation_id', $conversation->id)
                    ->where('sender_type', 'customer')
                    ->where('status', 'completed')
                    ->where('created_at', '>=', now()->subSeconds($claimed + 120))
                    ->min('created_at');
                $provable = $firstInWindow ? max(0, now()->getTimestamp() - Carbon::parse($firstInWindow)->getTimestamp()) : 0;
            }
            $seconds = min($claimed, $provable);

            $minutes = max(1, (int) ceil($seconds / 60));
            $quote = $this->quote($customerId, $astrologer, $minutes * 60);
            // quote() may shorten a free chat; legacy bills what was used, capped at the quote.
            $selectedSeconds = max($quote['selected_seconds'], (int) (ceil($seconds / 60) * 60));

            $startedAt = now()->subSeconds($seconds);
            $session = AiChatSession::create([
                'session_token' => (string) Str::uuid(),
                'customer_id' => $customerId,
                'ai_astrologer_id' => $astrologerId,
                'conversation_id' => $conversation?->id,
                'mode' => 'legacy',
                'configured_rate' => $quote['configured_rate'],
                'rate_per_minute' => $quote['rate_per_minute'],
                'inr_usd_conversion_rate' => $quote['conversion_rate'],
                'selected_duration' => $selectedSeconds,
                'total_amount' => round($quote['rate_per_minute'] * intdiv($selectedSeconds, 60), 4),
                'is_free' => $quote['is_free'],
                'status' => 'active',
                'billing_status' => 'pending',
                'active_lock' => null,
                'started_at' => $startedAt,
                'validated_till' => now(),
            ]);

            return ['ok' => true, 'session' => $this->bill($session, $seconds, now())];
        });
    }

    // ----------------------------------------------------------------- helpers

    public function describeConversation(AiConversation $conversation): array
    {
        $last = AiMessage::where('conversation_id', $conversation->id)
            ->where('status', 'completed')
            ->latest('id')
            ->first(['message', 'created_at']);

        return [
            'conversation_id' => $conversation->id,
            'last_message_at' => $last?->created_at?->toIso8601String(),
            'last_message_preview' => $last ? Str::limit(trim((string) $last->message), 90) : null,
        ];
    }

    public function snapshot(AiChatSession $s): array
    {
        return [
            'session_token' => $s->session_token,
            'status' => $s->status,
            'conversation_id' => $s->conversation_id,
            'selected_duration' => (int) $s->selected_duration,
            'remaining_seconds' => $s->remainingSeconds(),
            'rate_per_minute' => (float) $s->rate_per_minute,
            'total_amount' => (float) $s->total_amount,
            'amount_charged' => (float) $s->amount_charged,
            'is_free' => (bool) $s->is_free,
            'mode' => $s->mode,
            'started_at' => $s->started_at?->toIso8601String(),
            'validated_till' => $s->validated_till?->toIso8601String(),
        ];
    }
}
