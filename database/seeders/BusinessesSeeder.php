<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\Business;

class BusinessesSeeder extends Seeder
{
    public function run()
    {
        $this->command->info('Creating strategic business distribution for revenue testing...');
        
        // STRATEGIC BUSINESS PLACEMENT for Revenue Distribution Testing
        // Place businesses in popular DESTINATION cities where plans are typically offered
        
        $destinationCities = [
            // Major tourism destinations
            12451 => 'SAN CARLOS DE BARILOCHE', // Popular ski/tourism destination
            896 => 'JUAN VELA', // Secondary tourism destination  
            1 => 'CABEZA DE CHANCHO', // Local destination
            2 => 'CAMPO GARAY', // Local destination
            3 => 'CAMPO SAN JOSE', // Local destination
        ];

        $tourismBusinesses = [
            'Adventure Tours', 'Mountain Lodge', 'Ski Equipment Rental', 'Local Restaurant',
            'Souvenir Shop', 'Hotel Boutique', 'Tourism Guide Service', 'Outdoor Gear',
            'Wine Tasting', 'Photography Studio', 'Bike Rental', 'Hiking Gear'
        ];

        $cosmeticsBusinesses = [
            'Beauty Salon', 'Spa Wellness', 'Cosmetics Store', 'Hair Studio',
            'Nail Art', 'Aesthetic Center', 'Perfume Shop', 'Makeup Studio'
        ];

        // Create businesses in each destination city
        foreach ($destinationCities as $cityId => $cityName) {
            $this->command->info("Creating businesses in {$cityName} (ID: {$cityId})");
            
            // 3-4 Tourism businesses per city
            for ($i = 0; $i < 4; $i++) {
                Business::create([
                    'name' => $tourismBusinesses[$i % count($tourismBusinesses)] . " - {$cityName}",
                    'city_id' => $cityId,
                    'logo_id' => null,
                    'alfa_module_id' => 1, // Tourism
                ]);
            }
            
            // 2 Cosmetics businesses per city
            for ($i = 0; $i < 2; $i++) {
                Business::create([
                    'name' => $cosmeticsBusinesses[$i % count($cosmeticsBusinesses)] . " - {$cityName}",
                    'city_id' => $cityId,
                    'logo_id' => null,
                    'alfa_module_id' => 2, // Cosmetics
                ]);
            }
        }

        // Add some businesses in other cities for variety
        $otherCities = [4, 5, 6, 7, 8, 9, 10];
        foreach ($otherCities as $cityId) {
            // 1-2 businesses per smaller city
            for ($i = 0; $i < 2; $i++) {
                Business::create([
                    'name' => ($i % 2 == 0 ? $tourismBusinesses[$i] : $cosmeticsBusinesses[$i]) . " - City {$cityId}",
                    'city_id' => $cityId,
                    'logo_id' => null,
                    'alfa_module_id' => ($i % 2 == 0) ? 1 : 2,
                ]);
            }
        }

        $totalBusinesses = Business::count();
        $this->command->info("✅ Created {$totalBusinesses} businesses strategically placed in destination cities");
        $this->command->info('   - 4 tourism + 2 cosmetics businesses in each major destination');
        $this->command->info('   - Revenue distribution will work for plans to: Bariloche, Juan Vela, and local cities');
    }
}
