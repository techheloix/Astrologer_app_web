<?php

namespace App\Http\Controllers\Frontend\AiAstrologer;

use App\Http\Controllers\Controller;
use App\Models\AiAstrologerModel\AiAstrologer;
use App\Models\AiAstrologerModel\AiConversation;
use App\Models\AiAstrologerModel\AiMessage;
use Auth;
use Carbon\Carbon;
use DB;
use Illuminate\Http\Request;

/**
 * Phase 3: Admin -> AI Astrologer -> AI Reports. All figures are computed
 * with aggregate queries (COUNT/SUM/DISTINCT) against ai_conversations /
 * ai_messages / vedic_api_usage_logs / ai_chat_histories — nothing is loaded
 * into PHP and summed in memory, and no new billing table is introduced.
 */
class AiReportController extends Controller
{
    public function index(Request $request)
    {
        if (!Auth::guard('web')->check()) {
            return redirect('/');
        }

        [$from, $to, $rangeLabel] = $this->resolveDateRange($request);

        $stats = $this->dashboardStats($from, $to);
        $astrologerReport = $this->astrologerReport($from, $to);
        $customerReport = $this->customerReport($from, $to);
        $providerUsage = $this->providerUsage($from, $to);
        $vedicUsage = $this->vedicApiUsage($from, $to);

        return view('pages.ai-astrologer.ai-reports', compact(
            'stats', 'astrologerReport', 'customerReport', 'providerUsage', 'vedicUsage', 'rangeLabel'
        ));
    }

    private function resolveDateRange(Request $request): array
    {
        $range = $request->query('range', 'last_30_days');
        $now = Carbon::now();

        switch ($range) {
            case 'today':
                return [$now->copy()->startOfDay(), $now->copy()->endOfDay(), 'Today'];
            case 'yesterday':
                $y = $now->copy()->subDay();
                return [$y->copy()->startOfDay(), $y->copy()->endOfDay(), 'Yesterday'];
            case 'last_7_days':
                return [$now->copy()->subDays(6)->startOfDay(), $now->copy()->endOfDay(), 'Last 7 Days'];
            case 'this_month':
                return [$now->copy()->startOfMonth(), $now->copy()->endOfDay(), 'This Month'];
            case 'custom':
                $from = $request->filled('dateFrom') ? Carbon::parse($request->dateFrom)->startOfDay() : $now->copy()->subDays(29)->startOfDay();
                $to = $request->filled('dateTo') ? Carbon::parse($request->dateTo)->endOfDay() : $now->copy()->endOfDay();
                return [$from, $to, 'Custom Range'];
            case 'last_30_days':
            default:
                return [$now->copy()->subDays(29)->startOfDay(), $now->copy()->endOfDay(), 'Last 30 Days'];
        }
    }

    private function dashboardStats(Carbon $from, Carbon $to): array
    {
        $tokenTotals = AiMessage::where('sender_type', 'ai')
            ->whereBetween('created_at', [$from, $to])
            ->selectRaw('SUM(input_tokens) as input_tokens, SUM(output_tokens) as output_tokens, SUM(total_tokens) as total_tokens')
            ->first();

        return [
            'total_astrologers' => AiAstrologer::whereNull('type')->count(),
            'active_astrologers' => AiAstrologer::whereNull('type')->where('isActive', 1)->count(),
            'total_conversations' => AiConversation::whereBetween('created_at', [$from, $to])->count(),
            'total_messages' => AiMessage::whereBetween('created_at', [$from, $to])->count(),
            'unique_customers' => AiConversation::whereBetween('created_at', [$from, $to])->distinct('customer_id')->count('customer_id'),
            'successful_ai_requests' => AiMessage::where('sender_type', 'ai')->where('status', 'completed')->whereBetween('created_at', [$from, $to])->count(),
            'failed_ai_requests' => AiMessage::where('sender_type', 'ai')->where('status', 'failed')->whereBetween('created_at', [$from, $to])->count(),
            'total_vedic_requests' => DB::table('vedic_api_usage_logs')->whereBetween('created_at', [$from, $to])->count(),
            'successful_vedic_requests' => DB::table('vedic_api_usage_logs')->where('is_success', 1)->whereBetween('created_at', [$from, $to])->count(),
            'failed_vedic_requests' => DB::table('vedic_api_usage_logs')->where('is_success', 0)->whereBetween('created_at', [$from, $to])->count(),
            'ai_api_requests' => AiMessage::where('sender_type', 'ai')->whereIn('status', ['completed', 'failed'])->whereBetween('created_at', [$from, $to])->count(),
            'total_input_tokens' => $tokenTotals->input_tokens ?? 0,
            'total_output_tokens' => $tokenTotals->output_tokens ?? 0,
            'total_tokens' => $tokenTotals->total_tokens ?? 0,
            'revenue' => $this->consultationRevenue($from, $to),
        ];
    }

    /**
     * ai_chat_histories.deduction is the one field both existing billing
     * flows (web + API storeAiChatHistory) set consistently to the actual
     * charged amount per ended chat, so it's used here instead of
     * wallettransaction (whose "amount" column is set inconsistently by the
     * older, untouched web billing branch) — this avoids double counting a
     * chat under two different figures.
     */
    private function consultationRevenue(Carbon $from, Carbon $to, ?int $astrologerId = null, ?int $customerId = null): float
    {
        $query = DB::table('ai_chat_histories')->whereBetween('created_at', [$from, $to]);
        if ($astrologerId) {
            $query->where('ai_astrologer_id', $astrologerId);
        }
        if ($customerId) {
            $query->where('user_id', $customerId);
        }

        return (float) $query->sum('deduction');
    }

    private function astrologerReport(Carbon $from, Carbon $to)
    {
        $rows = AiConversation::whereBetween('ai_conversations.created_at', [$from, $to])
            ->join('aiastrologers', 'aiastrologers.id', '=', 'ai_conversations.ai_astrologer_id')
            ->groupBy('ai_conversations.ai_astrologer_id', 'aiastrologers.name')
            ->select([
                'ai_conversations.ai_astrologer_id',
                'aiastrologers.name as astrologer_name',
                DB::raw('COUNT(DISTINCT ai_conversations.id) as conversations'),
                DB::raw('COUNT(DISTINCT ai_conversations.customer_id) as customers'),
            ])
            ->get();

        return $rows->map(function ($row) use ($from, $to) {
            $row->messages = AiMessage::where('ai_astrologer_id', $row->ai_astrologer_id)->whereBetween('created_at', [$from, $to])->count();
            $row->successful_requests = AiMessage::where('ai_astrologer_id', $row->ai_astrologer_id)->where('sender_type', 'ai')->where('status', 'completed')->whereBetween('created_at', [$from, $to])->count();
            $row->failed_requests = AiMessage::where('ai_astrologer_id', $row->ai_astrologer_id)->where('sender_type', 'ai')->where('status', 'failed')->whereBetween('created_at', [$from, $to])->count();
            $row->revenue = $this->consultationRevenue($from, $to, $row->ai_astrologer_id);
            return $row;
        });
    }

    private function customerReport(Carbon $from, Carbon $to)
    {
        $rows = AiConversation::whereBetween('ai_conversations.created_at', [$from, $to])
            ->join('users', 'users.id', '=', 'ai_conversations.customer_id')
            ->groupBy('ai_conversations.customer_id', 'users.name')
            ->select([
                'ai_conversations.customer_id',
                'users.name as customer_name',
                DB::raw('COUNT(DISTINCT ai_conversations.id) as conversations'),
                DB::raw('MAX(ai_conversations.created_at) as last_conversation'),
            ])
            ->orderByDesc('last_conversation')
            ->limit(100)
            ->get();

        return $rows->map(function ($row) use ($from, $to) {
            $row->messages = AiMessage::where('customer_id', $row->customer_id)->whereBetween('created_at', [$from, $to])->count();
            $row->total_amount = $this->consultationRevenue($from, $to, null, $row->customer_id);
            $lastAstrologerId = AiConversation::where('customer_id', $row->customer_id)->latest('id')->value('ai_astrologer_id');
            $row->astrologer_used = $lastAstrologerId ? AiAstrologer::where('id', $lastAstrologerId)->value('name') : null;
            return $row;
        });
    }

    private function providerUsage(Carbon $from, Carbon $to)
    {
        $rows = AiMessage::where('sender_type', 'ai')
            ->whereIn('status', ['completed', 'failed'])
            ->whereBetween('created_at', [$from, $to])
            ->groupBy('provider', 'model')
            ->select([
                DB::raw("COALESCE(provider, 'N/A') as provider"),
                DB::raw("COALESCE(model, 'N/A') as model"),
                DB::raw('COUNT(*) as requests'),
                DB::raw("SUM(CASE WHEN status = 'completed' THEN 1 ELSE 0 END) as successful_requests"),
                DB::raw("SUM(CASE WHEN status = 'failed' THEN 1 ELSE 0 END) as failed_requests"),
                DB::raw('SUM(input_tokens) as input_tokens'),
                DB::raw('SUM(output_tokens) as output_tokens'),
                DB::raw('SUM(total_tokens) as total_tokens'),
            ])
            ->get();

        foreach ($rows as $row) {
            $row->input_tokens = $row->input_tokens ?? 'N/A';
            $row->output_tokens = $row->output_tokens ?? 'N/A';
            $row->total_tokens = $row->total_tokens ?? 'N/A';
        }

        return $rows;
    }

    private function vedicApiUsage(Carbon $from, Carbon $to)
    {
        return DB::table('vedic_api_usage_logs')
            ->whereBetween('created_at', [$from, $to])
            ->groupBy('endpoint')
            ->select([
                'endpoint',
                DB::raw('COUNT(*) as requests'),
                DB::raw('SUM(is_success) as success_count'),
                DB::raw('SUM(CASE WHEN is_success = 0 THEN 1 ELSE 0 END) as failure_count'),
                DB::raw('AVG(response_time_ms) as avg_response_time_ms'),
            ])
            ->orderByDesc('requests')
            ->get();
    }
}
