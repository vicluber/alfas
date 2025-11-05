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
        
        // Check if we have enough people (need 21 users + 1 admin = 22 total)
        if ($people->count() < 22) {
            throw new \Exception("Not enough people seeded. Expected at least 22, got {$people->count()}. Run PeopleSeeder first.");
        }

        // Skip first person (admin person created by AdminUserSeeder)
        $users = [
            ['email' => 'hostuser@alfas.com', 'password' => Hash::make('Luthiers1.*'), 'email_verified_at' => null, 'person_id' => $people[1]->id, 'role' => 'host_user', 'alfa_module_id' => 1],
            ['email' => 'bjohnson@example.com', 'password' => Hash::make('Luthiers1.*'), 'email_verified_at' => '2025-03-27 19:10:52', 'person_id' => $people[2]->id, 'role' => 'agency_user', 'alfa_module_id' => 1],
            ['email' => 'edavis@example.com', 'password' => Hash::make('Luthiers1.*'), 'email_verified_at' => '2025-03-27 19:10:52', 'person_id' => $people[3]->id, 'role' => 'client', 'alfa_module_id' => 1],
            ['email' => 'mbrown@example.com', 'password' => Hash::make('Luthiers1.*'), 'email_verified_at' => '2025-03-27 19:10:52', 'person_id' => $people[4]->id, 'role' => 'admin', 'alfa_module_id' => null], // Admin can manage all modules
            ['email' => 'business@alfas.com', 'password' => Hash::make('Luthiers1.*'), 'email_verified_at' => null, 'person_id' => $people[5]->id, 'role' => 'business_user', 'alfa_module_id' => 1],
            ['email' => 'dmartinez@example.com', 'password' => Hash::make('Luthiers1.*'), 'email_verified_at' => '2025-03-27 19:10:52', 'person_id' => $people[6]->id, 'role' => 'client', 'alfa_module_id' => 1],
            ['email' => 'etaylor@example.com', 'password' => Hash::make('Luthiers1.*'), 'email_verified_at' => '2025-03-27 19:10:52', 'person_id' => $people[7]->id, 'role' => 'agency_user', 'alfa_module_id' => 1],
            ['email' => 'danderson@example.com', 'password' => Hash::make('Luthiers1.*'), 'email_verified_at' => '2025-03-27 19:10:52', 'person_id' => $people[8]->id, 'role' => 'client', 'alfa_module_id' => 2], // Cosmetics user
            ['email' => 'othomas@example.com', 'password' => Hash::make('Luthiers1.*'), 'email_verified_at' => '2025-03-27 19:10:52', 'person_id' => $people[9]->id, 'role' => 'admin', 'alfa_module_id' => null], // Admin can manage all modules
            ['email' => 'jlopez@example.com', 'password' => Hash::make('Luthiers1.*'), 'email_verified_at' => '2025-03-27 19:10:52', 'person_id' => $people[10]->id, 'role' => 'host_user', 'alfa_module_id' => 1],
            ['email' => 'rlee@example.com', 'password' => Hash::make('Luthiers1.*'), 'email_verified_at' => '2025-03-27 19:10:52', 'person_id' => $people[11]->id, 'role' => 'host_user', 'alfa_module_id' => 2], // Cosmetics host
            ['email' => 'kwhite@example.com', 'password' => Hash::make('Luthiers1.*'), 'email_verified_at' => '2025-03-27 19:10:52', 'person_id' => $people[12]->id, 'role' => 'host_user', 'alfa_module_id' => 1],
            // additional tourist users for testing plan expirations
            ['email' => 'tjackson@example.com', 'password' => Hash::make('Luthiers1.*'), 'email_verified_at' => '2025-03-27 19:10:52', 'person_id' => $people[13]->id, 'role' => 'client', 'alfa_module_id' => 1],
            ['email' => 'wtorres@example.com', 'password' => Hash::make('Luthiers1.*'), 'email_verified_at' => null, 'person_id' => $people[14]->id, 'role' => 'client', 'alfa_module_id' => 1],
            // additional verified external users
            ['email' => 'exuser1@example.com', 'password' => Hash::make('Luthiers1.*'), 'email_verified_at' => now(), 'person_id' => $people[15]->id, 'role' => 'client', 'alfa_module_id' => 1],
            ['email' => 'exuser2@example.com', 'password' => Hash::make('Luthiers1.*'), 'email_verified_at' => now(), 'person_id' => $people[16]->id, 'role' => 'client', 'alfa_module_id' => 2], // Cosmetics user
            ['email' => 'exuser3@example.com', 'password' => Hash::make('Luthiers1.*'), 'email_verified_at' => now(), 'person_id' => $people[17]->id, 'role' => 'client', 'alfa_module_id' => 1],
            // additional verified tourist users
            ['email' => 'tourist1@example.com', 'password' => Hash::make('Luthiers1.*'), 'email_verified_at' => now(), 'person_id' => $people[18]->id, 'role' => 'client', 'alfa_module_id' => 1],
            ['email' => 'tourist2@example.com', 'password' => Hash::make('Luthiers1.*'), 'email_verified_at' => now(), 'person_id' => $people[19]->id, 'role' => 'client', 'alfa_module_id' => 2], // Cosmetics tourist
            ['email' => 'tourist3@example.com', 'password' => Hash::make('Luthiers1.*'), 'email_verified_at' => now(), 'person_id' => $people[20]->id, 'role' => 'client', 'alfa_module_id' => 1],
        ];

        foreach ($users as $user) {
            $user['username'] = $user['email'];
            User::create($user);
        }
    }
}
