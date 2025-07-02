<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\Plan;
use Illuminate\Support\Str;

class PlanSeeder extends Seeder
{
    public function run(): void
    {
        $plans = [
            [
                'user_email' => 'hostuser@alfas.com',
                'invoice_id' => 1,
                'token' => Str::random(64),
                'active' => true,
                'starting_date' => '2025-04-01',
                'ending_date' => '2025-10-01'
            ],
            [
                'user_email' => 'bjohnson@example.com',
                'invoice_id' => 2,
                'token' => Str::random(64),
                'active' => true,
                'starting_date' => '2025-04-01',
                'ending_date' => '2025-07-01'
            ],
            [
                'user_email' => 'pending1@example.com',
                'invoice_id' => null,
                'token' => Str::random(64),
                'active' => false,
                'starting_date' => '2025-04-01',
                'ending_date' => '2025-12-31'
            ],
            [
                'user_email' => 'pending2@example.com',
                'invoice_id' => null,
                'token' => Str::random(64),
                'active' => false,
                'starting_date' => '2025-03-15',
                'ending_date' => '2025-09-15'
            ],
            [
                'user_email' => 'business@alfas.com',
                'invoice_id' => 5,
                'token' => Str::random(64),
                'active' => true,
                'starting_date' => '2025-05-01',
                'ending_date' => '2025-11-01'
            ],
        ];

        foreach ($plans as $plan) {
            Plan::create($plan);
        }
    }
}
