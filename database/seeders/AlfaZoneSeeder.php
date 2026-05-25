<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\AlfaZone;
use App\Models\City;
use App\Models\Neighborhood;

class AlfaZoneSeeder extends Seeder
{
    public function run(): void
    {
        City::whereHas('neighborhoods')->each(function (City $city) {
            $zone = AlfaZone::firstOrCreate(
                ['city_id' => $city->id],
                ['name' => 'Zona ' . $city->name]
            );

            Neighborhood::where('city_id', $city->id)
                ->whereNull('alfa_zone_id')
                ->update(['alfa_zone_id' => $zone->id]);
        });
    }
}
