<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     *
     * Removes the price column from market_products table.
     * Marketplace prices should be calculated dynamically from the product's current price,
     * not stored as a snapshot. This ensures prices stay current in high-inflation environments.
     */
    public function up(): void
    {
        Schema::table('market_products', function (Blueprint $table) {
            $table->dropColumn('price');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('market_products', function (Blueprint $table) {
            $table->decimal('price', 10, 2)->nullable();
        });
    }
};
