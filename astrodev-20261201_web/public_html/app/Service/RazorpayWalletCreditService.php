<?php

namespace App\Service;

use App\Models\UserModel\Payment;
use App\Models\UserModel\UserWallet;
use Carbon\Carbon;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;

/**
 * Credits a wallet recharge on the SERVER side once Razorpay reports the
 * payment as captured, so the result no longer depends on the customer's
 * browser completing the redirect back to /payment-response.
 *
 * Safe to call any number of times (browser path, payment-process hook,
 * scheduled reconcile): the payment row is locked and only a
 * pending/failed row is ever credited, exactly once.
 */
class RazorpayWalletCreditService
{
    /**
     * @param int|string $payId  payment.id of our own pending payment row
     * @param array      $rzp    Razorpay payment entity as array
     * @return string            credited | already_done | skipped:<reason>
     */
    public function credit($payId, array $rzp): string
    {
        $payId = (int) $payId;
        $rzpId = $rzp['id'] ?? null;

        if ($payId <= 0 || !$rzpId) {
            return 'skipped:no_pay_id';
        }
        if (($rzp['status'] ?? null) !== 'captured') {
            return 'skipped:not_captured';
        }

        // If checkout stamped our payment id into Razorpay notes, it must match.
        $notePayId = $rzp['notes']['pay_id'] ?? null;
        if ($notePayId !== null && $notePayId !== '' && (int) $notePayId !== $payId) {
            Log::warning('Razorpay credit: notes.pay_id mismatch', ['pay_id' => $payId, 'rzp' => $rzpId]);
            return 'skipped:notes_mismatch';
        }

        return DB::transaction(function () use ($payId, $rzp, $rzpId) {
            $payment = Payment::where('id', $payId)->lockForUpdate()->first();

            if (!$payment) {
                return 'skipped:payment_not_found';
            }
            if ($payment->paymentStatus === 'success') {
                return 'already_done';
            }
            // 'failed' is allowed: payment:status-update flips slow pending rows to failed after 5 min.
            if (!in_array($payment->paymentStatus, ['pending', 'failed'], true)) {
                return 'skipped:status_' . $payment->paymentStatus;
            }
            if (($payment->payment_for ?: 'wallet') !== 'wallet') {
                return 'skipped:not_wallet_payment';
            }
            if (Payment::where('paymentReference', $rzpId)->where('paymentStatus', 'success')->exists()) {
                return 'skipped:razorpay_id_already_used';
            }

            // Razorpay amount (paise) must equal what we asked the user to pay (amount incl. GST).
            if (abs(($rzp['amount'] / 100) - (float) $payment->amount) > 0.01) {
                Log::warning('Razorpay credit: amount mismatch', [
                    'pay_id' => $payId, 'rzp' => $rzpId,
                    'rzp_amount' => $rzp['amount'] / 100, 'expected' => $payment->amount,
                ]);
                return 'skipped:amount_mismatch';
            }

            $gst = $payment->gst_amount ?? 0;
            $original = $payment->amount - $gst;
            $cashback = $payment->cashback_amount ?? 0;

            $payment->update([
                'paymentMode' => 'razorpay',
                'paymentReference' => $rzpId,
                'paymentStatus' => 'success',
                'amount' => $original,
            ]);

            // Use the raw DB value: UserWallet::amount is an accessor that converts INR->USD when
            // there is no logged-in Indian user (as in server-side/scheduler context).
            $wallet = DB::table('user_wallets')->where('userId', $payment->userId)->lockForUpdate()->first();
            if ($wallet) {
                DB::table('user_wallets')->where('id', $wallet->id)->update([
                    'amount' => ($wallet->amount ?? 0) + $original + $cashback,
                    'updated_at' => Carbon::now(),
                ]);
            } else {
                UserWallet::create([
                    'userId' => $payment->userId,
                    'amount' => $original + $cashback,
                    'createdBy' => $payment->userId,
                    'modifiedBy' => $payment->userId,
                ]);
            }

            if ($payment->cashback_amount != null) {
                $rate = DB::table('systemflag')->where('name', 'UsdtoInr')->value('value');
                DB::table('wallettransaction')->insert([
                    'userId' => $payment->userId,
                    'amount' => $payment->cashback_amount,
                    'isCredit' => true,
                    'transactionType' => 'Cashback',
                    'created_at' => Carbon::now(),
                    'updated_at' => Carbon::now(),
                    'inr_usd_conversion_rate' => $rate,
                ]);
            }

            Log::info('Razorpay wallet credited server-side', [
                'pay_id' => $payId, 'user_id' => $payment->userId, 'rzp' => $rzpId, 'credited' => $original + $cashback,
            ]);

            return 'credited';
        });
    }
}
