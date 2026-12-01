<?php

namespace App\Http\Controllers;
use Auth;
use App\services\ApiOpenAIService;
use App\services\OpenAIService;
use Illuminate\Http\Request;

class ApiChatGPTController extends Controller
{
    protected $apiOpenAIService;
    protected $openAIService;

    public function __construct(ApiOpenAIService $apiOpenAIService, OpenAIService $openAIService)
    {
        $this->apiOpenAIService = $apiOpenAIService;
        $this->openAIService = $openAIService;
    }
    
    public function ask(Request $request)
    {
        $validated = $request->validate([
            'message' => 'required|string',
            'astrologerId' => 'required'
        ]);
        
        if (Auth::guard('api')->user()) {
            $response = $this->apiOpenAIService->askChatGPT($validated['message'], $validated['astrologerId']);

            return response()->json([
                'message' => $response,
                'status'  => 200,
            ],200);
        } else {
            return response()->json([
                'message' => 'Access Denied: You must be logged in to view this page. Please log in to continue.',
                'status'  => 403,
                ], 403);
            
        }
    }

    public function askMaster(Request $request)
    {
        $validated = $request->validate([
            'message' => 'required|string',
            'language' => 'nullable|string|max:10',
        ]);
        
        if (Auth::guard('api')->user()) {
            // Routed through the same grounded OpenAIService as the web/app
            // per-astrologer flow (Phase 1/2/3), instead of the older
            // ApiOpenAIService duplicate which never had Vedic API grounding,
            // personality settings, or Phase 3 conversation/message logging.
            $response = $this->openAIService->askChatGPTMaster($validated['message'], false, $validated['language'] ?? null);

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

    
}
