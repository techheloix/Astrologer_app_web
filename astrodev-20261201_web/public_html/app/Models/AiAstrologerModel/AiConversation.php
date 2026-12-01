<?php

namespace App\Models\AiAstrologerModel;

use Illuminate\Database\Eloquent\Model;

class AiConversation extends Model
{
    protected $table = 'ai_conversations';

    protected $fillable = [
        'customer_id',
        'ai_astrologer_id',
        'status',
        'started_at',
        'ended_at',
        'provider_session_id',
    ];

    protected $casts = [
        'started_at' => 'datetime',
        'ended_at' => 'datetime',
    ];

    public function messages()
    {
        return $this->hasMany(AiMessage::class, 'conversation_id');
    }

    public function customer()
    {
        return $this->belongsTo(\App\Models\User::class, 'customer_id');
    }

    public function astrologer()
    {
        return $this->belongsTo(AiAstrologer::class, 'ai_astrologer_id');
    }

    /**
     * Closes the customer's currently-open conversation with this astrologer
     * when the existing chat-end/billing flow (storeAiChatHistory) runs — the
     * only conversation-lifecycle hook Phase 3 needs there.
     */
    public static function closeActive(int $customerId, int $astrologerId): void
    {
        static::where('customer_id', $customerId)
            ->where('ai_astrologer_id', $astrologerId)
            ->where('status', 'active')
            ->update(['status' => 'completed', 'ended_at' => now()]);
    }
}
