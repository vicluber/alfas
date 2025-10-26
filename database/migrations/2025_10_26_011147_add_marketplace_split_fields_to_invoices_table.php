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
        Schema::table('invoices', function (Blueprint $table) {
            $table->decimal('business_expected_amount', 10, 2)->nullable()->after('total_price')
                  ->comment('Amount that business should receive from this transaction');
            $table->decimal('platform_markup_amount', 10, 2)->nullable()->after('business_expected_amount')
                  ->comment('Additional markup amount charged by platform');
            $table->enum('distribution_type', ['simple', 'marketplace_split'])->default('simple')->after('platform_markup_amount')
                  ->comment('Type of revenue distribution: simple (total_price) or marketplace_split (business_expected + platform_markup)');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('invoices', function (Blueprint $table) {
            $table->dropColumn(['business_expected_amount', 'platform_markup_amount', 'distribution_type']);
        });
    }
};
