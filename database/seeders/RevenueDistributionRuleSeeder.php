<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
use App\Models\RevenueDistributionRule;

class RevenueDistributionRuleSeeder extends Seeder
{
    public function run(): void
    {
        $this->command->info('Creating Revenue Distribution Rules from production backup...');

        // Clear existing rules first (delete children first to avoid foreign key issues)
        DB::table('revenue_distributions')->delete();
        DB::table('revenue_distribution_rules')->delete();

        $rules = [
            [
                'id' => 1,
                'invoice_type' => 'agency_plan_sale',
                'alfa_module_id' => 2,
                'receiver_role' => 'platform',
                'percentage' => 100.00,
                'location_context' => null,
                'geographic_scope' => null,
                'amount_source' => 'total_paid',
            ],
            [
                'id' => 2,
                'invoice_type' => 'direct_plan_purchase',
                'alfa_module_id' => 2,
                'receiver_role' => 'platform',
                'percentage' => 100.00,
                'location_context' => null,
                'geographic_scope' => null,
                'amount_source' => 'total_paid',
            ],
            [
                'id' => 3,
                'invoice_type' => 'local_product_purchase',
                'alfa_module_id' => 2,
                'receiver_role' => 'business',
                'percentage' => 100.00,
                'location_context' => null,
                'geographic_scope' => null,
                'amount_source' => 'business_expected_price',
            ],
            [
                'id' => 4,
                'invoice_type' => 'marketplace_product_purchase',
                'alfa_module_id' => 2,
                'receiver_role' => 'business',
                'percentage' => 100.00,
                'location_context' => null,
                'geographic_scope' => null,
                'amount_source' => 'business_expected_price',
            ],
            [
                'id' => 5,
                'invoice_type' => 'marketplace_product_purchase',
                'alfa_module_id' => 2,
                'receiver_role' => 'business',
                'percentage' => 33.30,
                'location_context' => null,
                'geographic_scope' => null,
                'amount_source' => 'business_discount_amount',
            ],
            [
                'id' => 6,
                'invoice_type' => 'marketplace_product_purchase',
                'alfa_module_id' => 2,
                'receiver_role' => 'platform',
                'percentage' => 66.60,
                'location_context' => null,
                'geographic_scope' => null,
                'amount_source' => 'platform_markup_amount',
            ],
            [
                'id' => 7,
                'invoice_type' => 'marketplace_product_purchase',
                'alfa_module_id' => 2,
                'receiver_role' => 'agent',
                'percentage' => 33.30,
                'location_context' => null,
                'geographic_scope' => null,
                'amount_source' => 'tax_amount',
            ],
        ];

        foreach ($rules as $rule) {
            RevenueDistributionRule::create($rule);
            $this->command->info("   ✓ Rule {$rule['id']}: {$rule['invoice_type']} → {$rule['percentage']}% to {$rule['receiver_role']} (from {$rule['amount_source']})");
        }

        $this->command->info("✅ Created 7 Revenue Distribution Rules");
        $this->command->info('');
        $this->command->info('📋 REVENUE RULES SUMMARY (All for Cosmética Module):');
        $this->command->info('');
        $this->command->info('🏢 AGENCY PLAN SALE:');
        $this->command->info('   • 100% → Platform (from total_paid)');
        $this->command->info('');
        $this->command->info('👤 DIRECT PLAN PURCHASE:');
        $this->command->info('   • 100% → Platform (from total_paid)');
        $this->command->info('');
        $this->command->info('🛍️ LOCAL PRODUCT PURCHASE:');
        $this->command->info('   • 100% → Business (from business_expected_price)');
        $this->command->info('');
        $this->command->info('🌐 MARKETPLACE PRODUCT PURCHASE:');
        $this->command->info('   • 100% → Business (from business_expected_price)');
        $this->command->info('   • 33.3% → Business (from business_discount_amount)');
        $this->command->info('   • 66.6% → Platform (from platform_markup_amount)');
        $this->command->info('   • 33.3% → Agent (from tax_amount) ⚠️ WARNING: Using tax_amount seems unusual');
        $this->command->info('');
    }
}
