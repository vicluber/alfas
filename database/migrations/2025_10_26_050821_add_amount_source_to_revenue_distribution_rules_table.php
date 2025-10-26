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
            $table->enum('amount_source', [
                'total_paid',
                'business_expected_price', 
                'platform_markup_amount',
                'subtotal',
                'tax_amount',
                'business_discount_amount',
                'original_price'
            ])->default('total_paid')->after('percentage')
            ->comment('Which invoice amount to apply percentage to');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('revenue_distribution_rules', function (Blueprint $table) {
            $table->dropColumn('amount_source');
        });
    }
};
