<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\Person;

class PeopleSeeder extends Seeder
{
    public function run()
    {
        $this->command->info('Creating persons...');

        $people = [
            // Agency persons (IDs 1-10)
            ['id' => 1, 'first_name' => 'Juan', 'last_name' => 'Pérez', 'city_id' => 4634, 'state_id' => 20, 'type' => 'agency'],
            ['id' => 2, 'first_name' => 'María', 'last_name' => 'González', 'city_id' => 4634, 'state_id' => 20, 'type' => 'agency'],
            ['id' => 3, 'first_name' => 'Carlos', 'last_name' => 'Rodríguez', 'city_id' => 4634, 'state_id' => 20, 'type' => 'agency'],
            ['id' => 4, 'first_name' => 'Ana', 'last_name' => 'Martínez', 'city_id' => 4634, 'state_id' => 20, 'type' => 'agency'],
            ['id' => 5, 'first_name' => 'Laura', 'last_name' => 'López', 'city_id' => 4634, 'state_id' => 20, 'type' => 'agency'],
            ['id' => 6, 'first_name' => 'Diego', 'last_name' => 'Fernández', 'city_id' => 12451, 'state_id' => 22, 'type' => 'agency'],
            ['id' => 7, 'first_name' => 'Sofía', 'last_name' => 'García', 'city_id' => 12451, 'state_id' => 22, 'type' => 'agency'],
            ['id' => 8, 'first_name' => 'Pablo', 'last_name' => 'Sánchez', 'city_id' => 12451, 'state_id' => 22, 'type' => 'agency'],
            ['id' => 9, 'first_name' => 'Valentina', 'last_name' => 'Romero', 'city_id' => 12451, 'state_id' => 22, 'type' => 'agency'],
            ['id' => 10, 'first_name' => 'Martín', 'last_name' => 'Torres', 'city_id' => 12451, 'state_id' => 22, 'type' => 'agency'],

            // Business persons (IDs 11-20)
            ['id' => 11, 'first_name' => 'Roberto', 'last_name' => 'Silva', 'city_id' => 4634, 'state_id' => 20, 'type' => 'business'],
            ['id' => 12, 'first_name' => 'Patricia', 'last_name' => 'Morales', 'city_id' => 4634, 'state_id' => 20, 'type' => 'business'],
            ['id' => 13, 'first_name' => 'Fernando', 'last_name' => 'Castro', 'city_id' => 4634, 'state_id' => 20, 'type' => 'business'],
            ['id' => 14, 'first_name' => 'Gabriela', 'last_name' => 'Ramos', 'city_id' => 4634, 'state_id' => 20, 'type' => 'business'],
            ['id' => 15, 'first_name' => 'Miguel', 'last_name' => 'Herrera', 'city_id' => 4634, 'state_id' => 20, 'type' => 'business'],
            ['id' => 16, 'first_name' => 'Andrea', 'last_name' => 'Medina', 'city_id' => 12451, 'state_id' => 22, 'type' => 'business'],
            ['id' => 17, 'first_name' => 'Jorge', 'last_name' => 'Navarro', 'city_id' => 12451, 'state_id' => 22, 'type' => 'business'],
            ['id' => 18, 'first_name' => 'Carolina', 'last_name' => 'Vega', 'city_id' => 12451, 'state_id' => 22, 'type' => 'business'],
            ['id' => 19, 'first_name' => 'Alejandro', 'last_name' => 'Ortiz', 'city_id' => 12451, 'state_id' => 22, 'type' => 'business'],
            ['id' => 20, 'first_name' => 'Cecilia', 'last_name' => 'Vargas', 'city_id' => 12451, 'state_id' => 22, 'type' => 'business'],
        ];

        foreach ($people as $personData) {
            Person::create([
                'id' => $personData['id'],
                'first_name' => $personData['first_name'],
                'last_name' => $personData['last_name'],
                'city_id' => $personData['city_id'],
                'state_id' => $personData['state_id'],
                'neighborhood_id' => null,
                'business_id' => null, // Will be set by BusinessesSeeder
                'agency_id' => null, // Will be set by AgenciesSeeder
            ]);

            $type = $personData['type'] === 'agency' ? 'agency' : 'business';
            $this->command->info("   ✓ Created {$type} person: {$personData['first_name']} {$personData['last_name']} (ID: {$personData['id']})");
        }

        $this->command->info("✅ Created 20 persons total (10 for agencies, 10 for businesses)");
    }
}
