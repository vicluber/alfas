<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\Plan;

class PlanSeeder extends Seeder
{
    public function run(): void
    {
        $plans = [
            ['user_id' => 1, 'invoice_id' => 1, 'starting_date' => '2025-04-01', 'ending_date' => '2025-10-01'],
            ['user_id' => 2, 'invoice_id' => 2, 'starting_date' => '2025-04-01', 'ending_date' => '2025-07-01'],
            ['user_id' => 3, 'invoice_id' => 3, 'starting_date' => '2025-04-01', 'ending_date' => '2025-12-31'],
            ['user_id' => 4, 'invoice_id' => 4, 'starting_date' => '2025-03-15', 'ending_date' => '2025-09-15'],
            ['user_id' => 5, 'invoice_id' => 5, 'starting_date' => '2025-05-01', 'ending_date' => '2025-11-01'],
        ];

        foreach ($plans as $plan) {
            Plan::create($plan);
        }
    }
}
