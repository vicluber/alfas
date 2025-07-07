<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\Business;

class BusinessesSeeder extends Seeder
{
    public function run()
    {
        $businesses = [
            ['name' => 'Roma Cafe', 'location' => 'Rome', 'city_id' => 1],
            ['name' => 'Pasta Paradise', 'location' => 'Milan', 'city_id' => 1],
            ['name' => 'Venice Boutique', 'location' => 'Venice', 'city_id' => 1],
            ['name' => 'Napoli Pizza', 'location' => 'Naples', 'city_id' => 1],
            ['name' => 'Turin Tech', 'location' => 'Turin', 'city_id' => 1],
            ['name' => 'Florence Art', 'location' => 'Florence', 'city_id' => 1],
            ['name' => 'Verona Wine', 'location' => 'Verona', 'city_id' => 1],
            ['name' => 'Sicily Market', 'location' => 'Sicily', 'city_id' => 1],
            ['name' => 'Genoa Books', 'location' => 'Genoa', 'city_id' => 1],
            ['name' => 'Bologna Music', 'location' => 'Bologna', 'city_id' => 1],
            ['name' => 'Amalfi Souvenirs', 'location' => 'Amalfi', 'city_id' => 1],
            ['name' => 'Sorrento Fashion', 'location' => 'Sorrento', 'city_id' => 1],
            ['name' => 'Catania Ice Cream', 'location' => 'Catania', 'city_id' => 1],
            ['name' => 'Perugia Chocolate', 'location' => 'Perugia', 'city_id' => 1],
            ['name' => 'Bari Seafood', 'location' => 'Bari', 'city_id' => 1],
            ['name' => 'Trento Wines', 'location' => 'Trento', 'city_id' => 1],
            ['name' => 'Palermo Handmade', 'location' => 'Palermo', 'city_id' => 1],
            ['name' => 'Livorno Antiques', 'location' => 'Livorno', 'city_id' => 1],
            ['name' => 'Rimini Jewelry', 'location' => 'Rimini', 'city_id' => 1],
            ['name' => 'Cagliari Art', 'location' => 'Cagliari', 'city_id' => 1],
            ['name' => 'Trieste Watches', 'location' => 'Trieste', 'city_id' => 1],
            ['name' => 'Bolzano Leather', 'location' => 'Bolzano', 'city_id' => 1],
            ['name' => 'Messina Bikes', 'location' => 'Messina', 'city_id' => 1],
            ['name' => 'Reggio Wines', 'location' => 'Reggio Calabria', 'city_id' => 1],
            ['name' => 'Modena Cars', 'location' => 'Modena', 'city_id' => 1],
            ['name' => 'Ancona Spices', 'location' => 'Ancona', 'city_id' => 1],
            ['name' => 'Vicenza Optics', 'location' => 'Vicenza', 'city_id' => 1],
            ['name' => 'Arezzo Pottery', 'location' => 'Arezzo', 'city_id' => 1],
            ['name' => 'Foggia Farming', 'location' => 'Foggia', 'city_id' => 1],
            ['name' => 'Pescara Fishing', 'location' => 'Pescara', 'city_id' => 1],
        ];

        foreach ($businesses as $business) {
            Business::create($business);
        }
    }
}
