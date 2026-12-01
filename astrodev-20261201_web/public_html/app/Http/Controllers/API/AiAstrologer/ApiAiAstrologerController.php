<?php

namespace App\Http\Controllers\API\AiAstrologer;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\AiAstrologerModel\AiAstrologer;
use App\Models\AiAstrologerModel\AiChatHistory;
use App\Models\UserModel\UserWallet;
use App\Models\Skill;
use App\Models\AstrologerCategory;
use Validator;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Facades\Http;
use Auth;
use DB;
use Symfony\Component\HttpFoundation\Session\Session;

class ApiAiAstrologerController extends Controller
{
    public function aiAstrologerList(){
        try {
            $userId='';
            $authUser = Auth::guard('api')->user();
            if($authUser){
                $userId=$authUser->id;
            }
            
            $session = new Session();
            $token = $session->get('token');
            $getsystemflag = Http::withoutVerifying()->post(url('/') . '/api/getSystemFlag',[
                'token' => $token,
                ])->json();
                $getsystemflag  = collect($getsystemflag['recordList']);
                $currency       = $getsystemflag->where('name', 'currencySymbol')->first();
                
                // Inactive AI Astrologers must never appear to customers — enable/disable is admin-only.
                $aiAstrologers                      = AiAstrologer::whereNull('type')
                ->where('isActive', 1)
                ->orderBy('sort_order','asc')
                ->orderBy('id','DESC')
                ->get()
                ->map(function($astro) {
                    $astro->primary_skills_names    = $astro->primarySkills()->pluck('name');
                    $astro->all_skills_names        = $astro->allSkills()->pluck('name');
                    $astro->categories_names        = $astro->astrologerCategories()->pluck('name');
                    $astro->languages_names         = $astro->languagesList()->pluck('languageName');
                    return $astro;
                });

                $isFreeChat = (object) ['value' => \App\Services\AiChatSessionService::freeChatEnabled() ? 1 : 0];
                $isFreeAvailable=true;
                if ($isFreeChat->value == 1) {
                    if ($userId) {
                        $isChatRequest = DB::table('ai_chat_histories')->where('user_id', $userId)->first();
                        if ($isChatRequest) {
                            $isFreeAvailable = false;
                        } else {
                            $isFreeAvailable = true;
                        }
                    }
                } else {
                    $isFreeAvailable = false;
                }
                $wallet_amount = DB::table('user_wallets')->where('userId', $userId)->value('amount');
                
                return response()->json([
                    'recordList'        => $aiAstrologers,
                    'currency'          =>$currency,
                    'isFreeAvailable'   =>$isFreeAvailable,
                    'wallet_amount'     =>$wallet_amount,
                    'status' => 200,
                ], 200);
                
            } catch (Exception $e) {
                return dd($e->getMessage());
            }
        }
        
        public function aiChatButton(Request $request){
            $authUser = Auth::guard('api')->user();
            if (!$authUser) {
                return response()->json(['error' => 'Unauthorized', 'status' => 401], 401);
            }

            $astrologerId               = (int) $request->astrologerId;
            $userName                   = $authUser->name;
            $userId                     = $authUser->id;

            // Price and balance check are computed server-side from the astrologer's
            // configured rate; the client-sent "charge" is no longer trusted.
            $preview = app(\App\Services\AiChatSessionService::class)->preview($userId, $astrologerId, (int) $request->chat_duration);
            if (!$preview['ok']) {
                return response()->json(['message' => $preview['message'], 'status' => 400], 400);
            }
            $quote = $preview['quote'];

            if (!$preview['has_live_session'] && !$quote['sufficient']) {
                return response()->json([
                    'message'       => 'Insufficient balance. Please recharge your wallet.',
                    'needAmount'    => round($quote['total'], 2),
                    'userBalance'   => $quote['balance'],
                    'status'        => 400,
                ], 400);
            }

            return response()->json([
                'message'       => 'Please wait for a second!',
                'userId'        => $userId,
                'astrologerId'  => $astrologerId,
                'charge'        => $quote['rate_per_minute'],
                'chat_duration' => $quote['selected_seconds'],
                'total'         => $quote['total'],
                'is_free'       => $quote['is_free'],
                'hasPrevious'   => $preview['previous'] !== null,
                'previous'      => $preview['previous'],
                'userName'      => $userName,
                'status'        => 200,
            ], 200);
        }

        /** Starts the paid session (idempotent). mode: continue | new (required when hasPrevious). */
        public function startAiChatSession(Request $request)
        {
            $authUser = Auth::guard('api')->user();
            if (!$authUser) {
                return response()->json(['error' => 'Unauthorized', 'status' => 401], 401);
            }
            $request->validate([
                'astrologer_id' => 'required|integer',
                'chat_duration' => 'required|integer|min:60',
                'mode'          => 'nullable|in:continue,new',
            ]);

            $svc    = app(\App\Services\AiChatSessionService::class);
            $result = $svc->start($authUser->id, (int) $request->astrologer_id, (int) $request->chat_duration, $request->mode);
            if (!$result['ok']) {
                return response()->json(['message' => $result['message'], 'code' => $result['code'], 'status' => $result['code'] === 'MODE_REQUIRED' ? 409 : 400], $result['code'] === 'MODE_REQUIRED' ? 409 : 400);
            }

            return response()->json(['message' => 'Chat session started.', 'session' => $svc->snapshot($result['session']), 'status' => 200], 200);
        }

        public function aiChatSessionStatus(Request $request)
        {
            $authUser = Auth::guard('api')->user();
            if (!$authUser) {
                return response()->json(['error' => 'Unauthorized', 'status' => 401], 401);
            }
            $svc     = app(\App\Services\AiChatSessionService::class);
            $session = $svc->findForCustomer((string) $request->query('session'), $authUser->id);
            if (!$session) {
                return response()->json(['message' => 'Session not found.', 'status' => 404], 404);
            }
            if ($session->status === 'active' && !$session->isLive()) {
                $session = $svc->settle($session, 'user');
            }

            return response()->json(['session' => $svc->snapshot($session), 'status' => 200], 200);
        }

        public function endAiChatSession(Request $request)
        {
            $authUser = Auth::guard('api')->user();
            if (!$authUser) {
                return response()->json(['error' => 'Unauthorized', 'status' => 401], 401);
            }
            $svc     = app(\App\Services\AiChatSessionService::class);
            $session = $svc->endByToken((string) $request->session_token, $authUser->id);
            if (!$session) {
                return response()->json(['message' => 'Session not found.', 'status' => 404], 404);
            }

            return response()->json(['message' => 'Chat ended successfully.', 'session' => $svc->snapshot($session), 'status' => 200], 200);
        }
        
        
        public function aiChattingPage(Request $request)
        {       
            $astrologerId               = $request->query('astrologerId');
            $charge                     = $request->query('charge');
            $chatDuration               = $request->query('chat_duration')/60;
            $astrologer                 = AiAstrologer::where('id', $astrologerId)->first();
            return response()->json([
                'astrologerId'          =>$astrologerId,
                'charge'                =>$charge,
                'chatDuration'          =>$chatDuration,
                'recordList'            =>$astrologer,
                'status'                => 200,
            ], 200);
        }
        
        /**
         * Old mobile clients only call this with a self-reported duration. The server now
         * ends a live session by its own clock, or (no session) bills the smaller of the
         * claim and what the stored messages prove — see AiChatSessionService::settleLegacy().
         */
        public function storeAiChatHistory(Request $request){
            $authUser = Auth::guard('api')->user();
            if (!$authUser) {
                return response()->json(['error' => 'Unauthorized', 'status' => 401], 401);
            }

            $result = app(\App\Services\AiChatSessionService::class)->settleLegacy(
                $authUser->id,
                (int) $request->astrologer_id,
                (int) $request->actualDuration,
                $request->chatDuration ? (int) $request->chatDuration : null
            );
            if (!$result['ok']) {
                return response()->json(['message' => $result['message'], 'status' => 404], 404);
            }

            $history = $result['session']->ai_chat_history_id
                ? AiChatHistory::find($result['session']->ai_chat_history_id)
                : null;

            return response()->json([
                'message'               => 'Chat ended successfully.',
                'data'                  => $history,
                'walletAmount'          => (float) (DB::table('user_wallets')->where('userId', $authUser->id)->value('amount') ?? 0),
                'status'                => 200,
            ], 200);
        }

        /**
         * Mobile app: lets a customer reopen their own AI conversation with an
         * astrologer. Mirrors the web ai.conversation.history route. Strictly
         * scoped to the authenticated customer's own conversation, and never
         * returns internal fields (tokens/provider/error_code/model).
         */
        public function getConversationHistory(Request $request)
        {
            $authUser = Auth::guard('api')->user();
            if (!$authUser) {
                return response()->json(['message' => 'Access Denied: You must be logged in to view this page. Please log in to continue.', 'status' => 403], 403);
            }

            $astrologerId = (int) $request->query('astrologerId');
            $customerId = $authUser->id;

            // See the web equivalent (frontend/AiAstrologer/AiAstrologerController::getConversationHistory)
            // for why this must be scoped to 'active' — a closed conversation
            // must never be replayed as if it were the current one.
            $conversation = \App\Models\AiAstrologerModel\AiConversation::where('customer_id', $customerId)
                ->where('ai_astrologer_id', $astrologerId)
                ->where('status', 'active')
                ->latest('id')
                ->first();

            if (!$conversation) {
                return response()->json(['conversationId' => null, 'messages' => [], 'status' => 200]);
            }

            $perPage = min((int) $request->query('per_page', 20), 50);

            $messages = \App\Models\AiAstrologerModel\AiMessage::where('conversation_id', $conversation->id)
                ->whereIn('status', ['completed', 'failed'])
                ->orderBy('id', 'desc')
                ->paginate($perPage, ['id', 'sender_type', 'message', 'created_at'], 'page', $request->query('page', 1));

            return response()->json([
                'conversationId' => $conversation->id,
                'conversationStatus' => $conversation->status,
                'currentPage' => $messages->currentPage(),
                'lastPage' => $messages->lastPage(),
                'messages' => collect($messages->items())->sortBy('id')->values()->map(fn ($m) => [
                    'sender_type' => $m->sender_type,
                    'message' => $m->message,
                    'created_at' => $m->created_at,
                ]),
                'status' => 200,
            ]);
        }

        public function getAiChatHistoryDetail(Request $request, $id)
        {
            $customerId = Auth::guard('api')->id();

            $history = DB::table('ai_chat_histories as h')
                ->join('aiastrologers as a', 'a.id', '=', 'h.ai_astrologer_id')
                ->where('h.id', (int) $id)
                ->where('h.user_id', $customerId) // owner check — same as the website
                ->select('h.*', 'a.name as astrologerName', 'a.image as astrologerImage')
                ->first();

            if (!$history) {
                return response()->json(['status' => 404, 'message' => 'Not found'], 404);
            }

            $session = DB::table('ai_chat_sessions')
                ->where('ai_chat_history_id', $history->id)
                ->first();

            $messages = collect();
            if ($session && $session->conversation_id) {
                $to = $session->ended_at ?: ($session->validated_till ?: $history->created_at);
                $messages = DB::table('ai_messages')
                    ->where('conversation_id', $session->conversation_id)
                    ->where('customer_id', $customerId)
                    ->where('status', 'completed')
                    ->whereBetween('created_at', [$session->started_at, $to])
                    ->orderBy('id')
                    ->get(['sender_type', 'message', 'created_at']);
            }

            return response()->json([
                'status' => 200,
                'recordList' => [
                    'id' => $history->id,
                    'astrologerName' => $history->astrologerName,
                    'astrologerImage' => $history->astrologerImage ? asset($history->astrologerImage) : null,
                    'chatMin' => $history->chat_min,
                    'chatRate' => $history->chat_rate,
                    'deduction' => $history->deduction,
                    'chatDuration' => $history->chat_duration,
                    'isFree' => (bool) $history->is_free,
                    'createdAt' => $history->created_at,
                    'messages' => $messages->map(fn ($m) => [
                        'senderType' => $m->sender_type,
                        'message' => $m->message,
                        'createdAt' => $m->created_at,
                    ])->values(),
                ],
            ], 200);
        }
    }
    