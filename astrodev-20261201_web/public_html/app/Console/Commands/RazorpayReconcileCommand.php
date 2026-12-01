<?php

namespace App\Console\Commands;

use App\Service\RazorpayWalletCreditService;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\Log;
use Razorpay\Api\Api as RazorpayAPI;

class RazorpayReconcileCommand extends Command
{
    protected $signature = 'razorpay:reconcile {--hours=48 : How far back to look}';

    protected $description = 'Credit wallets for Razorpay payments that were captured but never confirmed by the customer browser';

    public function handle(RazorpayWalletCreditService $service): int
    {
        try {
            $cfg = getArrayItem(configItem(), 'payments.gateway_configuration.razorpay', []);
            if (empty($cfg)) {
                return self::SUCCESS;
            }
            $live = empty($cfg['testMode']);
            $api = new RazorpayAPI(
                $live ? $cfg['razorpayLivekeyId'] : $cfg['razorpayTestingkeyId'],
                $live ? $cfg['razorpayLiveSecretkey'] : $cfg['razorpayTestingSecretkey']
            );

            $from = now()->subHours((int) $this->option('hours'))->timestamp;
            $skip = 0;
            do {
                $res = $api->payment->all(['from' => $from, 'count' => 100, 'skip' => $skip]);
                $items = $res->items ?? [];
                foreach ($items as $item) {
                    $p = $item->toArray();
                    $payId = $p['notes']['pay_id'] ?? null;
                    if (($p['status'] ?? '') !== 'captured' || !$payId) {
                        continue; // old checkouts carry no pay_id note; those are handled manually
                    }
                    $result = $service->credit($payId, $p);
                    if ($result === 'credited') {
                        $this->info("credited pay_id={$payId} {$p['id']}");
                    }
                }
                $skip += 100;
            } while (count($items) === 100);
        } catch (\Throwable $e) {
            Log::error('razorpay:reconcile failed: ' . $e->getMessage());
            return self::FAILURE;
        }

        return self::SUCCESS;
    }
}
