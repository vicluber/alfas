<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\User;
use App\Models\Person;
use Illuminate\Support\Facades\Hash;

class UsersSeeder extends Seeder
{
    public function run()
    {
        $people = Person::all(); // Get seeded people

        $users = [
            ['username' => 'administrator', 'email' => 'admin@alfas.com', 'password' => Hash::make('adminpassword'), 'email_verified_at' => '2025-03-27 19:10:52', 'person_id' => $people[0]->id, 'role' => 'admin'],
            ['username' => 'asmith', 'email' => 'asmith@example.com', 'password' => Hash::make('password123'), 'email_verified_at' => '2025-03-27 19:10:52', 'person_id' => $people[1]->id, 'role' => 'tourist'],
            ['username' => 'bjohnson', 'email' => 'bjohnson@example.com', 'password' => Hash::make('password123'), 'email_verified_at' => '2025-03-27 19:10:52', 'person_id' => $people[2]->id, 'role' => 'agency_user'],
            ['username' => 'edavis', 'email' => 'edavis@example.com', 'password' => Hash::make('password123'), 'email_verified_at' => '2025-03-27 19:10:52', 'person_id' => $people[3]->id, 'role' => 'external_user'],
            ['username' => 'mbrown', 'email' => 'mbrown@example.com', 'password' => Hash::make('password123'), 'email_verified_at' => '2025-03-27 19:10:52', 'person_id' => $people[4]->id, 'role' => 'admin'],
            ['username' => 'swilson', 'email' => 'swilson@example.com', 'password' => Hash::make('password123'), 'email_verified_at' => '2025-03-27 19:10:52', 'person_id' => $people[5]->id, 'role' => 'business_owner'],
            ['username' => 'dmartinez', 'email' => 'dmartinez@example.com', 'password' => Hash::make('password123'), 'email_verified_at' => '2025-03-27 19:10:52', 'person_id' => $people[6]->id, 'role' => 'tourist'],
            ['username' => 'etaylor', 'email' => 'etaylor@example.com', 'password' => Hash::make('password123'), 'email_verified_at' => '2025-03-27 19:10:52', 'person_id' => $people[7]->id, 'role' => 'agency_user'],
            ['username' => 'danderson', 'email' => 'danderson@example.com', 'password' => Hash::make('password123'), 'email_verified_at' => '2025-03-27 19:10:52', 'person_id' => $people[8]->id, 'role' => 'external_user'],
            ['username' => 'othomas', 'email' => 'othomas@example.com', 'password' => Hash::make('password123'), 'email_verified_at' => '2025-03-27 19:10:52', 'person_id' => $people[9]->id, 'role' => 'admin'],
            ['username' => 'jlopez', 'email' => 'jlopez@example.com', 'password' => Hash::make('password123'), 'email_verified_at' => '2025-03-27 19:10:52', 'person_id' => $people[10]->id, 'role' => 'host_user'],
            ['username' => 'rlee', 'email' => 'rlee@example.com', 'password' => Hash::make('password123'), 'email_verified_at' => '2025-03-27 19:10:52', 'person_id' => $people[11]->id, 'role' => 'host_user'],
            ['username' => 'kwhite', 'email' => 'kwhite@example.com', 'password' => Hash::make('password123'), 'email_verified_at' => '2025-03-27 19:10:52', 'person_id' => $people[12]->id, 'role' => 'host_user'],
        ];

        foreach ($users as $user) {
            User::create($user);
        }
    }
}
