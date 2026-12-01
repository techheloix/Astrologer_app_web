<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    // Adds the "12 Months Prediction" and "Matching PDF" paid products. Their default prices
    // (INR / USD) can be changed from Admin > Kundali Amount.
    public function up(): void
    {
        foreach ([
            '12_month_prediction' => [99, 2],
            'matching' => [99, 2],
        ] as $type => [$inr, $usd]) {
            if (!DB::table('kundali_prices')->where('type', $type)->exists()) {
                DB::table('kundali_prices')->insert([
                    'type' => $type,
                    'price' => $inr,
                    'price_usd' => $usd,
                    'created_at' => now(),
                    'updated_at' => now(),
                ]);
            }
        }

        // Vedic-API matching PDFs already queued for a boy/girl pair, so repeat downloads
        // don't spend Vedic credits (or wallet money) again.
        Schema::create('kundali_matching_pdf_links', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('male_kundali_id');
            $table->unsignedBigInteger('female_kundali_id');
            $table->string('style', 10)->default('north');
            $table->string('lang', 10)->default('en');
            $table->text('link');
            $table->timestamp('paid_at')->nullable();
            $table->timestamps();
            $table->unique(['male_kundali_id', 'female_kundali_id', 'style', 'lang'], 'kundali_matching_pdf_links_unique');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('kundali_matching_pdf_links');
        DB::table('kundali_prices')->whereIn('type', ['12_month_prediction', 'matching'])->delete();
    }
};
