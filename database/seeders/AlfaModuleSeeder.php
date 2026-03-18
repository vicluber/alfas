<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\AlfaModule;

class AlfaModuleSeeder extends Seeder
{
    public function run(): void
    {
        $modules = [
            [
                'name'                       => 'Cosmética',
                'client_price'               => 3500.00,
                'agent_price'                => 2500.00,
                'market_markup'              => 50.00,
                'minimum_discount_threshold' => 30000.00,
                'plan_duration'              => 30,
                'purchase_redemption_days'   => 2,
            ],
            [
                'name'                       => 'Nutrición',
                'client_price'               => 3500.00,
                'agent_price'                => 2500.00,
                'market_markup'              => 50.00,
                'minimum_discount_threshold' => 30000.00,
                'plan_duration'              => 30,
                'purchase_redemption_days'   => 2,
            ],
            [
                'name'                       => 'Hogar',
                'client_price'               => 3500.00,
                'agent_price'                => 2500.00,
                'market_markup'              => 50.00,
                'minimum_discount_threshold' => 30000.00,
                'plan_duration'              => 30,
                'purchase_redemption_days'   => 2,
            ],
            [
                'name'                       => 'Turismo',
                'client_price'               => 150.00,
                'agent_price'                => 100.00,
                'market_markup'              => 50.00,
                'minimum_discount_threshold' => 3000.00,
                'plan_duration'              => 1,
                'purchase_redemption_days'   => 2,
            ],
        ];

        foreach ($modules as $module) {
            AlfaModule::firstOrCreate(['name' => $module['name']], $module);
        }
    }
}
