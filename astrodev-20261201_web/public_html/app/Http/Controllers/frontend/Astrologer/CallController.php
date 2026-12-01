<?php

namespace App\Http\Controllers\frontend\Astrologer;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Artisan;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Http;
use Symfony\Component\HttpFoundation\Session\Session;

class CallController extends Controller
{
    public function astrologercall(Request $request)
    {

        if(!astroauthcheck())
            return redirect()->route('front.astrologerlogin');

            $callrequest=DB::table('callrequest')->where('id',$request->callId)->first();

            if($callrequest->callStatus=='Completed' || $callrequest->callStatus=='Pending')
                return redirect()->route('front.astrologerindex');

            $session = new Session();
            $token = $session->get('astrotoken');

        Artisan::call('cache:clear');


        // $getUserNotification = Http::withoutVerifying()->post(url('/') . '/api/getUserNotification', [
        //     'token' => $token,
        // ])->json();



        $getUser = Http::withoutVerifying()->post(url('/') . '/api/getUserById', [
            'userId' => $callrequest->userId,
        ])->json();

        $agoraAppIdValue = DB::table('systemflag')
        ->where('name', 'AgoraAppId')
        ->select('value')
        ->first();



        return view('frontend.astrologers.pages.astrologer-callpage', [
            'getUser' => $getUser,
            'callrequest' => $callrequest,
            // 'getUserNotification' => $getUserNotification,
            'agoraAppIdValue' => $agoraAppIdValue,

        ]);
    }

    public function callStatus(Request $request)
    {
        $callId = $request->query('callId');

        $call =DB::table('callrequest')->where('id',$callId)->first();

        return response()->json(['call' => $call]);
    }

    // Kundali of the user on a call/chat, for the astrologer's side panel.
    // The browser can't call the API directly (it needs the internal key or the
    // owner's login), so check the astrologer owns this request and proxy it.
    public function userKundaliReport(Request $request)
    {
        $astro = astroauthcheck();
        if (!$astro) {
            return response()->json(['message' => 'Unauthorized'], 401);
        }

        $table = $request->type === 'chat' ? 'chatrequest' : 'callrequest';
        $row = DB::table($table)->where('id', $request->id)->first();
        if (!$row || (int) $row->astrologerId !== (int) $astro->astrologerId) {
            return response()->json(['message' => 'Forbidden'], 403);
        }

        return Http::withoutVerifying()->withHeaders(internalApiHeaders())
            ->post(url('/') . '/api/kundali/getKundaliReport', ['userId' => $row->userId])
            ->json();
    }
}
