<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class CitySeeder extends Seeder {
    public function run(): void {
        $cities = [
            ['name' => 'BARILOCHE', 'state_id' => 5, 'postal_code' => 8400, 'alfa_zone' => 'A'],
            ['name' => 'VILLA LA ANGOSTURA', 'state_id' => 5, 'postal_code' => 8407, 'alfa_zone' => 'A'],
            ['name' => 'MENDOZA', 'state_id' => 3, 'postal_code' => 5500, 'alfa_zone' => 'B'],
            ['name' => 'CÓRDOBA', 'state_id' => 2, 'postal_code' => 5000, 'alfa_zone' => 'B'],
            ['name' => 'CABA', 'state_id' => 1, 'postal_code' => 1000, 'alfa_zone' => 'C'],
        ];

        foreach ($cities as $city) {
            DB::table('cities')->insert($city);
        }
    }
}
