<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     *
     * Reverts the dual-markup system back to single market_markup.
     * - Renames first_market_markup back to market_markup
     * - Drops second_market_markup (unused)
     */
    public function up(): void
    {
        Schema::table('alfa_modules', function (Blueprint $table) {
            // Drop unused second_market_markup
            $table->dropColumn('second_market_markup');
        });

        Schema::table('alfa_modules', function (Blueprint $table) {
            // Rename first_market_markup back to market_markup
            $table->renameColumn('first_market_markup', 'market_markup');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('alfa_modules', function (Blueprint $table) {
            // Rename market_markup back to first_market_markup
            $table->renameColumn('market_markup', 'first_market_markup');
        });

        Schema::table('alfa_modules', function (Blueprint $table) {
            // Re-add second_market_markup
            $table->decimal('second_market_markup', 8, 2)->nullable()->after('minimum_discount_threshold');
        });
    }
};
