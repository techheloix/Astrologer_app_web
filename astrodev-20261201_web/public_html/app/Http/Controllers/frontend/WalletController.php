<?php

namespace App\Http\Controllers\frontend;

use App\Http\Controllers\Controller;
use App\Models\AdminModel\SystemFlag;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Artisan;
use Illuminate\Support\Facades\Http;
use Symfony\Component\HttpFoundation\Session\Session;

class WalletController extends Controller
{
    public function getMyWallet(Request $request)
    {
        Artisan::call('cache:clear');

        if(!authcheck())
            return redirect()->route('front.home');

        $session = new Session();
        $token = $session->get('token');

        // The transaction-history table on this page is paginated
        // (trans_page in the URL) — translate that into the startIndex/
        // fetchRecord params getUserById's wallet-transaction query already
        // supports, so each page actually shows different rows.
        $perPage = 20;
        $transPage = max(1, (int) $request->query('trans_page', 1));

        $getUserById = Http::withoutVerifying()->post(url('/') . '/api/getUserById',[
            'userId' => authcheck()['id'],
            'token' => $token,
            'startIndex' => ($transPage - 1) * $perPage,
            'fetchRecord' => $perPage,
        ])->json();



        $getProfile = Http::withoutVerifying()->post(url('/') . '/api/getProfile',[
            'token' => $token,
        ])->json();


        $getsystemflag = SystemFlag::all();
        $currency = $getsystemflag->where('name', 'currencySymbol')->first();



        return view('frontend.pages.my-wallet', [
            'getUserById' => $getUserById,
            'getProfile' => $getProfile,
            'currency' => $currency,
            'perPage' => $perPage,

        ]);
    }
    public function walletRecharge(Request $request)
    {
        Artisan::call('cache:clear');

        if(!authcheck())
            return redirect()->route('front.home');

        $session = new Session();
        $token = $session->get('token');


        $getRechargeAmount = Http::withoutVerifying()->post(url('/') . '/api/getRechargeAmount',['token' => $token])->json();
        $getsystemflag = SystemFlag::all();


        $gstvalue = $getsystemflag->where('name', 'Gst')->first();
        $currency = $getsystemflag->where('name', 'currencySymbol')->first();

        $getamount = collect($getRechargeAmount['recordList']);
        $selectedamount = $getamount->first();

        $getProfile = Http::withoutVerifying()->post(url('/') . '/api/getProfile',[
            'token' => $token,
        ])->json();


        return view('frontend.pages.wallet-recharge', [
            'getRechargeAmount' => $getRechargeAmount,
            'gstvalue' => $gstvalue,
            'currency' => $currency,
            'selectedamount' => $selectedamount,
            'getProfile' => $getProfile,

        ]);
    }


}
