<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\Plan;
use Illuminate\Support\Str;

class PlanSeeder extends Seeder
{
    public function run(): void
    {
        // Keep plans table clean - no seeded data
        $this->command->info('PlanSeeder: Keeping plans table clean (no seeded data)');
    }
}
