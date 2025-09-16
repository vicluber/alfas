<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\Agency;
use App\Models\City;

class AgenciesSeeder extends Seeder
{
    public function run()
    {
        $agencies = [
            ['name' => 'Global Travel Experts'],
            ['name' => 'Euro Tour Planners'],
            ['name' => 'Adventure Seekers'],
            ['name' => 'Holiday Makers'],
            ['name' => 'Elite Tours'],
            ['name' => 'Explore Italy'],
            ['name' => 'Bella Italia Tours'],
            ['name' => 'Sunshine Getaways'],
            ['name' => 'Roman Holiday Co.'],
            ['name' => 'Touritaly Group'],
            ['name' => 'Victoria Travel'],
            ['name' => 'Italian Escapades'],
            ['name' => 'Italy Travel Co.'],
            ['name' => 'Italian Odyssey'],
            ['name' => 'Italy Dream Tours'],
            ['name' => 'Italian Heritage Tours'],
            ['name' => 'Italy Travel Experts'],
            ['name' => 'Italy Travel Agency'],
            ['name' => 'Italy Travel Services'],
            ['name' => 'Italy Travel Solutions'],
            ['name' => 'Italy Travel Group'],
        ];

        $cityIds = range(5, 15);

        foreach ($agencies as $index => $agency) {
            $cityId = $cityIds[$index % count($cityIds)];
            $city = City::find($cityId);

            Agency::create([
                'name' => $agency['name'],
                'address' => 'Main St ' . ($index + 1),
                'postal_code' => $city->postal_code,
                'city_id' => $cityId,
                'state_id' => $city->state_id,
                'company_email' => 'agency' . ($index + 1) . '@example.com',
                'owner_id' => null,
                'alfa_module_id' => 1, // Tourism module
            ]);
        }
    }
}
