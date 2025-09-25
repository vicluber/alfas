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
            AlfaModuleSeeder::class,
            AdminUserSeeder::class,
            AgenciesSeeder::class,
            BusinessesSeeder::class,
            PeopleSeeder::class,
            UsersSeeder::class,
            ProductsSeeder::class,
            InvoiceSeeder::class,
            PlanSeeder::class,
            AgreementSeeder::class,
            RevenueDistributionRuleSeeder::class,
        ]);
    }
}
