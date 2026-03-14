<?php

namespace App\Console\Commands;

use Illuminate\Console\Command;
use App\Models\MarketProduct;

class ExpireMarketProducts extends Command
{
    protected $signature = 'market-products:expire';

    protected $description = 'Marks marketplace product listings as expired when their expiration date has passed';

    public function handle(): int
    {
        $expired = MarketProduct::where('status', 'available')
            ->whereNotNull('expires_at')
            ->where('expires_at', '<=', now())
            ->update(['status' => 'expired']);

        $this->info("Expired {$expired} marketplace product listings.");

        return Command::SUCCESS;
    }
}
