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
            AlfaZoneSeeder::class,
            AlfaModuleSeeder::class,
            RevenueDistributionRuleSeeder::class,
            // PeopleSeeder::class,
            // AgenciesSeeder::class,
            // BusinessesSeeder::class,
            // UsersSeeder::class,
            // ClientsSeeder::class,
            AdminUserSeeder::class,
            CategorySeeder::class,
            // ProductsSeeder::class,
            // PlanSeeder::class,
            // AgreementSeeder::class,
            // InvoiceSeeder::class,
        ]);
    }
}
