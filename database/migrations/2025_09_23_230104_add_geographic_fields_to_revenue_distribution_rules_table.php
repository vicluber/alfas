<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::table('revenue_distribution_rules', function (Blueprint $table) {
            // Geographic context for revenue distribution
            $table->string('location_context')->nullable()->after('receiver_role'); // 'client_location', 'plan_location', 'product_location'
            $table->string('geographic_scope')->nullable()->after('location_context'); // 'city', 'state', 'country'
            $table->boolean('requires_geographic_match')->default(false)->after('geographic_scope');
            
            // Update indexes
            $table->dropUnique('unique_rule_combination');
            $table->unique(['invoice_type', 'alfa_module_id', 'receiver_role', 'location_context'], 'unique_rule_combination_geo');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('revenue_distribution_rules', function (Blueprint $table) {
            $table->dropUnique('unique_rule_combination_geo');
            $table->dropColumn(['location_context', 'geographic_scope', 'requires_geographic_match']);
            $table->unique(['invoice_type', 'alfa_module_id', 'receiver_role'], 'unique_rule_combination');
        });
    }
};
