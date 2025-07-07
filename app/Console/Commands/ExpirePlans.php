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
    protected $description = 'Downgrades tourist users to external_user when their plans expire';

    /**
     * Execute the console command.
     */
    public function handle(): int
    {
        $today = Carbon::today();

        $touristUsers = User::where('role', 'tourist')->get();
        $updated = 0;

        foreach ($touristUsers as $user) {
            $hasValidPlan = Plan::where('user_email', $user->email)
                ->where('active', true)
                ->whereDate('ending_date', '>=', $today)
                ->exists();

            if (! $hasValidPlan) {
                $user->role = 'external_user';
                $user->save();
                $updated++;
            }
        }

        $this->info("Updated {$updated} user roles.");

        return Command::SUCCESS;
    }
}
