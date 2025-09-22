<?php

namespace Database\Seeders;

use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;
use App\Models\RevenueDistributionRule;

class RevenueDistributionRuleSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        // Global default rules (when no specific alfa_module rules exist)
        
        // Plan Purchase Rules (User buys plan directly from platform)
        RevenueDistributionRule::create([
            'invoice_type' => 'plan_purchase',
            'alfa_module_id' => null,
            'receiver_role' => 'platform',
            'percentage' => 100.00,
            'is_global_default' => true,
        ]);

        // Product Purchase Rules (User buys discounted product from business)
        RevenueDistributionRule::create([
            'invoice_type' => 'product_purchase',
            'alfa_module_id' => null,
            'receiver_role' => 'business',
            'percentage' => 90.00,
            'is_global_default' => true,
        ]);

        RevenueDistributionRule::create([
            'invoice_type' => 'product_purchase',
            'alfa_module_id' => null,
            'receiver_role' => 'platform',
            'percentage' => 10.00,
            'is_global_default' => true,
        ]);

        // Agency Sale Rules (Agency sells plan to client)
        RevenueDistributionRule::create([
            'invoice_type' => 'agency_sale',
            'alfa_module_id' => null,
            'receiver_role' => 'agent',
            'percentage' => 30.00,
            'is_global_default' => true,
        ]);

        RevenueDistributionRule::create([
            'invoice_type' => 'agency_sale',
            'alfa_module_id' => null,
            'receiver_role' => 'platform',
            'percentage' => 70.00,
            'is_global_default' => true,
        ]);

        // Marketplace Sale Rules (User buys resold discount)
        RevenueDistributionRule::create([
            'invoice_type' => 'marketplace_sale',
            'alfa_module_id' => null,
            'receiver_role' => 'reseller',
            'percentage' => 70.00,
            'is_global_default' => true,
        ]);

        RevenueDistributionRule::create([
            'invoice_type' => 'marketplace_sale',
            'alfa_module_id' => null,
            'receiver_role' => 'business',
            'percentage' => 20.00,
            'is_global_default' => true,
        ]);

        RevenueDistributionRule::create([
            'invoice_type' => 'marketplace_sale',
            'alfa_module_id' => null,
            'receiver_role' => 'platform',
            'percentage' => 10.00,
            'is_global_default' => true,
        ]);

        $this->command->info('Global revenue distribution rules created successfully!');
        
        // MODULE-SPECIFIC RULES FOR TOURISM AND COSMETICS
        
        // Tourism Agency Rules (25% commission instead of 30% global default)
        RevenueDistributionRule::create([
            'invoice_type' => 'agency_sale',
            'alfa_module_id' => 1, // tourism module
            'receiver_role' => 'agent',
            'percentage' => 25.00,
            'is_global_default' => false,
        ]);

        RevenueDistributionRule::create([
            'invoice_type' => 'agency_sale',
            'alfa_module_id' => 1, // tourism module
            'receiver_role' => 'platform',
            'percentage' => 75.00,
            'is_global_default' => false,
        ]);

        // Cosmetics Agency Rules (50% commission instead of 30% global default)
        RevenueDistributionRule::create([
            'invoice_type' => 'agency_sale',
            'alfa_module_id' => 2, // cosmetics module
            'receiver_role' => 'agent',
            'percentage' => 50.00,
            'is_global_default' => false,
        ]);

        RevenueDistributionRule::create([
            'invoice_type' => 'agency_sale',
            'alfa_module_id' => 2, // cosmetics module
            'receiver_role' => 'platform',
            'percentage' => 50.00,
            'is_global_default' => false,
        ]);

        $this->command->info('Module-specific agency rules created:');
        $this->command->info('- Tourism agencies: 25% commission');
        $this->command->info('- Cosmetics agencies: 50% commission');
    }
}
