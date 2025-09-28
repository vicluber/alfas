<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\Agency;
use App\Models\City;

class AgenciesSeeder extends Seeder
{
    public function run()
    {
        $this->command->info('Creating strategic agency distribution for revenue testing...');
        
        // STRATEGIC AGENCY PLACEMENT for Revenue Distribution Testing
        // Place agencies in major CLIENT cities where people live and buy plans
        
        $clientCities = [
            // Major client cities (where people live and buy plans)
            4634 => 'NEUQUEN', // Major city - many clients here
            896 => 'JUAN VELA', // Medium city - some clients
            4 => 'COLONIA INDEPENDENCIA', // Local city with clients
            5 => 'COLONIA MONTEFIORE', // Local city with clients  
            6 => 'EL AMARGO', // Local city with clients
            7 => 'EL MARIANO', // Local city with clients
            8 => 'EL NOCHERO', // Local city with clients
            9 => 'ESTANCIA LA CIGUE', // Local city with clients
            10 => 'ESTEBAN RAMS', // Local city with clients
        ];

        $tourismAgencies = [
            'Global Travel Experts', 'Adventure Seekers', 'Elite Tours', 'Explore Travel',
            'Travel Masters', 'Journey Planners', 'Vacation Specialists', 'Tour Guides Pro',
            'Holiday Experts', 'Travel Solutions', 'Dream Destinations', 'Travel Advisors'
        ];

        $cosmeticsAgencies = [
            'Beauty Consultants', 'Wellness Experts', 'Style Advisors', 'Beauty Solutions',
            'Cosmetics Specialists', 'Beauty Partners', 'Aesthetic Consultants', 'Beauty Network'
        ];

        // Create agencies in each client city
        foreach ($clientCities as $cityId => $cityName) {
            $city = City::find($cityId);
            $this->command->info("Creating agencies in {$cityName} (ID: {$cityId})");
            
            // Neuquen (major client city) gets more agencies
            $agencyCount = ($cityId == 4634) ? 6 : 3;
            
            for ($i = 0; $i < $agencyCount; $i++) {
                // Mix of tourism and cosmetics agencies
                $isTourism = ($i % 3 != 0); // 2/3 tourism, 1/3 cosmetics
                $agencyNames = $isTourism ? $tourismAgencies : $cosmeticsAgencies;
                $alfaModule = $isTourism ? 1 : 2;
                
                Agency::create([
                    'name' => $agencyNames[$i % count($agencyNames)] . " - {$cityName}",
                    'city_id' => $cityId,
                    'state_id' => $city->state_id,
                    'company_email' => 'agency_' . $cityId . '_' . ($i + 1) . '@example.com',
                    'owner_id' => null,
                    'alfa_module_id' => $alfaModule,
                ]);
            }
        }

        // Add a few agencies in some destination cities too (they can serve both roles)
        $dualRoleCities = [12451, 1, 2]; // Bariloche and some local cities
        foreach ($dualRoleCities as $cityId) {
            $city = City::find($cityId);
            $cityName = $city->name;
            
            for ($i = 0; $i < 2; $i++) {
                Agency::create([
                    'name' => $tourismAgencies[$i + 3] . " - {$cityName}",
                    'city_id' => $cityId,
                    'state_id' => $city->state_id,
                    'company_email' => 'agency_dest_' . $cityId . '_' . ($i + 1) . '@example.com',
                    'owner_id' => null,
                    'alfa_module_id' => 1, // Tourism
                ]);
            }
        }

        $totalAgencies = Agency::count();
        $this->command->info("✅ Created {$totalAgencies} agencies strategically placed in client cities");
        $this->command->info('   - 6 agencies in Neuquen (major client city)');
        $this->command->info('   - 3 agencies in each local client city');
        $this->command->info('   - 2/3 tourism agencies, 1/3 cosmetics agencies');
        $this->command->info('   - Revenue distribution will work for clients from: Neuquen, Juan Vela, and all local cities');
    }
}
