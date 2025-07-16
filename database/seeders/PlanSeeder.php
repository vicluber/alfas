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
            // Accepted plan for a tourist that already expired
            [
                'user_email' => 'dmartinez@example.com',
                'invoice_id' => 1,
                'file_id' => null,
                'token' => Str::random(64),
                'active' => true,
                'starting_date' => '2025-01-01',
                'ending_date' => '2025-06-01',
                'city_id' => 1,
            ],
            // Accepted plan for a tourist that is still valid
            [
                'user_email' => 'tjackson@example.com',
                'invoice_id' => 2,
                'file_id' => null,
                'token' => Str::random(64),
                'active' => true,
                'starting_date' => '2025-07-01',
                'ending_date' => '2025-12-31',
                'city_id' => 1,
            ],
            // Plans that haven't been accepted yet
            [
                'user_email' => 'hostuser@alfas.com',
                'invoice_id' => null,
                'file_id' => null,
                'token' => Str::random(64),
                'active' => false,
                'starting_date' => '2025-04-01',
                'ending_date' => '2025-10-01',
            ],
            [
                'user_email' => 'bjohnson@example.com',
                'invoice_id' => null,
                'file_id' => null,
                'token' => Str::random(64),
                'active' => false,
                'starting_date' => '2025-04-01',
                'ending_date' => '2025-07-01',
            ],
            [
                'user_email' => 'pending1@example.com',
                'invoice_id' => null,
                'file_id' => null,
                'token' => Str::random(64),
                'active' => false,
                'starting_date' => '2025-04-01',
                'ending_date' => '2025-12-31',
            ],
            [
                'user_email' => 'pending2@example.com',
                'invoice_id' => null,
                'file_id' => null,
                'token' => Str::random(64),
                'active' => false,
                'starting_date' => '2025-03-15',
                'ending_date' => '2025-09-15',
            ],
            [
                'user_email' => 'pending3@example.com',
                'invoice_id' => null,
                'file_id' => null,
                'token' => Str::random(64),
                'active' => false,
                'starting_date' => '2025-05-01',
                'ending_date' => '2025-10-31',
            ],
        ];

        foreach ($plans as $plan) {
            Plan::create($plan);
        }
    }
}
