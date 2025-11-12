<?php

namespace Database\Seeders;

// use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    /**
     * Seed the application's database.
     */
    public function run(): void
    {
        $this->call([
            StateSeeder::class,
            CitySeeder::class,
            NeighborhoodSeeder::class,
            // AdminUserSeeder::class,
            // CategorySeeder::class,
            // AlfaModuleSeeder::class,
            // BusinessesSeeder::class,
            // AgenciesSeeder::class,
            // PeopleSeeder::class,
            // UsersSeeder::class,
            // ProductsSeeder::class,
            // PlanSeeder::class,
            // AgreementSeeder::class,
            // InvoiceSeeder::class,
            // RevenueDistributionRuleSeeder::class,
        ]);
    }
}
