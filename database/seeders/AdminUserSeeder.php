<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\Person;
use App\Models\User;
use Illuminate\Support\Facades\Hash;

class AdminUserSeeder extends Seeder
{
    public function run()
    {
        // Step 1: Create the Admin Person
        $adminPerson = Person::create([
            'first_name' => 'Macho',
            'last_name' => 'Alfa',
            'address' => 'Headquarters',
            'postal_code' => '1000'
        ]);

        // Step 2: Create the Admin User linked to the Admin Person
        User::create([
            'person_id' => $adminPerson->id,
            'username' => 'admin@alfas.com.ar',
            'email' => 'admin@alfas.com.ar',
            'password' => Hash::make('c9XfeWal4W47"SHo%UU3ir%D$'),
            'email_verified_at' => '2025-03-27 19:10:52',
            'person_id' => 1,
            'role' => 'admin'
        ]);
    }
}
