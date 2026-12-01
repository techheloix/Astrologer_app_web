<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        if (DB::table('systemflag')->where('name', 'AiFirstFiveMinFreeChat')->exists()) {
            return;
        }

        DB::table('systemflag')->insert([
            'valueType' => 'Radio',
            'name' => 'AiFirstFiveMinFreeChat',
            'value' => '1',
            'isActive' => 1,
            'isDelete' => 0,
            'displayName' => 'First 5 minutes AI chat free',
            'description' => 'When enabled, a customer\'s first AI astrologer chat is free for up to 5 minutes (web and app).',
            'flagGroupId' => 1,
            'parent_id' => 0,
            'viewenable' => 1,
            'created_at' => now(),
            'updated_at' => now(),
        ]);
    }

    public function down(): void
    {
        DB::table('systemflag')->where('name', 'AiFirstFiveMinFreeChat')->delete();
    }
};
