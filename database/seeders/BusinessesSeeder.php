<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\Business;

class BusinessesSeeder extends Seeder
{
    public function run()
    {
        $businesses = [
            ['name' => 'Roma Cafe', 'location' => 'Rome', 'city_id' => 1, 'logo_id' => null],
            ['name' => 'Pasta Paradise', 'location' => 'Milan', 'city_id' => 1, 'logo_id' => null],
            ['name' => 'Venice Boutique', 'location' => 'Venice', 'city_id' => 1, 'logo_id' => null],
            ['name' => 'Napoli Pizza', 'location' => 'Naples', 'city_id' => 1, 'logo_id' => null],
            ['name' => 'Turin Tech', 'location' => 'Turin', 'city_id' => 1, 'logo_id' => null],
            ['name' => 'Florence Art', 'location' => 'Florence', 'city_id' => 1, 'logo_id' => null],
            ['name' => 'Verona Wine', 'location' => 'Verona', 'city_id' => 1, 'logo_id' => null],
            ['name' => 'Sicily Market', 'location' => 'Sicily', 'city_id' => 1, 'logo_id' => null],
            ['name' => 'Genoa Books', 'location' => 'Genoa', 'city_id' => 1, 'logo_id' => null],
            ['name' => 'Bologna Music', 'location' => 'Bologna', 'city_id' => 1, 'logo_id' => null],
            ['name' => 'Amalfi Souvenirs', 'location' => 'Amalfi', 'city_id' => 1, 'logo_id' => null],
            ['name' => 'Sorrento Fashion', 'location' => 'Sorrento', 'city_id' => 1, 'logo_id' => null],
            ['name' => 'Catania Ice Cream', 'location' => 'Catania', 'city_id' => 1, 'logo_id' => null],
            ['name' => 'Perugia Chocolate', 'location' => 'Perugia', 'city_id' => 1, 'logo_id' => null],
            ['name' => 'Bari Seafood', 'location' => 'Bari', 'city_id' => 1, 'logo_id' => null],
            ['name' => 'Trento Wines', 'location' => 'Trento', 'city_id' => 1, 'logo_id' => null],
            ['name' => 'Palermo Handmade', 'location' => 'Palermo', 'city_id' => 1, 'logo_id' => null],
            ['name' => 'Livorno Antiques', 'location' => 'Livorno', 'city_id' => 1, 'logo_id' => null],
            ['name' => 'Rimini Jewelry', 'location' => 'Rimini', 'city_id' => 1, 'logo_id' => null],
            ['name' => 'Cagliari Art', 'location' => 'Cagliari', 'city_id' => 1, 'logo_id' => null],
            ['name' => 'Trieste Watches', 'location' => 'Trieste', 'city_id' => 1, 'logo_id' => null],
            ['name' => 'Bolzano Leather', 'location' => 'Bolzano', 'city_id' => 1, 'logo_id' => null],
            ['name' => 'Messina Bikes', 'location' => 'Messina', 'city_id' => 1, 'logo_id' => null],
            ['name' => 'Reggio Wines', 'location' => 'Reggio Calabria', 'city_id' => 1, 'logo_id' => null],
            ['name' => 'Modena Cars', 'location' => 'Modena', 'city_id' => 1, 'logo_id' => null],
            ['name' => 'Ancona Spices', 'location' => 'Ancona', 'city_id' => 1, 'logo_id' => null],
            ['name' => 'Vicenza Optics', 'location' => 'Vicenza', 'city_id' => 1, 'logo_id' => null],
            ['name' => 'Arezzo Pottery', 'location' => 'Arezzo', 'city_id' => 1, 'logo_id' => null],
            ['name' => 'Foggia Farming', 'location' => 'Foggia', 'city_id' => 1, 'logo_id' => null],
            ['name' => 'Pescara Fishing', 'location' => 'Pescara', 'city_id' => 1, 'logo_id' => null],
        ];

        foreach ($businesses as $business) {
            Business::create($business);
        }
    }
}
