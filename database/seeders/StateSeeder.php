<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class StateSeeder extends Seeder {
    public function run(): void {
        $states = [
            ['name' => 'CIUDAD AUTÓNOMA DE BUENOS AIRES (CABA)', 'iso31662_code' => 'AR-C'],
            ['name' => 'BUENOS AIRES', 'iso31662_code' => 'AR-B'],
            ['name' => 'CATAMARCA', 'iso31662_code' => 'AR-K'],
            ['name' => 'CÓRDOBA', 'iso31662_code' => 'AR-X'],
            ['name' => 'CORRIENTES', 'iso31662_code' => 'AR-W'],
            ['name' => 'ENTRE RÍOS', 'iso31662_code' => 'AR-E'],
            ['name' => 'JUJUY', 'iso31662_code' => 'AR-Y'],
            ['name' => 'MENDOZA', 'iso31662_code' => 'AR-M'],
            ['name' => 'LA RIOJA', 'iso31662_code' => 'AR-F'],
            ['name' => 'SALTA', 'iso31662_code' => 'AR-A'],
            ['name' => 'SAN JUAN', 'iso31662_code' => 'AR-J'],
            ['name' => 'SAN LUIS', 'iso31662_code' => 'AR-D'],
            ['name' => 'SANTA FE', 'iso31662_code' => 'AR-S'],
            ['name' => 'SANTIAGO DEL ESTERO', 'iso31662_code' => 'AR-G'],
            ['name' => 'TUCUMÁN', 'iso31662_code' => 'AR-T'],
            ['name' => 'CHACO', 'iso31662_code' => 'AR-H'],
            ['name' => 'CHUBUT', 'iso31662_code' => 'AR-U'],
            ['name' => 'FORMOSA', 'iso31662_code' => 'AR-P'],
            ['name' => 'MISIONES', 'iso31662_code' => 'AR-N'],
            ['name' => 'NEUQUÉN', 'iso31662_code' => 'AR-Q'],
            ['name' => 'LA PAMPA', 'iso31662_code' => 'AR-L'],
            ['name' => 'RÍO NEGRO', 'iso31662_code' => 'AR-R'],
            ['name' => 'SANTA CRUZ', 'iso31662_code' => 'AR-Z'],
            ['name' => 'TIERRA DEL FUEGO', 'iso31662_code' => 'AR-V'],
        ];

        foreach ($states as $state) {
            DB::table('states')->insert($state);
        }
    }
}
