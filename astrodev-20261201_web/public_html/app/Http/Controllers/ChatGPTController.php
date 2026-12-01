<?php

namespace App\Http\Controllers;

use App\services\OpenAIService;
use Illuminate\Http\Request;

class ChatGPTController extends Controller
{
    protected $openAIService;
    
    public function __construct(OpenAIService $openAIService)
    {
        $this->openAIService = $openAIService;
    }
    
    public function ask(Request $request)
    {
        $validated = $request->validate([
            'message' => 'required|string',
            'astrologerId' => 'required',
            'isGreeting' => 'sometimes|boolean',
            'language' => 'nullable|string|max:10',
        ]);

        if (authcheck()) {
            // A regular AI astrologer only answers inside a live paid session (server clock),
            // so a page left open past the timer, or a hand-made request, gets no free replies.
            // The Master bot has its own flow (askMaster) and is not gated here.
            $astrologer = \App\Models\AiAstrologerModel\AiAstrologer::find($validated['astrologerId']);
            if ($astrologer && $astrologer->type !== 'master'
                && !app(\App\Services\AiChatSessionService::class)->liveSession((int) authcheck()['id'], (int) $astrologer->id)) {
                return response()->json([
                    'message' => 'Your chat session has ended. Please start a new chat to continue.',
                    'code' => 'SESSION_ENDED',
                ], 402);
            }

            // $response = $this->openAIService->askChatGPT($validated['message']);
            $response = $this->openAIService->askChatGPT($validated['message'], $validated['astrologerId'], (bool) ($validated['isGreeting'] ?? false), $validated['language'] ?? null);

            return response()->json([
                'message' => $response,
            ]);
        } else {
            return response()->json(['warning' => 'Access Denied: You must be logged in to view this page. Please log in to continue.'], 403);
            
        }
    }

    public function askMaster(Request $request)
    {
        $validated = $request->validate([
            'message' => 'required|string',
            'isGreeting' => 'sometimes|boolean',
            'language' => 'nullable|string|max:10',
        ]);

        if (authcheck()) {
            $response = $this->openAIService->askChatGPTMaster($validated['message'], (bool) ($validated['isGreeting'] ?? false), $validated['language'] ?? null);

            return response()->json([
                'message' => $response,
                'status'  => 200,
            ],200);
        } else {
            return response()->json([
                'message' => 'Access Denied: You must be logged in to view this page. Please log in to continue.',
                'status'  =>403,
            ], 403);
            
        }
    }





    // protected $openAIService;
    
    // public function __construct(OpenAIService $openAIService)
    // {
    //     $this->openAIService = $openAIService;
    // }
    
    // public function ask(Request $request)
    // {
    //     $question = $request->input('message');
    //     $answer = $this->openAIService->askQuestion($question);
    
    //     return response()->json([
    //                 'message' => $response,
    //             ]);
    //     // return view('chat', ['question' => $question, 'answer' => $answer]);
    // }
    
    
}
