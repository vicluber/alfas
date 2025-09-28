<?php

namespace Database\Seeders;

use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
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

        // MODULE-SPECIFIC GEOGRAPHIC DISTRIBUTION RULES FOR PLAN PURCHASES
        
        // TOURISM PLAN PURCHASES (alfa_module_id = 1): 25% local agencies + 25% destination businesses + 50% platform
        
        // 25% to agencies in client's location (where they live)
        RevenueDistributionRule::create([
            'invoice_type' => 'plan_purchase',
            'alfa_module_id' => 1, // Tourism module
            'receiver_role' => 'agent',
            'location_context' => 'client_location',
            'geographic_scope' => 'city',
            'requires_geographic_match' => true,
            'percentage' => 25.00,
            'is_global_default' => false,
        ]);

        // 25% to businesses in plan's target location (where plan will be used)
        RevenueDistributionRule::create([
            'invoice_type' => 'plan_purchase',
            'alfa_module_id' => 1, // Tourism module
            'receiver_role' => 'business',
            'location_context' => 'plan_location',
            'geographic_scope' => 'city',
            'requires_geographic_match' => true,
            'percentage' => 25.00,
            'is_global_default' => false,
        ]);

        // 50% to platform
        RevenueDistributionRule::create([
            'invoice_type' => 'plan_purchase',
            'alfa_module_id' => 1, // Tourism module
            'receiver_role' => 'platform',
            'location_context' => null,
            'geographic_scope' => null,
            'requires_geographic_match' => false,
            'percentage' => 50.00,
            'is_global_default' => false,
        ]);

        // COSMETICS PLAN PURCHASES (alfa_module_id = 2): 30% local agencies + 20% destination businesses + 50% platform
        
        // 30% to agencies in client's location
        RevenueDistributionRule::create([
            'invoice_type' => 'plan_purchase',
            'alfa_module_id' => 2, // Cosmetics module
            'receiver_role' => 'agent',
            'location_context' => 'client_location',
            'geographic_scope' => 'city',
            'requires_geographic_match' => true,
            'percentage' => 30.00,
            'is_global_default' => false,
        ]);

        // 20% to businesses in plan's target location
        RevenueDistributionRule::create([
            'invoice_type' => 'plan_purchase',
            'alfa_module_id' => 2, // Cosmetics module
            'receiver_role' => 'business',
            'location_context' => 'plan_location',
            'geographic_scope' => 'city',
            'requires_geographic_match' => true,
            'percentage' => 20.00,
            'is_global_default' => false,
        ]);

        // 50% to platform
        RevenueDistributionRule::create([
            'invoice_type' => 'plan_purchase',
            'alfa_module_id' => 2, // Cosmetics module
            'receiver_role' => 'platform',
            'location_context' => null,
            'geographic_scope' => null,
            'requires_geographic_match' => false,
            'percentage' => 50.00,
            'is_global_default' => false,
        ]);
        
        // MARKETPLACE AGENCY REVENUE RULES (agencies get money from expired discount sales)
        
        // Update marketplace sale rules to include agency revenue
        // 15% to agencies in buyer's location (for expired discount marketplace sales)
        RevenueDistributionRule::create([
            'invoice_type' => 'marketplace_sale',
            'alfa_module_id' => null,
            'receiver_role' => 'marketplace_agent',
            'location_context' => 'client_location',
            'geographic_scope' => 'city',
            'requires_geographic_match' => true,
            'percentage' => 15.00,
            'is_global_default' => true,
        ]);

        // Adjust existing marketplace rules to accommodate agency revenue
        // Reduce reseller from 70% to 55%
        DB::table('revenue_distribution_rules')
            ->where('invoice_type', 'marketplace_sale')
            ->where('receiver_role', 'reseller')
            ->where('percentage', 70.00)
            ->update(['percentage' => 55.00]);

        $this->command->info('Module-specific geographic distribution rules created:');
        $this->command->info('- Tourism plan purchases: 25% local agencies + 25% destination businesses + 50% platform');
        $this->command->info('- Cosmetics plan purchases: 30% local agencies + 20% destination businesses + 50% platform');
        $this->command->info('- Marketplace sales: 15% to agencies for expired discount sales');
        $this->command->info('- Updated marketplace: 55% reseller, 20% business, 15% agencies, 10% platform');
    }
}
