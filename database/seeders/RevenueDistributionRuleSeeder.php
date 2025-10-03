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
        // Clear existing rules first (delete children first to avoid foreign key issues)
        DB::table('revenue_distributions')->delete();
        DB::table('revenue_distribution_rules')->delete();

        // 1. GLOBAL DEFAULT: 100% to platform (for plans without module or non-Argentina individual purchases)
        RevenueDistributionRule::create([
            'invoice_type' => 'plan_purchase',
            'alfa_module_id' => null,
            'receiver_role' => 'platform',
            'location_context' => null,
            'geographic_scope' => null,
            'requires_geographic_match' => false,
            'percentage' => 100.00,
            'is_global_default' => true,
        ]);

        $this->command->info('✅ Global default rule created: 100% to platform');

        // 2. AGENCY SALES: 25% agent + 50% platform + 25% business (Tourism)
        RevenueDistributionRule::create([
            'invoice_type' => 'agency_sale',
            'alfa_module_id' => 1, // Tourism
            'receiver_role' => 'agent',
            'location_context' => null,
            'geographic_scope' => null,
            'requires_geographic_match' => false,
            'percentage' => 25.00,
            'is_global_default' => false,
        ]);

        RevenueDistributionRule::create([
            'invoice_type' => 'agency_sale',
            'alfa_module_id' => 1, // Tourism
            'receiver_role' => 'platform',
            'location_context' => null,
            'geographic_scope' => null,
            'requires_geographic_match' => false,
            'percentage' => 50.00,
            'is_global_default' => false,
        ]);

        RevenueDistributionRule::create([
            'invoice_type' => 'agency_sale',
            'alfa_module_id' => 1, // Tourism
            'receiver_role' => 'business',
            'location_context' => 'plan_location',
            'geographic_scope' => 'city',
            'requires_geographic_match' => true,
            'percentage' => 25.00,
            'is_global_default' => false,
        ]);

        // 3. AGENCY SALES: 25% agent + 50% platform + 25% business (Cosmetics)
        RevenueDistributionRule::create([
            'invoice_type' => 'agency_sale',
            'alfa_module_id' => 2, // Cosmetics
            'receiver_role' => 'agent',
            'location_context' => null,
            'geographic_scope' => null,
            'requires_geographic_match' => false,
            'percentage' => 25.00,
            'is_global_default' => false,
        ]);

        RevenueDistributionRule::create([
            'invoice_type' => 'agency_sale',
            'alfa_module_id' => 2, // Cosmetics
            'receiver_role' => 'platform',
            'location_context' => null,
            'geographic_scope' => null,
            'requires_geographic_match' => false,
            'percentage' => 50.00,
            'is_global_default' => false,
        ]);

        RevenueDistributionRule::create([
            'invoice_type' => 'agency_sale',
            'alfa_module_id' => 2, // Cosmetics
            'receiver_role' => 'business',
            'location_context' => 'plan_location',
            'geographic_scope' => 'city',
            'requires_geographic_match' => true,
            'percentage' => 25.00,
            'is_global_default' => false,
        ]);

        $this->command->info('✅ Agency sales rules created: 25% agent + 50% platform + 25% business (both modules)');

        // 4. INDIVIDUAL PURCHASES: 50% platform + 25% business + 25% agencies (Tourism)
        RevenueDistributionRule::create([
            'invoice_type' => 'plan_purchase',
            'alfa_module_id' => 1, // Tourism
            'receiver_role' => 'platform',
            'location_context' => null,
            'geographic_scope' => null,
            'requires_geographic_match' => false,
            'percentage' => 50.00,
            'is_global_default' => false,
        ]);

        RevenueDistributionRule::create([
            'invoice_type' => 'plan_purchase',
            'alfa_module_id' => 1, // Tourism
            'receiver_role' => 'business',
            'location_context' => 'plan_location',
            'geographic_scope' => 'city',
            'requires_geographic_match' => true,
            'percentage' => 25.00,
            'is_global_default' => false,
        ]);

        RevenueDistributionRule::create([
            'invoice_type' => 'plan_purchase',
            'alfa_module_id' => 1, // Tourism
            'receiver_role' => 'agent',
            'location_context' => 'client_location',
            'geographic_scope' => 'city',
            'requires_geographic_match' => true,
            'percentage' => 25.00,
            'is_global_default' => false,
        ]);

        // 5. INDIVIDUAL PURCHASES: 50% platform + 25% business + 25% agencies (Cosmetics)
        RevenueDistributionRule::create([
            'invoice_type' => 'plan_purchase',
            'alfa_module_id' => 2, // Cosmetics
            'receiver_role' => 'platform',
            'location_context' => null,
            'geographic_scope' => null,
            'requires_geographic_match' => false,
            'percentage' => 50.00,
            'is_global_default' => false,
        ]);

        RevenueDistributionRule::create([
            'invoice_type' => 'plan_purchase',
            'alfa_module_id' => 2, // Cosmetics
            'receiver_role' => 'business',
            'location_context' => 'plan_location',
            'geographic_scope' => 'city',
            'requires_geographic_match' => true,
            'percentage' => 25.00,
            'is_global_default' => false,
        ]);

        RevenueDistributionRule::create([
            'invoice_type' => 'plan_purchase',
            'alfa_module_id' => 2, // Cosmetics
            'receiver_role' => 'agent',
            'location_context' => 'client_location',
            'geographic_scope' => 'city',
            'requires_geographic_match' => true,
            'percentage' => 25.00,
            'is_global_default' => false,
        ]);

        $this->command->info('✅ Individual purchase rules created: 50% platform + 25% business + 25% agencies (both modules)');

        $this->command->info('');
        $this->command->info('🎯 CLEAN REVENUE DISTRIBUTION RULES SUMMARY:');
        $this->command->info('');
        $this->command->info('📋 GLOBAL DEFAULT:');
        $this->command->info('   • Plan purchases (no module): 100% → Platform');
        $this->command->info('');
        $this->command->info('🏢 AGENCY SALES (when agent creates sale):');
        $this->command->info('   • Tourism & Cosmetics: 25% → Agent, 50% → Platform, 25% → Business (plan location)');
        $this->command->info('');
        $this->command->info('👤 INDIVIDUAL PURCHASES (when user buys directly):');
        $this->command->info('   • Tourism & Cosmetics: 50% → Platform, 25% → Business (plan location), 25% → Agencies (user location)');
        $this->command->info('');
    }
}
