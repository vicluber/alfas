<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\Agency;

class AgenciesSeeder extends Seeder
{
    public function run()
    {
        $agencies = [
            ['name' => 'Global Travel Experts'],
            ['name' => 'Euro Tour Planners'],
            ['name' => 'Adventure Seekers'],
            ['name' => 'Holiday Makers'],
            ['name' => 'Elite Tours'],
            ['name' => 'Explore Italy'],
            ['name' => 'Bella Italia Tours'],
            ['name' => 'Sunshine Getaways'],
            ['name' => 'Roman Holiday Co.'],
            ['name' => 'Touritaly Group'],
        ];

        foreach ($agencies as $agency) {
            Agency::create($agency);
        }
    }
}
