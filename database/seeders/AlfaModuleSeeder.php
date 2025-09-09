<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class AlfaModuleSeeder extends Seeder
{
    public function run(): void
    {
        $modules = [
            ['name' => 'tourism'],
            ['name' => 'cosmetics'],
        ];

        foreach ($modules as $module) {
            DB::table('alfa_modules')->insert($module);
        }
    }
}
