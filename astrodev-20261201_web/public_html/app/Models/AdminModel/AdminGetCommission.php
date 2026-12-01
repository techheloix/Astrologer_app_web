<?php

namespace App\Models\AdminModel;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\Auth;

class AdminGetCommission extends Model
{
    use HasFactory;

    public $appends=['amount'];

    /**
     * Record an AI chat order's amount as admin earning (AI astrologers get no payout,
     * so the whole charge is admin earning). Reuses the 'chat' commission type.
     */
    public static function recordAiChat($orderId, $userId, $amount, $conversionRate = 1)
    {
        return \DB::table('admin_get_commissions')->insert([
            'commissionTypeId'        => 1,
            'amount'                  => $amount,
            'commissionId'            => null,
            'description'             => 'aiChat',
            'orderId'                 => $orderId,
            'createdBy'               => $userId,
            'modifiedBy'              => $userId,
            'inr_usd_conversion_rate' => $conversionRate ?: 1,
            'created_at'              => now(),
            'updated_at'              => now(),
        ]);
    }

    /**
     * Record a paid Kundali / Matching PDF as admin earning (the whole price is ours, no payout).
     * $label is e.g. 'small', 'large', '12_month_prediction', 'matching'.
     */
    public static function recordKundaliPdf($label, $userId, $amount, $conversionRate = 1)
    {
        return \DB::table('admin_get_commissions')->insert([
            'commissionTypeId'        => 3, // 'report'
            'amount'                  => $amount,
            'commissionId'            => null,
            'description'             => 'kundaliPdf:' . $label,
            'orderId'                 => null,
            'createdBy'               => $userId,
            'modifiedBy'              => $userId,
            'inr_usd_conversion_rate' => $conversionRate ?: 1,
            'created_at'              => now(),
            'updated_at'              => now(),
        ]);
    }

    public function getAmountAttribute($val)
    {
        /*
        $usdtoinrvalue=convertusdtoinr($this->attributes['amount'],$this->inr_usd_conversion_rate?:1);
        $country = '';
        if(authcheck() || Auth::guard('api')->user()){
            $authCountry = isset(authcheck()['country'])?authcheck()['country']:Auth::guard('api')->user()->country;
            $country = strtolower($authCountry) == 'india' ? 'india' : 'international';
        }
        elseif(astroauthcheck()){
            $astroCountry = isset(astroauthcheck()['country'])?astroauthcheck()['country']:Auth::guard('api')->user()->country;
            $country = strtolower($astroCountry) == 'india' ? 'india' : 'international';
        }elseif(Auth::guard('web')->user()){
            $country = strtolower('India') == 'india' ? 'india' : 'international';
        }
        return ($country=='india'?$usdtoinrvalue:$this->attributes['amount']);
        */
        
        $usdtoinrvalue=convertinrtousd($this->attributes['amount'],$this->inr_usd_conversion_rate?:1);
        $country = '';
        if(authcheck() || Auth::guard('api')->user()){
            $authCountryCode = isset(authcheck()['countryCode'])?authcheck()['countryCode']:Auth::guard('api')->user()->countryCode;
            $country = strtolower($authCountryCode) == '+91' ? 'india' : 'international';
        }
        elseif(astroauthcheck()){
            $astroCountryCode = isset(astroauthcheck()['countryCode'])?astroauthcheck()['countryCode']:Auth::guard('api')->user()->countryCode;
            $country = strtolower($astroCountryCode) == '+91' ? 'india' : 'international';
        }elseif(Auth::guard('web')->user()){
            $country = strtolower('India') == 'india' ? 'india' : 'international';
        }
        return ($country!='india' ? $usdtoinrvalue : $this->attributes['amount']);
    }

}
