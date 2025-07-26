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
            ['email' => 'hostuser@alfas.com', 'password' => Hash::make('password123'), 'email_verified_at' => null, 'person_id' => $people[1]->id, 'role' => 'host_user'],
            ['email' => 'bjohnson@example.com', 'password' => Hash::make('password123'), 'email_verified_at' => '2025-03-27 19:10:52', 'person_id' => $people[2]->id, 'role' => 'agency_user'],
            ['email' => 'edavis@example.com', 'password' => Hash::make('password123'), 'email_verified_at' => '2025-03-27 19:10:52', 'person_id' => $people[3]->id, 'role' => 'external_user'],
            ['email' => 'mbrown@example.com', 'password' => Hash::make('password123'), 'email_verified_at' => '2025-03-27 19:10:52', 'person_id' => $people[4]->id, 'role' => 'admin'],
            ['email' => 'business@alfas.com', 'password' => Hash::make('password123'), 'email_verified_at' => null, 'person_id' => $people[5]->id, 'role' => 'business_user'],
            ['email' => 'dmartinez@example.com', 'password' => Hash::make('password123'), 'email_verified_at' => '2025-03-27 19:10:52', 'person_id' => $people[6]->id, 'role' => 'tourist'],
            ['email' => 'etaylor@example.com', 'password' => Hash::make('password123'), 'email_verified_at' => '2025-03-27 19:10:52', 'person_id' => $people[7]->id, 'role' => 'agency_user'],
            ['email' => 'danderson@example.com', 'password' => Hash::make('password123'), 'email_verified_at' => '2025-03-27 19:10:52', 'person_id' => $people[8]->id, 'role' => 'external_user'],
            ['email' => 'othomas@example.com', 'password' => Hash::make('password123'), 'email_verified_at' => '2025-03-27 19:10:52', 'person_id' => $people[9]->id, 'role' => 'admin'],
            ['email' => 'jlopez@example.com', 'password' => Hash::make('password123'), 'email_verified_at' => '2025-03-27 19:10:52', 'person_id' => $people[10]->id, 'role' => 'host_user'],
            ['email' => 'rlee@example.com', 'password' => Hash::make('password123'), 'email_verified_at' => '2025-03-27 19:10:52', 'person_id' => $people[11]->id, 'role' => 'host_user'],
            ['email' => 'kwhite@example.com', 'password' => Hash::make('password123'), 'email_verified_at' => '2025-03-27 19:10:52', 'person_id' => $people[12]->id, 'role' => 'host_user'],
            // additional tourist users for testing plan expirations
            ['email' => 'tjackson@example.com', 'password' => Hash::make('password123'), 'email_verified_at' => '2025-03-27 19:10:52', 'person_id' => $people[13]->id, 'role' => 'tourist'],
            ['email' => 'wtorres@example.com', 'password' => Hash::make('password123'), 'email_verified_at' => null, 'person_id' => $people[14]->id, 'role' => 'tourist'],
            // additional verified external users
            ['email' => 'exuser1@example.com', 'password' => Hash::make('password123'), 'email_verified_at' => now(), 'person_id' => $people[15]->id, 'role' => 'external_user'],
            ['email' => 'exuser2@example.com', 'password' => Hash::make('password123'), 'email_verified_at' => now(), 'person_id' => $people[16]->id, 'role' => 'external_user'],
            ['email' => 'exuser3@example.com', 'password' => Hash::make('password123'), 'email_verified_at' => now(), 'person_id' => $people[17]->id, 'role' => 'external_user'],
            // additional verified tourist users
            ['email' => 'tourist1@example.com', 'password' => Hash::make('password123'), 'email_verified_at' => now(), 'person_id' => $people[18]->id, 'role' => 'tourist'],
            ['email' => 'tourist2@example.com', 'password' => Hash::make('password123'), 'email_verified_at' => now(), 'person_id' => $people[19]->id, 'role' => 'tourist'],
            ['email' => 'tourist3@example.com', 'password' => Hash::make('password123'), 'email_verified_at' => now(), 'person_id' => $people[20]->id, 'role' => 'tourist'],
        ];

        foreach ($users as $user) {
            $user['username'] = $user['email'];
            User::create($user);
        }
    }
}
