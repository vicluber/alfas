<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('revenue_distribution_rules', function (Blueprint $table) {
            // receiver_source separates HOW the receiver is found from WHAT TYPE it is:
            // - invoice_seller: resolve from invoice.seller_person_id (or agency_id for agent)
            // - invoice_buyer: resolve from invoice.buyer_person_id (e.g. host_user who paid for the plan)
            // - geographic: search DB by receiver_role entity type + location_context + geographic_scope
            $table->string('receiver_source')->default('geographic')->after('receiver_role');
        });

        // platform is always resolved directly to the platform person — never geographic
        DB::table('revenue_distribution_rules')
            ->where('receiver_role', 'platform')
            ->update(['receiver_source' => 'invoice_seller']);

        // 'reseller' was "take the original plan owner from invoice" — maps to business + invoice_seller
        DB::table('revenue_distribution_rules')
            ->where('receiver_role', 'reseller')
            ->update([
                'receiver_role'    => 'business',
                'receiver_source'  => 'invoice_seller',
                'location_context' => null,
                'geographic_scope' => null,
            ]);

        // 'marketplace_agent' was a geographic agency lookup — now just agent + geographic
        DB::table('revenue_distribution_rules')
            ->where('receiver_role', 'marketplace_agent')
            ->update([
                'receiver_role'   => 'agent',
                'receiver_source' => 'geographic',
            ]);

        // 'host' renamed to 'partner' (host_user role is a tier-2 plan reseller, not accommodation-specific)
        // host with no location_context → invoice_buyer (the host_user who paid for the guest's plan)
        DB::table('revenue_distribution_rules')
            ->where('receiver_role', 'host')
            ->whereNull('location_context')
            ->update([
                'receiver_role'   => 'partner',
                'receiver_source' => 'invoice_buyer',
            ]);

        DB::table('revenue_distribution_rules')
            ->where('receiver_role', 'host')
            ->whereNotNull('location_context')
            ->update([
                'receiver_role'   => 'partner',
                'receiver_source' => 'geographic',
            ]);

        // business/agent with no location_context → old code used invoice.seller_person_id
        DB::table('revenue_distribution_rules')
            ->whereIn('receiver_role', ['business', 'agent'])
            ->whereNull('location_context')
            ->update(['receiver_source' => 'invoice_seller']);

        // business/agent with location_context → old code searched geographically
        DB::table('revenue_distribution_rules')
            ->whereIn('receiver_role', ['business', 'agent'])
            ->whereNotNull('location_context')
            ->update(['receiver_source' => 'geographic']);

        // Drop the old unique constraint — uniqueness is enforced via percentage-sum validation
        Schema::table('revenue_distribution_rules', function (Blueprint $table) {
            try {
                $table->dropUnique('unique_rule_combination_geo');
            } catch (\Exception $e) {
                // Constraint may not exist on fresh installs
            }
        });
    }

    public function down(): void
    {
        Schema::table('revenue_distribution_rules', function (Blueprint $table) {
            $table->dropColumn('receiver_source');
        });

        // Restore host role name
        DB::table('revenue_distribution_rules')
            ->where('receiver_role', 'partner')
            ->update(['receiver_role' => 'host']);
    }
};
