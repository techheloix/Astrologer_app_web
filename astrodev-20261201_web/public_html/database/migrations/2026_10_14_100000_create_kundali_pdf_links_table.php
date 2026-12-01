<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    // Vedic-API PDFs already queued for a kundali, so repeat downloads don't
    // spend Vedic credits again.
    public function up(): void
    {
        Schema::create('kundali_pdf_links', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('kundali_id');
            $table->string('pdf_type', 20);
            $table->string('style', 10)->default('north');
            $table->string('lang', 10)->default('en');
            $table->text('link');
            $table->timestamps();
            $table->unique(['kundali_id', 'pdf_type', 'style', 'lang'], 'kundali_pdf_links_unique');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('kundali_pdf_links');
    }
};
