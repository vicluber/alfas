<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\Agency;
use App\Models\Person;

class AgenciesSeeder extends Seeder
{
    public function run()
    {
        $this->command->info('Creating agencies...');

        // Neuquén Capital - 5 agencies
        $agencies = [
            // Neuquén agencies (IDs 1-5)
            ['id' => 1, 'name' => 'Viajes Neuquén Travel', 'city_id' => 4634, 'state_id' => 20, 'alfa_module_id' => 5],
            ['id' => 2, 'name' => 'Patagonia Tours Neuquén', 'city_id' => 4634, 'state_id' => 20, 'alfa_module_id' => 5],
            ['id' => 3, 'name' => 'Neuquén Adventure Agency', 'city_id' => 4634, 'state_id' => 20, 'alfa_module_id' => 5],
            ['id' => 4, 'name' => 'Travel Experts Neuquén', 'city_id' => 4634, 'state_id' => 20, 'alfa_module_id' => 5],
            ['id' => 5, 'name' => 'Tourism Neuquén Agency', 'city_id' => 4634, 'state_id' => 20, 'alfa_module_id' => 5],

            // Bariloche agencies (IDs 6-10)
            ['id' => 6, 'name' => 'Bariloche Travel Experts', 'city_id' => 12451, 'state_id' => 22, 'alfa_module_id' => 5],
            ['id' => 7, 'name' => 'Lakes & Mountains Tours', 'city_id' => 12451, 'state_id' => 22, 'alfa_module_id' => 5],
            ['id' => 8, 'name' => 'Bariloche Adventure Co', 'city_id' => 12451, 'state_id' => 22, 'alfa_module_id' => 5],
            ['id' => 9, 'name' => 'Patagonia Tourism Bariloche', 'city_id' => 12451, 'state_id' => 22, 'alfa_module_id' => 5],
            ['id' => 10, 'name' => 'Travel Solutions Bariloche', 'city_id' => 12451, 'state_id' => 22, 'alfa_module_id' => 5],
        ];

        foreach ($agencies as $agencyData) {
            $agency = Agency::create([
                'id' => $agencyData['id'],
                'name' => $agencyData['name'],
                'city_id' => $agencyData['city_id'],
                'state_id' => $agencyData['state_id'],
                'neighborhood_id' => null,
                'company_email' => 'agency_' . $agencyData['id'] . '@alfas.com.ar',
                'tax_number' => null,
                'owner_id' => $agencyData['id'], // References person with same ID
                'alfa_module_id' => $agencyData['alfa_module_id'],
            ]);

            // Update the person with agency_id
            $person = Person::find($agencyData['id']);
            $person->agency_id = $agency->id;
            $person->save();

            $this->command->info("   ✓ Created: {$agencyData['name']} (ID: {$agencyData['id']})");
        }

        $this->command->info("✅ Created 10 agencies total");
        $this->command->info('   - 5 agencies in Neuquén Capital (all Turismo)');
        $this->command->info('   - 5 agencies in San Carlos de Bariloche (all Turismo)');
    }
}
