<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\Person;
use App\Models\User;
use Illuminate\Support\Facades\Hash;

class ClientsSeeder extends Seeder
{
    public function run()
    {
        $this->command->info('Creating client users...');

        $clients = [
            // Neuquén clients (IDs 21-30)
            ['id' => 21, 'first_name' => 'Lucas', 'last_name' => 'Acosta', 'city_id' => 4634, 'state_id' => 20, 'neighborhood_id' => null],
            ['id' => 22, 'first_name' => 'Camila', 'last_name' => 'Benítez', 'city_id' => 4634, 'state_id' => 20, 'neighborhood_id' => null],
            ['id' => 23, 'first_name' => 'Mateo', 'last_name' => 'Campos', 'city_id' => 4634, 'state_id' => 20, 'neighborhood_id' => null],
            ['id' => 24, 'first_name' => 'Lucía', 'last_name' => 'Domínguez', 'city_id' => 4634, 'state_id' => 20, 'neighborhood_id' => null],
            ['id' => 25, 'first_name' => 'Tomás', 'last_name' => 'Espinoza', 'city_id' => 4634, 'state_id' => 20, 'neighborhood_id' => null],
            ['id' => 26, 'first_name' => 'Florencia', 'last_name' => 'Flores', 'city_id' => 4634, 'state_id' => 20, 'neighborhood_id' => null],
            ['id' => 27, 'first_name' => 'Santiago', 'last_name' => 'Gutiérrez', 'city_id' => 4634, 'state_id' => 20, 'neighborhood_id' => null],
            ['id' => 28, 'first_name' => 'Martina', 'last_name' => 'Hernández', 'city_id' => 4634, 'state_id' => 20, 'neighborhood_id' => null],
            ['id' => 29, 'first_name' => 'Nicolás', 'last_name' => 'Iglesias', 'city_id' => 4634, 'state_id' => 20, 'neighborhood_id' => null],
            ['id' => 30, 'first_name' => 'Agustina', 'last_name' => 'Juárez', 'city_id' => 4634, 'state_id' => 20, 'neighborhood_id' => null],

            // Bariloche clients (IDs 31-40)
            ['id' => 31, 'first_name' => 'Joaquín', 'last_name' => 'Ríos', 'city_id' => 12451, 'state_id' => 22, 'neighborhood_id' => null],
            ['id' => 32, 'first_name' => 'Milagros', 'last_name' => 'Lagos', 'city_id' => 12451, 'state_id' => 22, 'neighborhood_id' => null],
            ['id' => 33, 'first_name' => 'Emiliano', 'last_name' => 'Molina', 'city_id' => 12451, 'state_id' => 22, 'neighborhood_id' => null],
            ['id' => 34, 'first_name' => 'Catalina', 'last_name' => 'Núñez', 'city_id' => 12451, 'state_id' => 22, 'neighborhood_id' => null],
            ['id' => 35, 'first_name' => 'Facundo', 'last_name' => 'Ochoa', 'city_id' => 12451, 'state_id' => 22, 'neighborhood_id' => null],
            ['id' => 36, 'first_name' => 'Valentina', 'last_name' => 'Paz', 'city_id' => 12451, 'state_id' => 22, 'neighborhood_id' => null],
            ['id' => 37, 'first_name' => 'Benjamín', 'last_name' => 'Quiroz', 'city_id' => 12451, 'state_id' => 22, 'neighborhood_id' => null],
            ['id' => 38, 'first_name' => 'Renata', 'last_name' => 'Rojas', 'city_id' => 12451, 'state_id' => 22, 'neighborhood_id' => null],
            ['id' => 39, 'first_name' => 'Thiago', 'last_name' => 'Sosa', 'city_id' => 12451, 'state_id' => 22, 'neighborhood_id' => null],
            ['id' => 40, 'first_name' => 'Lara', 'last_name' => 'Toro', 'city_id' => 12451, 'state_id' => 22, 'neighborhood_id' => null],

            // Rosario clients (IDs 41-50)
            ['id' => 41, 'first_name' => 'Ignacio', 'last_name' => 'Arias', 'city_id' => 16549, 'state_id' => 13, 'neighborhood_id' => null],
            ['id' => 42, 'first_name' => 'Jazmín', 'last_name' => 'Blanco', 'city_id' => 16549, 'state_id' => 13, 'neighborhood_id' => null],
            ['id' => 43, 'first_name' => 'Bautista', 'last_name' => 'Cruz', 'city_id' => 16549, 'state_id' => 13, 'neighborhood_id' => null],
            ['id' => 44, 'first_name' => 'Delfina', 'last_name' => 'Díaz', 'city_id' => 16549, 'state_id' => 13, 'neighborhood_id' => null],
            ['id' => 45, 'first_name' => 'Lorenzo', 'last_name' => 'Escobar', 'city_id' => 16549, 'state_id' => 13, 'neighborhood_id' => null],
            ['id' => 46, 'first_name' => 'Emma', 'last_name' => 'Franco', 'city_id' => 16549, 'state_id' => 13, 'neighborhood_id' => null],
            ['id' => 47, 'first_name' => 'Santino', 'last_name' => 'Gil', 'city_id' => 16549, 'state_id' => 13, 'neighborhood_id' => null],
            ['id' => 48, 'first_name' => 'Olivia', 'last_name' => 'Herrera', 'city_id' => 16549, 'state_id' => 13, 'neighborhood_id' => null],
            ['id' => 49, 'first_name' => 'Bruno', 'last_name' => 'Ibarra', 'city_id' => 16549, 'state_id' => 13, 'neighborhood_id' => null],
            ['id' => 50, 'first_name' => 'Mora', 'last_name' => 'Jiménez', 'city_id' => 16549, 'state_id' => 13, 'neighborhood_id' => null],

            // C.A.B.A general clients (IDs 51-60)
            ['id' => 51, 'first_name' => 'Gael', 'last_name' => 'Keller', 'city_id' => 2755, 'state_id' => 1, 'neighborhood_id' => null],
            ['id' => 52, 'first_name' => 'Isabella', 'last_name' => 'Luna', 'city_id' => 2755, 'state_id' => 1, 'neighborhood_id' => null],
            ['id' => 53, 'first_name' => 'Marcos', 'last_name' => 'Mora', 'city_id' => 2755, 'state_id' => 1, 'neighborhood_id' => null],
            ['id' => 54, 'first_name' => 'Nina', 'last_name' => 'Nieto', 'city_id' => 2755, 'state_id' => 1, 'neighborhood_id' => null],
            ['id' => 55, 'first_name' => 'Alejo', 'last_name' => 'Ortega', 'city_id' => 2755, 'state_id' => 1, 'neighborhood_id' => null],
            ['id' => 56, 'first_name' => 'Pilar', 'last_name' => 'Ponce', 'city_id' => 2755, 'state_id' => 1, 'neighborhood_id' => null],
            ['id' => 57, 'first_name' => 'Simón', 'last_name' => 'Quintana', 'city_id' => 2755, 'state_id' => 1, 'neighborhood_id' => null],
            ['id' => 58, 'first_name' => 'Victoria', 'last_name' => 'Ramos', 'city_id' => 2755, 'state_id' => 1, 'neighborhood_id' => null],
            ['id' => 59, 'first_name' => 'Lautaro', 'last_name' => 'Silva', 'city_id' => 2755, 'state_id' => 1, 'neighborhood_id' => null],
            ['id' => 60, 'first_name' => 'Mía', 'last_name' => 'Torres', 'city_id' => 2755, 'state_id' => 1, 'neighborhood_id' => null],

            // Caballito (CABA) clients (IDs 61-70)
            ['id' => 61, 'first_name' => 'Dante', 'last_name' => 'Uribe', 'city_id' => 2755, 'state_id' => 1, 'neighborhood_id' => 7],
            ['id' => 62, 'first_name' => 'Alma', 'last_name' => 'Vidal', 'city_id' => 2755, 'state_id' => 1, 'neighborhood_id' => 7],
            ['id' => 63, 'first_name' => 'Ian', 'last_name' => 'Wilkins', 'city_id' => 2755, 'state_id' => 1, 'neighborhood_id' => 7],
            ['id' => 64, 'first_name' => 'Luna', 'last_name' => 'Xavier', 'city_id' => 2755, 'state_id' => 1, 'neighborhood_id' => 7],
            ['id' => 65, 'first_name' => 'Felipe', 'last_name' => 'Yáñez', 'city_id' => 2755, 'state_id' => 1, 'neighborhood_id' => 7],
            ['id' => 66, 'first_name' => 'Zoe', 'last_name' => 'Zárate', 'city_id' => 2755, 'state_id' => 1, 'neighborhood_id' => 7],
            ['id' => 67, 'first_name' => 'Adrián', 'last_name' => 'Aguirre', 'city_id' => 2755, 'state_id' => 1, 'neighborhood_id' => 7],
            ['id' => 68, 'first_name' => 'Bianca', 'last_name' => 'Barrios', 'city_id' => 2755, 'state_id' => 1, 'neighborhood_id' => 7],
            ['id' => 69, 'first_name' => 'Cristian', 'last_name' => 'Carrizo', 'city_id' => 2755, 'state_id' => 1, 'neighborhood_id' => 7],
            ['id' => 70, 'first_name' => 'Diana', 'last_name' => 'Delgado', 'city_id' => 2755, 'state_id' => 1, 'neighborhood_id' => 7],

            // Belgrano (CABA) clients (IDs 71-80)
            ['id' => 71, 'first_name' => 'Eduardo', 'last_name' => 'Estrada', 'city_id' => 2755, 'state_id' => 1, 'neighborhood_id' => 5],
            ['id' => 72, 'first_name' => 'Fátima', 'last_name' => 'Figueroa', 'city_id' => 2755, 'state_id' => 1, 'neighborhood_id' => 5],
            ['id' => 73, 'first_name' => 'Gustavo', 'last_name' => 'Gómez', 'city_id' => 2755, 'state_id' => 1, 'neighborhood_id' => 5],
            ['id' => 74, 'first_name' => 'Helena', 'last_name' => 'Hidalgo', 'city_id' => 2755, 'state_id' => 1, 'neighborhood_id' => 5],
            ['id' => 75, 'first_name' => 'Iván', 'last_name' => 'Iturbe', 'city_id' => 2755, 'state_id' => 1, 'neighborhood_id' => 5],
            ['id' => 76, 'first_name' => 'Julia', 'last_name' => 'Jurado', 'city_id' => 2755, 'state_id' => 1, 'neighborhood_id' => 5],
            ['id' => 77, 'first_name' => 'Kevin', 'last_name' => 'Klein', 'city_id' => 2755, 'state_id' => 1, 'neighborhood_id' => 5],
            ['id' => 78, 'first_name' => 'Leticia', 'last_name' => 'Ledesma', 'city_id' => 2755, 'state_id' => 1, 'neighborhood_id' => 5],
            ['id' => 79, 'first_name' => 'Manuel', 'last_name' => 'Mendoza', 'city_id' => 2755, 'state_id' => 1, 'neighborhood_id' => 5],
            ['id' => 80, 'first_name' => 'Natalia', 'last_name' => 'Navarro', 'city_id' => 2755, 'state_id' => 1, 'neighborhood_id' => 5],
        ];

        foreach ($clients as $clientData) {
            // Create Person
            Person::create([
                'id' => $clientData['id'],
                'first_name' => $clientData['first_name'],
                'last_name' => $clientData['last_name'],
                'city_id' => $clientData['city_id'],
                'state_id' => $clientData['state_id'],
                'neighborhood_id' => $clientData['neighborhood_id'],
                'business_id' => null,
                'agency_id' => null,
            ]);

            // Create User
            $email = 'client_' . $clientData['id'] . '@alfas.com.ar';
            User::create([
                'id' => $clientData['id'],
                'person_id' => $clientData['id'],
                'username' => $email,
                'email' => $email,
                'password' => Hash::make('Luthiers1.*'),
                'role' => 'client',
                'alfa_module_id' => 5, // Default to tourism (Turismo)
                'email_verified_at' => now(),
            ]);

            $location = $clientData['neighborhood_id']
                ? ($clientData['neighborhood_id'] == 7 ? 'Caballito' : 'Belgrano')
                : ($clientData['city_id'] == 4634 ? 'Neuquén' :
                  ($clientData['city_id'] == 12451 ? 'Bariloche' :
                  ($clientData['city_id'] == 16549 ? 'Rosario' : 'CABA')));

            $this->command->info("   ✓ Created client: {$clientData['first_name']} {$clientData['last_name']} from {$location} (ID: {$clientData['id']})");
        }

        $this->command->info("✅ Created 60 client users total");
        $this->command->info('   - 10 from Neuquén');
        $this->command->info('   - 10 from Bariloche');
        $this->command->info('   - 10 from Rosario');
        $this->command->info('   - 10 from C.A.B.A (general)');
        $this->command->info('   - 10 from Caballito (CABA)');
        $this->command->info('   - 10 from Belgrano (CABA)');
        $this->command->info('   📧 All users can login with password: Luthiers1.*');
    }
}
