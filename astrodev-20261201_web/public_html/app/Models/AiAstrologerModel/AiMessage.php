<?php

namespace App\Models\AiAstrologerModel;

use Illuminate\Database\Eloquent\Model;

class AiMessage extends Model
{
    protected $table = 'ai_messages';

    protected $fillable = [
        'conversation_id',
        'customer_id',
        'ai_astrologer_id',
        'sender_type',
        'message',
        'message_type',
        'status',
        'provider',
        'model',
        'input_tokens',
        'output_tokens',
        'total_tokens',
        'response_time',
        'error_code',
    ];

    // Never let a raw exception/API error leak into a customer-facing
    // response — these fields exist for admin debugging only.
    protected $hidden = [
        'error_code',
    ];

    public function conversation()
    {
        return $this->belongsTo(AiConversation::class, 'conversation_id');
    }
}
