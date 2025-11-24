<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\User;
use Illuminate\Support\Facades\Hash;

class UsersSeeder extends Seeder
{
    public function run()
    {
        $this->command->info('Creating users...');

        $users = [
            // Agency users (IDs 1-10) - All Turismo
            ['id' => 1, 'person_id' => 1, 'email' => 'agency_1@alfas.com.ar', 'role' => 'agency_user', 'alfa_module_id' => 5],
            ['id' => 2, 'person_id' => 2, 'email' => 'agency_2@alfas.com.ar', 'role' => 'agency_user', 'alfa_module_id' => 5],
            ['id' => 3, 'person_id' => 3, 'email' => 'agency_3@alfas.com.ar', 'role' => 'agency_user', 'alfa_module_id' => 5],
            ['id' => 4, 'person_id' => 4, 'email' => 'agency_4@alfas.com.ar', 'role' => 'agency_user', 'alfa_module_id' => 5],
            ['id' => 5, 'person_id' => 5, 'email' => 'agency_5@alfas.com.ar', 'role' => 'agency_user', 'alfa_module_id' => 5],
            ['id' => 6, 'person_id' => 6, 'email' => 'agency_6@alfas.com.ar', 'role' => 'agency_user', 'alfa_module_id' => 5],
            ['id' => 7, 'person_id' => 7, 'email' => 'agency_7@alfas.com.ar', 'role' => 'agency_user', 'alfa_module_id' => 5],
            ['id' => 8, 'person_id' => 8, 'email' => 'agency_8@alfas.com.ar', 'role' => 'agency_user', 'alfa_module_id' => 5],
            ['id' => 9, 'person_id' => 9, 'email' => 'agency_9@alfas.com.ar', 'role' => 'agency_user', 'alfa_module_id' => 5],
            ['id' => 10, 'person_id' => 10, 'email' => 'agency_10@alfas.com.ar', 'role' => 'agency_user', 'alfa_module_id' => 5],

            // Business users (IDs 11-20) - All Turismo
            ['id' => 11, 'person_id' => 11, 'email' => 'business_1@alfas.com.ar', 'role' => 'business_user', 'alfa_module_id' => 5],
            ['id' => 12, 'person_id' => 12, 'email' => 'business_2@alfas.com.ar', 'role' => 'business_user', 'alfa_module_id' => 5],
            ['id' => 13, 'person_id' => 13, 'email' => 'business_3@alfas.com.ar', 'role' => 'business_user', 'alfa_module_id' => 5],
            ['id' => 14, 'person_id' => 14, 'email' => 'business_4@alfas.com.ar', 'role' => 'business_user', 'alfa_module_id' => 5],
            ['id' => 15, 'person_id' => 15, 'email' => 'business_5@alfas.com.ar', 'role' => 'business_user', 'alfa_module_id' => 5],
            ['id' => 16, 'person_id' => 16, 'email' => 'business_6@alfas.com.ar', 'role' => 'business_user', 'alfa_module_id' => 5],
            ['id' => 17, 'person_id' => 17, 'email' => 'business_7@alfas.com.ar', 'role' => 'business_user', 'alfa_module_id' => 5],
            ['id' => 18, 'person_id' => 18, 'email' => 'business_8@alfas.com.ar', 'role' => 'business_user', 'alfa_module_id' => 5],
            ['id' => 19, 'person_id' => 19, 'email' => 'business_9@alfas.com.ar', 'role' => 'business_user', 'alfa_module_id' => 5],
            ['id' => 20, 'person_id' => 20, 'email' => 'business_10@alfas.com.ar', 'role' => 'business_user', 'alfa_module_id' => 5],
        ];

        foreach ($users as $userData) {
            User::create([
                'id' => $userData['id'],
                'person_id' => $userData['person_id'],
                'username' => $userData['email'],
                'email' => $userData['email'],
                'password' => Hash::make('Luthiers1.*'),
                'role' => $userData['role'],
                'alfa_module_id' => $userData['alfa_module_id'],
                'email_verified_at' => now(),
            ]);

            $role = $userData['role'] === 'agency_user' ? 'agency' : 'business';
            $this->command->info("   ✓ Created {$role} user: {$userData['email']} (ID: {$userData['id']})");
        }

        $this->command->info("✅ Created 20 users total (10 agency users, 10 business users)");
        $this->command->info('   - All users belong to Turismo module (ID 5)');
        $this->command->info('   📧 All users can login with password: Luthiers1.*');
    }
}
