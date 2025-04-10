<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\Business;

class BusinessesSeeder extends Seeder
{
    public function run()
    {
        $businesses = [
            ['name' => 'Roma Cafe', 'location' => 'Rome'],
            ['name' => 'Pasta Paradise', 'location' => 'Milan'],
            ['name' => 'Venice Boutique', 'location' => 'Venice'],
            ['name' => 'Napoli Pizza', 'location' => 'Naples'],
            ['name' => 'Turin Tech', 'location' => 'Turin'],
            ['name' => 'Florence Art', 'location' => 'Florence'],
            ['name' => 'Verona Wine', 'location' => 'Verona'],
            ['name' => 'Sicily Market', 'location' => 'Sicily'],
            ['name' => 'Genoa Books', 'location' => 'Genoa'],
            ['name' => 'Bologna Music', 'location' => 'Bologna'],
            ['name' => 'Amalfi Souvenirs', 'location' => 'Amalfi'],
            ['name' => 'Sorrento Fashion', 'location' => 'Sorrento'],
            ['name' => 'Catania Ice Cream', 'location' => 'Catania'],
            ['name' => 'Perugia Chocolate', 'location' => 'Perugia'],
            ['name' => 'Bari Seafood', 'location' => 'Bari'],
            ['name' => 'Trento Wines', 'location' => 'Trento'],
            ['name' => 'Palermo Handmade', 'location' => 'Palermo'],
            ['name' => 'Livorno Antiques', 'location' => 'Livorno'],
            ['name' => 'Rimini Jewelry', 'location' => 'Rimini'],
            ['name' => 'Cagliari Art', 'location' => 'Cagliari'],
            ['name' => 'Trieste Watches', 'location' => 'Trieste'],
            ['name' => 'Bolzano Leather', 'location' => 'Bolzano'],
            ['name' => 'Messina Bikes', 'location' => 'Messina'],
            ['name' => 'Reggio Wines', 'location' => 'Reggio Calabria'],
            ['name' => 'Modena Cars', 'location' => 'Modena'],
            ['name' => 'Ancona Spices', 'location' => 'Ancona'],
            ['name' => 'Vicenza Optics', 'location' => 'Vicenza'],
            ['name' => 'Arezzo Pottery', 'location' => 'Arezzo'],
            ['name' => 'Foggia Farming', 'location' => 'Foggia'],
            ['name' => 'Pescara Fishing', 'location' => 'Pescara'],
        ];

        foreach ($businesses as $business) {
            Business::create($business);
        }
    }
}
