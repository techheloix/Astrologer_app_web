<?php

namespace App\Http\Controllers\Frontend\AiAstrologer;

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

use App\Models\User;
use App\Models\UserModel\UserRole;
use Carbon\Carbon;
use Illuminate\Support\Facades\File;
use Illuminate\Support\Str;
use PDF;
use Response;

define('LOGINPATH', '/admin/login');

class AiAstrologerController extends Controller
{
    public $user;
    public $limit = 15;
    public $paginationStart;
    public $path;


    // public function index(Request $req){

    //     try {
    //         if (Auth::guard('web')->check()) {
    //             $aiAstrologers                      = AiAstrologer::all()->map(function($astro) {
    //                 $astro->primary_skills_names    = $astro->primarySkills()->pluck('name');
    //                 $astro->all_skills_names        = $astro->allSkills()->pluck('name');
    //                 $astro->categories_names        = $astro->astrologerCategories()->pluck('name');
    //                 return $astro;
    //             });
    //             return view('pages.ai-astrologer.ai-astrologer-list', compact('aiAstrologers'));
    //         } else {
    //             return redirect('/');
    //         }
    //     } catch (Exception $e) {
    //         return dd($e->getMessage());
    //     }
    // }
    public function index(Request $req)
    {
        try {
            if (Auth::guard('web')->check()) {
                $page = $req->page ? $req->page : 1;
                $paginationStart = ($page - 1) * $this->limit;

                // $getsystemflag = Http::withoutVerifying()->post(url('/') . '/api/getSystemFlag')->json();
                $session = new Session();
                $token = $session->get('token');
                $getsystemflag = Http::withoutVerifying()->post(url('/') . '/api/getSystemFlag',[
                    'token' => $token,
                    ])->json();
                    $getsystemflag = collect($getsystemflag['recordList']);
                    $currency = $getsystemflag->where('name', 'currencySymbol')->first();
                    $searchString = $req->input('searchString', '');

                    $aiAstrologers = AiAstrologer::query()
                    ->when($searchString, function ($query, $searchString) {
                        return $query->where(function ($query) use ($searchString) {
                            $query->where('name', 'like', '%' . $searchString . '%')
                            ->orWhere('about', 'like', '%' . $searchString . '%');
                        });
                    })
                    ->whereNull('type')
                    ->orderBy('id','DESC')
                    ->get()
                    ->map(function ($astro) {
                        $astro->primary_skills_names = $astro->primarySkills()->pluck('name');
                        $astro->all_skills_names = $astro->allSkills()->pluck('name');
                        $astro->categories_names = $astro->astrologerCategories()->pluck('name');
                        return $astro;
                    });

                    $totalRecords = $aiAstrologers->count();
                    // Calculate total pages
                    $totalPages = ceil($totalRecords / $this->limit);
                    // Adjust page number if it exceeds total pages
                    $page = min($page, $totalPages);
                    //  $aiAstrologers = $aiAstrologers->skip($paginationStart)->take($this->limit)->get();
                    $aiAstrologers = $aiAstrologers->forPage($page, $this->limit);
                    // Calculate start and end records for the current page
                    $start = ($this->limit * ($page - 1)) + 1;
                    $end = min($this->limit * $page, $totalRecords);

                    return view('pages.ai-astrologer.ai-astrologer-list', compact('aiAstrologers', 'searchString','currency', 'totalPages', 'totalRecords', 'start', 'end', 'page'));
                } else {
                    return redirect('/');
                }
            } catch (Exception $e) {
                return dd($e->getMessage());
            }
        }

        public function create(){
            $skills             =Skill::all();
            $astrologerCategory = AstrologerCategory::all();
            $languages          = DB::table('languages')->orderBy('languageName')->get();
            return view('pages.ai-astrologer.ai-astrologer-create', compact('skills','astrologerCategory','languages'));
        }

        public function store(Request $request){

            $validator = Validator::make($request->all(), [
                'name'                  => 'required|string|max:255',
                'display_name'          => 'nullable|string|max:255',
                'gender'                => 'nullable|string|max:20',
                'about'                 => 'required|string',
                'image'                 => 'required|image|mimes:jpeg,png,jpg',
                'astrologerCategoryId'  => 'required',
                'primary_skill'         => 'required',
                'all_skills'            => 'required',
                'languages'             => 'nullable|array',
                'chat_charge'           => 'required|numeric|min:0',
                'experience'            => 'required|numeric|min:0',
                'system_intruction'     => 'required',
                'welcome_message'       => 'nullable|string',
                'tone'                  => 'nullable|string|max:50',
                'response_style'        => 'nullable|string|max:50',
                'response_length'       => 'nullable|string|max:50',
                'custom_instructions'   => 'nullable|string',
                'sort_order'            => 'nullable|integer',
                'isActive'              => 'nullable|boolean',
                'astrology_provider'    => 'nullable|in:vedic,astrologyapi',
            ]);

            // if ($validator->fails()) {
            //     return response()->json(['error' => $validator->errors()->all()], 422);
            // }
            if ($validator->fails()) {
                return response()->json(['errors' => $validator->errors()], 422);
            }


            DB::beginTransaction();

            try {

                $logoPath = null;
                if ($request->hasFile('image')) {
                    $file                   = $request->file('image');
                    $extension              = time() . '.' . $file->getClientOriginalExtension();
                    $file                   ->move(public_path('assets/images/aiastrologer-profile'), $extension);
                    $logoPath               = 'public/assets/images/aiastrologer-profile/' . $extension;
                }
                $astrologerCategoryId       = $request->input('astrologerCategoryId', []);
                $primary_skill              = $request->input('primary_skill', []);
                $all_skills                 = $request->input('all_skills', []);
                $languages                  = $request->input('languages', []);

                $astrologer                 = AiAstrologer::create([
                    'name'                  => $request->name,
                    'display_name'          => $request->display_name ?: $request->name,
                    'gender'                => $request->gender,
                    'about'                 => $request->about,
                    'image'                 => $logoPath,
                    'astrologerCategoryId'  => implode(',', $astrologerCategoryId),
                    'primary_skill'         => implode(',', $primary_skill),
                    'all_skills'            => implode(',', $all_skills),
                    'languages'             => implode(',', $languages),
                    'chat_charge'           => $request->chat_charge,
                    'chat_charge_usd'       => $request->chat_charge_usd,
                    'experience'            => $request->experience,
                    'system_intruction'     => $request->system_intruction,
                    'welcome_message'       => $request->welcome_message,
                    'tone'                  => $request->tone ?: 'Professional',
                    'response_style'        => $request->response_style ?: 'Balanced',
                    'response_length'       => $request->response_length ?: 'Balanced',
                    'custom_instructions'   => $request->custom_instructions,
                    'sort_order'            => $request->sort_order ?: 0,
                    'isActive'              => $request->has('isActive') ? (bool) $request->isActive : true,
                    'astrology_provider'    => $request->astrology_provider ?: 'vedic',
                ]);
                DB::commit();
                return response()->json(['success' => 'Astrologer added successfully.']);
            } catch (\Exception $e) {
                DB::rollBack();
                return response()->json(['error' => 'Something went wrong: ' . $e->getMessage()], 500);
            }
        }

        public function edit($slug){
            $skills             =Skill::all();
            $astrologerCategory = AstrologerCategory::all();
            $aiAstro            = AiAstrologer::where('slug',$slug)->first();
            $languages          = DB::table('languages')->orderBy('languageName')->get();
            return view('pages.ai-astrologer.ai-astrologer-edit', compact('skills','astrologerCategory','aiAstro','languages'));
        }

        public function update(Request $request, $id) {
            $validator = Validator::make($request->all(), [
                'name'                  => 'required|string|max:255',
                'display_name'          => 'nullable|string|max:255',
                'gender'                => 'nullable|string|max:20',
                'about'                 => 'required|string',
                'image'                 => 'nullable|image|mimes:jpeg,png,jpg',
                'astrologerCategoryId'  => 'required|array',
                'primary_skill'         => 'required|array',
                'all_skills'            => 'required|array',
                'languages'             => 'nullable|array',
                'chat_charge'           => 'required|numeric|min:0',
                'chat_charge_usd'       => 'required|numeric|min:0',
                'experience'            => 'required|numeric|min:0',
                'system_intruction'     => 'required',
                'welcome_message'       => 'nullable|string',
                'tone'                  => 'nullable|string|max:50',
                'response_style'        => 'nullable|string|max:50',
                'response_length'       => 'nullable|string|max:50',
                'custom_instructions'   => 'nullable|string',
                'sort_order'            => 'nullable|integer',
                'isActive'              => 'nullable|boolean',
                'astrology_provider'    => 'nullable|in:vedic,astrologyapi',
            ]);
            if ($validator->fails()) {
                return response()->json(['errors' => $validator->errors()], 422);
            }
            // if ($validator->fails()) {
            //     return response()->json(['error' => $validator->errors()->all()], 422);
            // }

            DB::beginTransaction();

            try {
                $astrologer = AiAstrologer::findOrFail($id);

                if ($request->hasFile('image')) {

                    if ($astrologer->image) {
                        $oldImagePath = public_path($astrologer->image);
                        if (file_exists($oldImagePath)) {
                            unlink($oldImagePath);
                        }
                    }
                    $file = $request->file('image');
                    $extension = time() . '.' . $file->getClientOriginalExtension();
                    $imagePath = 'public/assets/images/aiastrologer-profile/' . $extension;
                    $file->move(public_path('assets/images/aiastrologer-profile'), $extension);
                    $astrologer->image = $imagePath;
                }

                $astrologer->name                   = $request->name;
                $astrologer->display_name           = $request->display_name ?: $request->name;
                $astrologer->gender                 = $request->gender;
                $astrologer->about                  = $request->about;
                $astrologer->astrologerCategoryId   = implode(',', $request->astrologerCategoryId);
                $astrologer->primary_skill          = implode(',', $request->primary_skill);
                $astrologer->all_skills             = implode(',', $request->all_skills);
                $astrologer->languages              = implode(',', $request->input('languages', []));
                $astrologer->chat_charge            = $request->chat_charge;
                $astrologer->chat_charge_usd            = $request->chat_charge_usd;
                $astrologer->experience             = $request->experience;
                $astrologer->system_intruction      = $request->system_intruction;
                $astrologer->welcome_message        = $request->welcome_message;
                $astrologer->tone                   = $request->tone ?: 'Professional';
                $astrologer->response_style         = $request->response_style ?: 'Balanced';
                $astrologer->response_length        = $request->response_length ?: 'Balanced';
                $astrologer->custom_instructions    = $request->custom_instructions;
                $astrologer->sort_order             = $request->sort_order ?: 0;
                if ($request->has('isActive')) {
                    $astrologer->isActive = (bool) $request->isActive;
                }
                if ($request->filled('astrology_provider')) {
                    $astrologer->astrology_provider = $request->astrology_provider;
                }

                $astrologer->save();

                DB::commit();
                return response()->json(['success' => 'Astrologer updated successfully.']);
            } catch (\Throwable $e) {
                DB::rollBack();
                \Log::error('AiAstrologerController::update failed.', [
                    'astrologer_id' => $id,
                    'error' => $e->getMessage(),
                    'file' => $e->getFile(),
                    'line' => $e->getLine(),
                ]);
                return response()->json(['error' => 'Something went wrong: ' . $e->getMessage()], 500);
            }
        }

        /**
         * Enable/disable an AI Astrologer (Phase 2). Disabling only hides the
         * astrologer from customer-facing listings — existing chat history and
         * wallet transactions tied to it are left untouched.
         */
        public function toggleStatus(Request $request, $id)
        {
            if (!Auth::guard('web')->check()) {
                return response()->json(['error' => 'Access Denied.'], 403);
            }

            try {
                $astrologer = AiAstrologer::findOrFail($id);
                $astrologer->isActive = (int) $request->input('isActive', !$astrologer->isActive) ? 1 : 0;
                $astrologer->save();

                return response()->json(['success' => 'Status updated successfully.', 'isActive' => (bool) $astrologer->isActive]);
            } catch (\Exception $e) {
                return response()->json(['error' => 'Something went wrong: ' . $e->getMessage()], 500);
            }
        }

        public function destroy($id)
        {
            try {
                $astrologer = AiAstrologer::findOrFail($id);

                if ($astrologer->image) {
                    $oldImagePath = public_path($astrologer->image);
                    if (file_exists($oldImagePath)) {
                        unlink($oldImagePath);
                    }
                }

                $astrologer->delete();

                return response()->json(['success' => 'Astrologer deleted successfully.']);
            } catch (\Exception $e) {
                return response()->json(['error' => 'Something went wrong: ' . $e->getMessage()], 500);
            }
        }

        public function aiAstrologerList(){
            try {
                $userId='';
                if(authcheck()){
                    $userId=authcheck()['id'];
                }
                // $getsystemflag  = Http::withoutVerifying()->post(url('/') . '/api/getSystemFlag')->json();
                $session = new Session();
                $token = $session->get('token');
                $getsystemflag = Http::withoutVerifying()->post(url('/') . '/api/getSystemFlag',[
                    'token' => $token,
                    ])->json();
                    $getsystemflag  = collect($getsystemflag['recordList']);
                    $currency       = $getsystemflag->where('name', 'currencySymbol')->first();


                    // if (authcheck()) {
                    // Inactive AI Astrologers must never appear to customers — enable/disable is admin-only.
                    $aiAstrologers = AiAstrologer::where('isActive', 1)
                    ->orderBy('sort_order', 'asc')
                    ->orderBy('id', 'desc')
                    ->whereNull('type')
                    ->get()
                    ->map(function($astro) {
                        $astro->primary_skills_names    = $astro->primarySkills()->pluck('name');
                        $astro->all_skills_names        = $astro->allSkills()->pluck('name');
                        $astro->categories_names        = $astro->astrologerCategories()->pluck('name');
                        $astro->languages_names          = $astro->languagesList()->pluck('languageName');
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

                    // Matches exactly what the AI Astrologer pipeline itself requires
                    // (OpenAIService::resolveAstrologyContext) — DOB, time, place from
                    // users, plus lat/lon/timezone from intakeform. Checking the same
                    // condition here means an incomplete profile is caught before the
                    // chat even opens, instead of surfacing mid-conversation.
                    $isProfileComplete = false;
                    if ($userId) {
                        $profileUser = DB::table('users')->where('id', $userId)->first(['birthDate', 'birthTime', 'birthPlace']);
                        $intake = DB::table('intakeform')->where('userId', $userId)->latest()->first(['latitude', 'longitude', 'timezone']);
                        $isProfileComplete = $profileUser
                            && $profileUser->birthDate && $profileUser->birthDate !== '1970-01-01'
                            && $profileUser->birthTime
                            && $profileUser->birthPlace
                            && $intake && $intake->latitude !== null && $intake->longitude !== null && $intake->timezone;
                    }

                    return view('pages.ai-astrologer.ai-astrologer-chat-list', compact('aiAstrologers','currency','isFreeAvailable','wallet_amount','isProfileComplete'));
                    // } else {
                    //     return response()->json(['warning' => 'Access Denied: You must be logged in to view this page. Please log in to continue.'], 403);

                    // }
                } catch (Exception $e) {
                    return dd($e->getMessage());
                }
            }

            /**
             * Step 1 of starting a chat (read-only): checks the wallet can cover the WHOLE
             * selected duration (configured rate x minutes, computed server-side) and tells
             * the page whether an earlier conversation with this astrologer can be continued.
             * Nothing is created here — the paid session starts in startAiChatSession().
             */
            public function aiChatButton(Request $request){
                if (!authcheck()) {
                    return response()->json(['warning' => 'Access Denied: You must be logged in to view this page. Please log in to continue.', 'status' => 403], 403);
                }

                $userId        = authcheck()['id'];
                $astrologerId  = (int) $request->astrologerId;
                $chatDuration  = (int) $request->chat_duration;

                $preview = app(\App\Services\AiChatSessionService::class)->preview($userId, $astrologerId, $chatDuration);
                if (!$preview['ok']) {
                    return response()->json(['warning' => $preview['message'], 'status' => 400], 200);
                }

                $quote = $preview['quote'];
                if (!$preview['has_live_session'] && !$quote['sufficient']) {
                    return response()->json([
                        'warning'       => 'Balance too low! Please top up your wallet to proceed.',
                        'needAmount'    => round($quote['total'], 2),
                        'userBalance'   => $quote['balance'],
                        'status'        => 400,
                    ], 200);
                }

                return response()->json([
                    'success'       => 'Please wait for a second!',
                    'userId'        => $userId,
                    'astrologerId'  => $astrologerId,
                    'charge'        => $quote['rate_per_minute'],
                    'chat_duration' => $quote['selected_seconds'],
                    'total'         => $quote['total'],
                    'is_free'       => $quote['is_free'],
                    'hasPrevious'   => $preview['previous'] !== null,
                    'previous'      => $preview['previous'],
                    'status'        => 200,
                ], 200);
            }

            /**
             * Step 2: creates the paid session (or returns the one already running, so a
             * double click / second tab / retry can never create or charge twice).
             */
            public function startAiChatSession(Request $request)
            {
                if (!authcheck()) {
                    return response()->json(['warning' => 'Access Denied: You must be logged in to view this page. Please log in to continue.', 'status' => 403], 403);
                }

                $request->validate([
                    'astrologer_id' => 'required|integer',
                    'chat_duration' => 'required|integer|min:60',
                    'mode'          => 'nullable|in:continue,new',
                ]);

                $svc    = app(\App\Services\AiChatSessionService::class);
                $result = $svc->start(authcheck()['id'], (int) $request->astrologer_id, (int) $request->chat_duration, $request->mode);

                if (!$result['ok']) {
                    $status = $result['code'] === 'MODE_REQUIRED' ? 409 : 400;
                    return response()->json(['warning' => $result['message'], 'code' => $result['code'], 'status' => $status], 200);
                }

                return response()->json([
                    'success'       => 'Chat session started.',
                    'session'       => $svc->snapshot($result['session']),
                    'redirect'      => route('ai.chatting.page') . '?session=' . $result['session']->session_token,
                    'status'        => 200,
                ], 200);
            }

            /** Server clock for the timer: the page re-syncs from this instead of trusting its own countdown. */
            public function aiChatSessionStatus(Request $request)
            {
                if (!authcheck()) {
                    return response()->json(['warning' => 'Access Denied', 'status' => 403], 403);
                }
                $svc     = app(\App\Services\AiChatSessionService::class);
                $session = $svc->findForCustomer((string) $request->query('session'), authcheck()['id']);
                if (!$session) {
                    return response()->json(['warning' => 'Session not found.', 'status' => 404], 404);
                }
                if ($session->status === 'active' && !$session->isLive()) {
                    $session = $svc->settle($session, 'user');
                }

                return response()->json(['session' => $svc->snapshot($session), 'status' => 200]);
            }

            public function aiChattingPage(Request $request)
            {
                if (authcheck()) {
                    $svc     = app(\App\Services\AiChatSessionService::class);
                    $session = $svc->findForCustomer((string) $request->query('session'), authcheck()['id']);

                    if ($session && $session->status === 'active' && !$session->isLive()) {
                        $svc->settle($session, 'user');
                        $session = $session->fresh();
                    }
                    // No (or an already finished) session = no chat. The old URL carried the
                    // duration in the query string, which let anyone open a chat page for free.
                    if (!$session || $session->status !== 'active') {
                        return redirect()->route('ai.chat.list')->with('error', 'Your chat session has ended. Please start a new chat.');
                    }

                    $astrologerId     = $session->ai_astrologer_id;
                    $charge           = (float) $session->rate_per_minute;
                    $chatDuration     = $session->selected_duration / 60;
                    $remainingSeconds = $session->remainingSeconds();
                    $sessionToken     = $session->session_token;
                    $isFreeSession    = (bool) $session->is_free;
                    $astrologer       = AiAstrologer::where('id', $astrologerId)->first();

                    return view('pages.ai-astrologer.ai-astrologer-chat-page', compact('astrologerId', 'charge', 'chatDuration', 'astrologer', 'remainingSeconds', 'sessionToken', 'isFreeSession'));
                } else {
                    return response()->json(['warning' => 'Access Denied: You must be logged in to view this page. Please log in to continue.'], 403);

                }
            }

            /**
             * Phase 3: lets a customer reopen their own AI conversation with an
             * astrologer. Strictly scoped to the authenticated customer's own
             * conversation — never accepts or exposes another customer's
             * messages, and never returns internal fields (tokens/provider/
             * error_code/model) which are admin-only.
             */
            public function getConversationHistory(Request $request)
            {
                if (!authcheck()) {
                    return response()->json(['warning' => 'Access Denied: You must be logged in to view this page. Please log in to continue.'], 403);
                }

                $astrologerId = (int) $request->query('astrologerId');
                $customerId = authcheck()['id'];

                // Only an 'active' conversation counts as "history to resume" —
                // once a session is closed (closeActive() runs when a new paid
                // chat starts, in aiChatButton()), it must never be replayed
                // here again. Without this filter, opening a brand-new chat
                // still found that just-closed conversation (it was still the
                // most recent row) and replayed its whole old transcript
                // before the customer had sent a single new message.
                $conversation = \App\Models\AiAstrologerModel\AiConversation::where('customer_id', $customerId)
                    ->where('ai_astrologer_id', $astrologerId)
                    ->where('status', 'active')
                    ->latest('id')
                    ->first();

                if (!$conversation) {
                    return response()->json(['conversationId' => null, 'messages' => []]);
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
                ]);
            }

            /**
             * End of chat. With a session token the server clock decides the duration and
             * the bill (any client-sent duration is ignored). Without a token (old pages)
             * it goes through AiChatSessionService::settleLegacy().
             */
            public function storeAiChatHistory(Request $request){
                if (authcheck()) {
                    $svc = app(\App\Services\AiChatSessionService::class);
                    $userId = authcheck()['id'];

                    if ($request->filled('session_token')) {
                        $session = $svc->endByToken((string) $request->session_token, $userId);
                        if (!$session) {
                            return response()->json(['error' => 'Session not found.'], 404);
                        }
                    } else {
                        $result = $svc->settleLegacy($userId, (int) $request->astrologer_id, (int) $request->actualDuration, $request->chatDuration ? (int) $request->chatDuration : null);
                        if (!$result['ok']) {
                            return response()->json(['error' => $result['message']], 404);
                        }
                    }

                    // Balance AFTER billing, so the page can decide whether to nudge for a recharge.
                    $walletBalance = (float) (DB::table('user_wallets')->where('userId', $userId)->value('amount') ?? 0);
                    return response()->json(['message' => 'Chat ended successfully!', 'wallet_balance' => $walletBalance]);
                } else {
                    return response()->json(['warning' => 'Access Denied: You must be logged in to view this page. Please log in to continue.'], 403);
                }
            }

        }
