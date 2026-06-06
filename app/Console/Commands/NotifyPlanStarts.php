<?php

namespace App\Console\Commands;

use App\Mail\PlanStartedMail;
use App\Models\Plan;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\Mail;

class NotifyPlanStarts extends Command
{
    protected $signature = 'plans:notify-starts';
    protected $description = 'Send email notifications for plans that just started';

    public function handle(): int
    {
        // Find plans that started in the last 10 minutes and haven't been notified
        $plans = Plan::where('active', true)
            ->where('starting_at', '<=', now())
            ->where('starting_at', '>=', now()->subMinutes(10))
            ->whereNull('start_notified_at')
            ->get();

        foreach ($plans as $plan) {
            try {
                Mail::to($plan->user_email)->send(new PlanStartedMail($plan));
                $plan->update(['start_notified_at' => now()]);
                $this->line("Notified: {$plan->user_email}");
            } catch (\Exception $e) {
                $this->error("Failed to notify {$plan->user_email}: {$e->getMessage()}");
            }
        }

        $this->info("Sent {$plans->count()} plan start notifications.");
        return Command::SUCCESS;
    }
}
