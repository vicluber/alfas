<?php

namespace App\Console\Commands;

use Illuminate\Console\Command;
use App\Models\User;
use App\Models\Plan;
use Carbon\Carbon;

class ExpirePlans extends Command
{
    /**
     * The name and signature of the console command.
     *
     * @var string
     */
    protected $signature = 'plans:expire';

    /**
     * The console command description.
     *
     * @var string
     */
    protected $description = 'Marks expired plans as inactive';

    /**
     * Execute the console command.
     */
    public function handle(): int
    {
        $today = Carbon::today();

        $expiredPlans = Plan::where('active', true)
            ->whereDate('ending_date', '<', $today)
            ->get();
        
        $updated = 0;

        foreach ($expiredPlans as $plan) {
            $plan->active = false;
            $plan->save();
            $updated++;
        }

        $this->info("Marked {$updated} plans as inactive.");

        return Command::SUCCESS;
    }
}
