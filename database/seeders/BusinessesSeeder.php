<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\Business;

class BusinessesSeeder extends Seeder
{
    public function run()
    {
        $names = [
            ['Roma Cafe', 'Rome', 1], // Tourism
            ['Pasta Paradise', 'Milan', 1], // Tourism
            ['Venice Boutique', 'Venice', 1], // Tourism
            ['Napoli Pizza', 'Naples', 1], // Tourism
            ['Turin Tech', 'Turin', 1], // Tourism
            ['Florence Art', 'Florence', 1], // Tourism
            ['Verona Wine', 'Verona', 1], // Tourism
            ['Sicily Market', 'Sicily', 1], // Tourism
            ['Genoa Books', 'Genoa', 1], // Tourism
            ['Bologna Music', 'Bologna', 1], // Tourism
            ['Amalfi Souvenirs', 'Amalfi', 1], // Tourism
            ['Sorrento Fashion', 'Sorrento', 2], // Cosmetics
            ['Catania Ice Cream', 'Catania', 1], // Tourism
            ['Perugia Chocolate', 'Perugia', 1], // Tourism
            ['Bari Seafood', 'Bari', 1], // Tourism
            ['Trento Wines', 'Trento', 1], // Tourism
            ['Palermo Handmade', 'Palermo', 2], // Cosmetics
            ['Livorno Antiques', 'Livorno', 1], // Tourism
            ['Rimini Jewelry', 'Rimini', 2], // Cosmetics
            ['Cagliari Art', 'Cagliari', 1], // Tourism
            ['Trieste Watches', 'Trieste', 1], // Tourism
            ['Bolzano Leather', 'Bolzano', 2], // Cosmetics
            ['Messina Bikes', 'Messina', 1], // Tourism
            ['Reggio Wines', 'Reggio Calabria', 1], // Tourism
            ['Modena Cars', 'Modena', 1], // Tourism
            ['Ancona Spices', 'Ancona', 1], // Tourism
            ['Vicenza Optics', 'Vicenza', 2], // Cosmetics
            ['Arezzo Pottery', 'Arezzo', 1], // Tourism
            ['Foggia Farming', 'Foggia', 1], // Tourism
            ['Pescara Fishing', 'Pescara', 1], // Tourism
        ];

        $cityIds = range(1, 10);

        foreach ($names as $index => $info) {
            Business::create([
                'name' => $info[0],
                'address' => $info[1],
                'city_id' => $cityIds[$index % count($cityIds)],
                'logo_id' => null,
                'alfa_module_id' => $info[2],
            ]);
        }

        $activePlanCities = [2, 3, 9, 10, 11, 12, 13];

        foreach ($activePlanCities as $cityId) {
            $existing = Business::where('city_id', $cityId)->count();
            for ($i = $existing + 1; $i <= 7; $i++) {
                Business::create([
                    'name' => "City {$cityId} Business {$i}",
                    'address' => "City {$cityId}",
                    'city_id' => $cityId,
                    'logo_id' => null,
                    'alfa_module_id' => ($i % 4 == 0) ? 2 : 1, // 25% cosmetics, 75% tourism
                ]);
            }
        }
    }
}
