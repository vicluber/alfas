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
            'first_name' => 'Admin',
            'last_name' => 'User',
            'address' => 'Headquarters',
            'tax_number' => 'ADMIN-001'
        ]);

        // Step 2: Create the Admin User linked to the Admin Person
        User::create([
            'person_id' => $adminPerson->id,
            'username' => 'administrator',
            'email' => 'admin@alphas.com',
            'password' => Hash::make('adminpassword'),
            'role' => 'admin'
        ]);
    }
}
