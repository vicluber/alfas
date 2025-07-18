<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\Business;

class BusinessesSeeder extends Seeder
{
    public function run()
    {
        $names = [
            ['Roma Cafe', 'Rome'],
            ['Pasta Paradise', 'Milan'],
            ['Venice Boutique', 'Venice'],
            ['Napoli Pizza', 'Naples'],
            ['Turin Tech', 'Turin'],
            ['Florence Art', 'Florence'],
            ['Verona Wine', 'Verona'],
            ['Sicily Market', 'Sicily'],
            ['Genoa Books', 'Genoa'],
            ['Bologna Music', 'Bologna'],
            ['Amalfi Souvenirs', 'Amalfi'],
            ['Sorrento Fashion', 'Sorrento'],
            ['Catania Ice Cream', 'Catania'],
            ['Perugia Chocolate', 'Perugia'],
            ['Bari Seafood', 'Bari'],
            ['Trento Wines', 'Trento'],
            ['Palermo Handmade', 'Palermo'],
            ['Livorno Antiques', 'Livorno'],
            ['Rimini Jewelry', 'Rimini'],
            ['Cagliari Art', 'Cagliari'],
            ['Trieste Watches', 'Trieste'],
            ['Bolzano Leather', 'Bolzano'],
            ['Messina Bikes', 'Messina'],
            ['Reggio Wines', 'Reggio Calabria'],
            ['Modena Cars', 'Modena'],
            ['Ancona Spices', 'Ancona'],
            ['Vicenza Optics', 'Vicenza'],
            ['Arezzo Pottery', 'Arezzo'],
            ['Foggia Farming', 'Foggia'],
            ['Pescara Fishing', 'Pescara'],
        ];

        $cityIds = range(1, 10);
        $roles = ['restaurant', 'retail', 'service', 'host'];

        foreach ($names as $index => $info) {
            Business::create([
                'name' => $info[0],
                'location' => $info[1],
                'city_id' => $cityIds[$index % count($cityIds)],
                'role' => $roles[$index % count($roles)],
                'logo_id' => null,
            ]);
        }
    }
}
