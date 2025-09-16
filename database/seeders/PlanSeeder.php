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
                'city_id' => 2,
                'alfa_module_id' => 1, // Tourism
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
                'city_id' => 3,
                'alfa_module_id' => 1, // Tourism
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
                'city_id' => 4,
                'alfa_module_id' => 1, // Tourism
            ],
            [
                'user_email' => 'bjohnson@example.com',
                'invoice_id' => null,
                'file_id' => null,
                'token' => Str::random(64),
                'active' => false,
                'starting_date' => '2025-04-01',
                'ending_date' => '2025-07-01',
                'city_id' => 5,
                'alfa_module_id' => 1, // Tourism
            ],
            [
                'user_email' => 'pending1@example.com',
                'invoice_id' => null,
                'file_id' => null,
                'token' => Str::random(64),
                'active' => false,
                'starting_date' => '2025-04-01',
                'ending_date' => '2025-12-31',
                'city_id' => 6,
                'alfa_module_id' => 1, // Tourism
            ],
            [
                'user_email' => 'pending2@example.com',
                'invoice_id' => null,
                'file_id' => null,
                'token' => Str::random(64),
                'active' => false,
                'starting_date' => '2025-03-15',
                'ending_date' => '2025-09-15',
                'city_id' => 7,
                'alfa_module_id' => 2, // Cosmetics plan
            ],
            [
                'user_email' => 'pending3@example.com',
                'invoice_id' => null,
                'file_id' => null,
                'token' => Str::random(64),
                'active' => false,
                'starting_date' => '2025-05-01',
                'ending_date' => '2025-10-31',
                'city_id' => 8,
                'alfa_module_id' => 1, // Tourism
            ],
            [
                'user_email' => 'wtorres@example.com',
                'invoice_id' => 3,
                'file_id' => null,
                'token' => Str::random(64),
                'active' => true,
                'starting_date' => '2024-08-01',
                'ending_date' => '2025-02-01',
                'city_id' => 9,
                'alfa_module_id' => 1, // Tourism
            ],
            [
                'user_email' => 'jlopez@example.com',
                'invoice_id' => 4,
                'file_id' => null,
                'token' => Str::random(64),
                'active' => true,
                'starting_date' => '2024-01-01',
                'ending_date' => '2024-03-01',
                'city_id' => 10,
                'alfa_module_id' => 1, // Tourism
            ],
            [
                'user_email' => 'tourist1@example.com',
                'invoice_id' => 5,
                'file_id' => null,
                'token' => Str::random(64),
                'active' => true,
                'starting_date' => '2025-07-01',
                'ending_date' => '2025-12-31',
                'city_id' => 11,
                'alfa_module_id' => 1, // Tourism
            ],
            [
                'user_email' => 'tourist2@example.com',
                'invoice_id' => 6,
                'file_id' => null,
                'token' => Str::random(64),
                'active' => true,
                'starting_date' => '2025-07-01',
                'ending_date' => '2025-12-31',
                'city_id' => 12,
                'alfa_module_id' => 2, // Cosmetics plan
            ],
            [
                'user_email' => 'tourist3@example.com',
                'invoice_id' => 7,
                'file_id' => null,
                'token' => Str::random(64),
                'active' => true,
                'starting_date' => '2025-07-01',
                'ending_date' => '2025-12-31',
                'city_id' => 13,
                'alfa_module_id' => 1, // Tourism
            ],
        ];

        foreach ($plans as $plan) {
            Plan::create($plan);
        }
    }
}
