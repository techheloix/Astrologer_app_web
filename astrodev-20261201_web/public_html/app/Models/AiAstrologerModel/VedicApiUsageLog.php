<?php

namespace App\Models\AiAstrologerModel;

use Illuminate\Database\Eloquent\Model;

/**
 * Safe usage metadata only (endpoint name, success flag, response time).
 * Never stores the API key, secret, or any request/response payload.
 */
class VedicApiUsageLog extends Model
{
    protected $table = 'vedic_api_usage_logs';
    public $timestamps = false;

    protected $fillable = [
        'endpoint',
        'is_success',
        'response_time_ms',
        'created_at',
    ];
}
