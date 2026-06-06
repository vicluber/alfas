<?php

namespace App\Console;

use Illuminate\Console\Scheduling\Schedule;
use Illuminate\Foundation\Console\Kernel as ConsoleKernel;

class Kernel extends ConsoleKernel
{
    /**
     * Define the application's command schedule.
     */
    protected function schedule(Schedule $schedule): void
    {
        // $schedule->command('inspire')->hourly();

        // Expire plans close to their exact ending time
        $schedule->command('plans:expire')->everyTenMinutes();

        // Notify users when their scheduled plan starts
        $schedule->command('plans:notify-starts')->everyTenMinutes();

        // Expire marketplace product listings past their expiration date
        $schedule->command('market-products:expire')->daily();

        // Expire purchases whose redemption window has passed
        $schedule->command('purchases:expire')->daily();
    }

    /**
     * Register the commands for the application.
     */
    protected function commands(): void
    {
        $this->load(__DIR__.'/Commands');

        require base_path('routes/console.php');
    }
}
