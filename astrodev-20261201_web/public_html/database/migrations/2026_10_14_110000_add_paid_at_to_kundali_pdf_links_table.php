<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    // Set when the user's wallet has been charged for this PDF, so re-downloads are free.
    public function up(): void
    {
        Schema::table('kundali_pdf_links', function (Blueprint $table) {
            $table->timestamp('paid_at')->nullable()->after('link');
        });
    }

    public function down(): void
    {
        Schema::table('kundali_pdf_links', function (Blueprint $table) {
            $table->dropColumn('paid_at');
        });
    }
};
