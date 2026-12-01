<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    // kundali_prices.type was an enum(small, medium, large), so the 12-month / matching rows added by the
    // previous migration were stored with a blank type. Widen the enum, repair those rows and set the launch
    // prices (admin can change them any time from Admin > Kundali Amount).
    public function up(): void
    {
        DB::statement("ALTER TABLE kundali_prices MODIFY type ENUM('small','medium','large','12_month_prediction','matching') NULL");

        // The blank rows were inserted in this order: 12_month_prediction, then matching.
        $blank = DB::table('kundali_prices')->where('type', '')->orderBy('id')->pluck('id')->all();
        foreach (['12_month_prediction', 'matching'] as $i => $type) {
            if (isset($blank[$i]) && !DB::table('kundali_prices')->where('type', $type)->exists()) {
                DB::table('kundali_prices')->where('id', $blank[$i])->update(['type' => $type]);
            }
        }

        foreach (['small' => [50, 1], 'large' => [150, 2], '12_month_prediction' => [500, 6]] as $type => [$inr, $usd]) {
            DB::table('kundali_prices')->where('type', $type)->update(['price' => $inr, 'price_usd' => $usd, 'updated_at' => now()]);
        }
    }

    public function down(): void
    {
        // Intentionally left as is: narrowing the enum again would blank the new rows.
    }
};
