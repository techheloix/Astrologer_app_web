<?php

namespace App\Http\Controllers\Frontend\AiAstrologer;

use App\Http\Controllers\Controller;
use App\Models\AiAstrologerModel\AiAstrologer;
use App\Models\AiAstrologerModel\AiConversation;
use App\Models\AiAstrologerModel\AiMessage;
use Auth;
use Illuminate\Http\Request;

/**
 * Phase 3: Admin -> AI Astrologer -> AI Chat History. Read-only, admin-only
 * views over the ai_conversations/ai_messages tables — no new billing or
 * astrology logic here, just search/filter/detail on what Phase 3 persists.
 */
class AiChatHistoryAdminController extends Controller
{
    public $limit = 20;

    public function index(Request $request)
    {
        if (!Auth::guard('web')->check()) {
            return redirect('/');
        }

        $query = AiConversation::query()
            ->leftJoin('users', 'users.id', '=', 'ai_conversations.customer_id')
            ->leftJoin('aiastrologers', 'aiastrologers.id', '=', 'ai_conversations.ai_astrologer_id')
            ->select([
                'ai_conversations.*',
                'users.name as customer_name',
                'aiastrologers.name as astrologer_name',
            ])
            ->selectSub(function ($q) {
                $q->from('ai_messages')
                    ->selectRaw('COUNT(*)')
                    ->whereColumn('ai_messages.conversation_id', 'ai_conversations.id');
            }, 'messages_count')
            ->selectSub(function ($q) {
                $q->from('ai_messages')
                    ->select('message')
                    ->whereColumn('ai_messages.conversation_id', 'ai_conversations.id')
                    ->orderByDesc('id')
                    ->limit(1);
            }, 'last_message');

        if ($request->filled('customer')) {
            $search = $request->customer;
            $query->where(function ($q) use ($search) {
                $q->where('users.name', 'like', "%{$search}%")
                    ->orWhere('ai_conversations.customer_id', $search);
            });
        }

        if ($request->filled('astrologerId')) {
            $query->where('ai_conversations.ai_astrologer_id', $request->astrologerId);
        }

        if ($request->filled('status')) {
            $query->where('ai_conversations.status', $request->status);
        }

        if ($request->filled('dateFrom')) {
            $query->whereDate('ai_conversations.created_at', '>=', $request->dateFrom);
        }
        if ($request->filled('dateTo')) {
            $query->whereDate('ai_conversations.created_at', '<=', $request->dateTo);
        }

        // Most recently active first (the "Last Activity" column). Ordering by id only showed
        // conversations in creation order, so a continued older chat sank down the list.
        $conversations = $query->orderByDesc('ai_conversations.updated_at')->orderByDesc('ai_conversations.id')->paginate($this->limit)->withQueryString();
        $astrologers = AiAstrologer::orderBy('name')->get(['id', 'name']);

        return view('pages.ai-astrologer.ai-chat-history-admin', compact('conversations', 'astrologers'));
    }

    public function show($id)
    {
        if (!Auth::guard('web')->check()) {
            return redirect('/');
        }

        $conversation = AiConversation::leftJoin('users', 'users.id', '=', 'ai_conversations.customer_id')
            ->leftJoin('aiastrologers', 'aiastrologers.id', '=', 'ai_conversations.ai_astrologer_id')
            ->select(['ai_conversations.*', 'users.name as customer_name', 'users.email as customer_email', 'aiastrologers.name as astrologer_name'])
            ->where('ai_conversations.id', $id)
            ->firstOrFail();

        // error_code/tokens/model/provider are intentionally left out of this
        // view — admins see the conversation content, not internal debugging
        // metadata mixed into the transcript.
        $messages = AiMessage::where('conversation_id', $id)
            ->orderBy('id')
            ->get(['sender_type', 'message', 'status', 'created_at']);

        return view('pages.ai-astrologer.ai-chat-history-detail', compact('conversation', 'messages'));
    }
}
