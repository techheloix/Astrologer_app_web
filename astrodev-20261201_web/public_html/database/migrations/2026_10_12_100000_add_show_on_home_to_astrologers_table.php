<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        if (!Schema::hasColumn('astrologers', 'show_on_home')) {
            Schema::table('astrologers', function (Blueprint $table) {
                $table->boolean('show_on_home')->default(0);
            });
        }
    }

    public function down(): void
    {
        if (Schema::hasColumn('astrologers', 'show_on_home')) {
            Schema::table('astrologers', function (Blueprint $table) {
                $table->dropColumn('show_on_home');
            });
        }
    }
};
