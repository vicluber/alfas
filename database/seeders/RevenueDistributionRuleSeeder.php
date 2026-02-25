<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\AlfaModule;
use App\Models\RevenueDistributionRule;

class RevenueDistributionRuleSeeder extends Seeder
{
    public function run(): void
    {
        $turismo = AlfaModule::where('name', 'Turismo')->firstOrFail();

        $rules = [
            [
                'invoice_type'     => 'marketplace_product_purchase',
                'alfa_module_id'   => $turismo->id,
                'receiver_role'    => 'platform',
                'percentage'       => 33.30,
                'location_context' => null,
                'geographic_scope' => null,
                'amount_source'    => 'platform_markup_amount',
            ],
            [
                'invoice_type'     => 'marketplace_product_purchase',
                'alfa_module_id'   => $turismo->id,
                'receiver_role'    => 'business',
                'percentage'       => 33.30,
                'location_context' => null,
                'geographic_scope' => null,
                'amount_source'    => 'platform_markup_amount',
            ],
            [
                'invoice_type'     => 'marketplace_product_purchase',
                'alfa_module_id'   => $turismo->id,
                'receiver_role'    => 'agent',
                'percentage'       => 33.30,
                'location_context' => null,
                'geographic_scope' => null,
                'amount_source'    => 'platform_markup_amount',
            ],
            [
                'invoice_type'     => 'agency_plan_sale',
                'alfa_module_id'   => $turismo->id,
                'receiver_role'    => 'platform',
                'percentage'       => 66.70,
                'location_context' => null,
                'geographic_scope' => null,
                'amount_source'    => 'total_paid',
            ],
            [
                'invoice_type'     => 'agency_plan_sale',
                'alfa_module_id'   => $turismo->id,
                'receiver_role'    => 'business',
                'percentage'       => 33.30,
                'location_context' => 'plan_location',
                'geographic_scope' => 'city',
                'amount_source'    => 'total_paid',
            ],
        ];

        foreach ($rules as $rule) {
            RevenueDistributionRule::firstOrCreate(
                [
                    'invoice_type'   => $rule['invoice_type'],
                    'alfa_module_id' => $rule['alfa_module_id'],
                    'receiver_role'  => $rule['receiver_role'],
                    'amount_source'  => $rule['amount_source'],
                ],
                $rule
            );
        }
    }
}
