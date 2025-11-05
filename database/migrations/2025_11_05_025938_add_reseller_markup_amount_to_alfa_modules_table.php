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
        Schema::table('alfa_modules', function (Blueprint $table) {
            // Rename market_markup to first_market_markup
            $table->renameColumn('market_markup', 'first_market_markup');
            // Add second_market_markup
            $table->decimal('second_market_markup', 8, 2)->nullable()->after('minimum_discount_threshold');
            
            // Rename price to client_price
            $table->renameColumn('price', 'client_price');
        });
        
        Schema::table('alfa_modules', function (Blueprint $table) {
            // Add agent_price after client_price rename is done
            $table->decimal('agent_price', 8, 2)->nullable()->after('client_price');
            // Add plan_duration in days
            $table->integer('plan_duration')->nullable()->after('second_market_markup');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('alfa_modules', function (Blueprint $table) {
            // Drop plan_duration
            $table->dropColumn('plan_duration');
            // Drop agent_price
            $table->dropColumn('agent_price');
            // Rename client_price back to price
            $table->renameColumn('client_price', 'price');
            
            // Drop second_market_markup
            $table->dropColumn('second_market_markup');
            // Rename first_market_markup back to market_markup
            $table->renameColumn('first_market_markup', 'market_markup');
        });
    }
};
