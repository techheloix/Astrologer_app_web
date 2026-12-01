<?php

namespace App\Console\Commands;

use App\Services\AiChatSessionService;
use Illuminate\Console\Command;

class SettleAiChatSessions extends Command
{
    protected $signature = 'ai-chat:settle-expired';

    protected $description = 'Bill and close AI chat sessions whose time ran out without the customer ending them (e.g. tab closed)';

    public function handle(AiChatSessionService $service): int
    {
        $count = $service->settleAllExpired();
        $this->info("Settled {$count} expired AI chat session(s).");

        return self::SUCCESS;
    }
}
