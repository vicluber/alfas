<?php

namespace App\Console\Commands;

use Illuminate\Console\Command;
use App\Models\Purchase;

class ExpirePurchases extends Command
{
    protected $signature = 'purchases:expire';

    protected $description = 'Marks paid purchases as expired when their redemption window has passed';

    public function handle(): int
    {
        $expired = Purchase::where('status', 'paid')
            ->whereNotNull('expires_at')
            ->where('expires_at', '<=', now())
            ->update(['status' => 'expired']);

        $this->info("Expired {$expired} purchases.");

        return Command::SUCCESS;
    }
}
