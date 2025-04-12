<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class CitySeeder extends Seeder {
    public function run(): void {
        $cities = [
            'BARILOCHE', 'VILLA LA ANGOSTURA', 'SAN MARTIN DE LOS ANDES', 'ESQUEL', 'CALAFATE',
            'TREVELIN', 'USHUAIA', 'CHALTEN', 'PUERTO MADRYN', 'JUJUY',
            'PUERTO IGUAZU', 'SALTA', 'PURMAMARCA', 'CAFAYATE', 'TUCUMAN',
            'MENDOZA', 'SAN JUAN', 'LA RIOJA', 'CABA', 'MAR DEL PLATA',
            'CÓRDOBA', 'VILLA GESELL', 'VILLA CARLOS PAZ', 'VILLA GENERAL BELGRANO',
            'MIRAMAR', 'SAN CLEMENTE DEL TUYU', 'MERLO', 'LAS GRUTAS', 'TANDIL'
        ];

        foreach ($cities as $city) {
            DB::table('cities')->insert(['name' => $city]);
        }
    }
}
