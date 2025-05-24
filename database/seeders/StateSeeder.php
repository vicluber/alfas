<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class StateSeeder extends Seeder {
    public function run(): void {
        $states = [
            ['name' => 'BUENOS AIRES', 'iso31662_code' => 'AR-B'],
            ['name' => 'CÓRDOBA', 'iso31662_code' => 'AR-X'],
            ['name' => 'MENDOZA', 'iso31662_code' => 'AR-M'],
            ['name' => 'SANTA FE', 'iso31662_code' => 'AR-S'],
            ['name' => 'NEUQUÉN', 'iso31662_code' => 'AR-Q'],
        ];

        foreach ($states as $state) {
            DB::table('states')->insert($state);
        }
    }
}
