<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\Business;
use App\Models\Person;

class BusinessesSeeder extends Seeder
{
    public function run()
    {
        $this->command->info('Creating businesses...');

        $businesses = [
            // Neuquén businesses (IDs 1-5)
            ['id' => 1, 'name' => 'Hotel Neuquén Plaza', 'city_id' => 4634, 'state_id' => 20, 'alfa_module_id' => 5],
            ['id' => 2, 'name' => 'Restaurante Patagonia', 'city_id' => 4634, 'state_id' => 20, 'alfa_module_id' => 5],
            ['id' => 3, 'name' => 'Tours Neuquén Adventure', 'city_id' => 4634, 'state_id' => 20, 'alfa_module_id' => 5],
            ['id' => 4, 'name' => 'Hostería Neuquén', 'city_id' => 4634, 'state_id' => 20, 'alfa_module_id' => 5],
            ['id' => 5, 'name' => 'Rent a Car Neuquén', 'city_id' => 4634, 'state_id' => 20, 'alfa_module_id' => 5],

            // Bariloche businesses (IDs 6-10)
            ['id' => 6, 'name' => 'Hotel Llao Llao Bariloche', 'city_id' => 12451, 'state_id' => 22, 'alfa_module_id' => 5],
            ['id' => 7, 'name' => 'Chocolates Bariloche', 'city_id' => 12451, 'state_id' => 22, 'alfa_module_id' => 5],
            ['id' => 8, 'name' => 'Ski Rental Cerro Catedral', 'city_id' => 12451, 'state_id' => 22, 'alfa_module_id' => 5],
            ['id' => 9, 'name' => 'Patagonia Excursions', 'city_id' => 12451, 'state_id' => 22, 'alfa_module_id' => 5],
            ['id' => 10, 'name' => 'Mountain Gear Shop', 'city_id' => 12451, 'state_id' => 22, 'alfa_module_id' => 5],
        ];

        foreach ($businesses as $businessData) {
            $business = Business::create([
                'id' => $businessData['id'],
                'name' => $businessData['name'],
                'city_id' => $businessData['city_id'],
                'state_id' => $businessData['state_id'],
                'neighborhood_id' => null,
                'tax_number' => null,
                'logo_id' => null,
                'alfa_module_id' => $businessData['alfa_module_id'],
            ]);

            // Update the person with business_id (person IDs 11-20 for businesses)
            $personId = $businessData['id'] + 10;
            $person = Person::find($personId);
            $person->business_id = $business->id;
            $person->save();

            $this->command->info("   ✓ Created: {$businessData['name']} (ID: {$businessData['id']})");
        }

        $this->command->info("✅ Created 10 businesses total");
        $this->command->info('   - 5 businesses in Neuquén Capital (all Turismo)');
        $this->command->info('   - 5 businesses in San Carlos de Bariloche (all Turismo)');
    }
}
