<?php

namespace App\Models\AiAstrologerModel;

use Illuminate\Database\Eloquent\Model;

/**
 * One paid time period with an AI astrologer. A conversation (ai_conversations)
 * can have many of these over time.
 */
class AiChatSession extends Model
{
    protected $table = 'ai_chat_sessions';

    protected $guarded = ['id'];

    protected $casts = [
        'started_at' => 'datetime',
        'validated_till' => 'datetime',
        'ended_at' => 'datetime',
        'billed_at' => 'datetime',
        'is_free' => 'boolean',
    ];

    public function conversation()
    {
        return $this->belongsTo(AiConversation::class, 'conversation_id');
    }

    public function astrologer()
    {
        return $this->belongsTo(AiAstrologer::class, 'ai_astrologer_id');
    }

    public function isLive(): bool
    {
        return $this->status === 'active' && $this->validated_till && $this->validated_till->isFuture();
    }

    public function remainingSeconds(): int
    {
        if ($this->status !== 'active' || !$this->validated_till) {
            return 0;
        }

        return max(0, $this->validated_till->getTimestamp() - now()->getTimestamp());
    }
}
