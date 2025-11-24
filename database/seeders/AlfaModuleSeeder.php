<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\AlfaModule;

class AlfaModuleSeeder extends Seeder
{
    public function run(): void
    {
        $this->command->info('Creating Alfa Modules from production backup...');

        $modules = [
            [
                'id' => 5,
                'name' => 'Turismo',
                'client_price' => 1500.00,
                'agent_price' => 15000.00,
                'first_market_markup' => 50.00,
                'second_market_markup' => 60.00,
                'minimum_discount_threshold' => 30000.00,
                'plan_duration' => 7,
            ],
            [
                'id' => 2,
                'name' => 'Cosmética',
                'client_price' => 3500.00,
                'agent_price' => 2500.00,
                'first_market_markup' => 50.00,
                'second_market_markup' => 0.00,
                'minimum_discount_threshold' => 30000.00,
                'plan_duration' => 30,
            ],
            [
                'id' => 3,
                'name' => 'Nutrición',
                'client_price' => 3500.00,
                'agent_price' => 2500.00,
                'first_market_markup' => 50.00,
                'second_market_markup' => 0.00,
                'minimum_discount_threshold' => 30000.00,
                'plan_duration' => 30,
            ],
            [
                'id' => 4,
                'name' => 'Hogar',
                'client_price' => 3500.00,
                'agent_price' => 2500.00,
                'first_market_markup' => 50.00,
                'second_market_markup' => 0.00,
                'minimum_discount_threshold' => 30000.00,
                'plan_duration' => 30,
            ],
        ];

        foreach ($modules as $module) {
            AlfaModule::create($module);
            $this->command->info("   ✓ Created: {$module['name']} (ID: {$module['id']})");
        }

        $this->command->info("✅ Created 4 Alfa Modules");
        $this->command->info('   - Turismo: $1,500 (client) / $15,000 (agent) - 7 days');
        $this->command->info('   - Cosmética: $3,500 (client) / $2,500 (agent) - 30 days');
        $this->command->info('   - Nutrición: $3,500 (client) / $2,500 (agent) - 30 days');
        $this->command->info('   - Hogar: $3,500 (client) / $2,500 (agent) - 30 days');
    }
}
