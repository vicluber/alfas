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
        Schema::table('market_products', function (Blueprint $table) {
            // Add seller_type to differentiate client vs platform sales
            $table->enum('seller_type', ['client', 'platform'])->default('client')->after('status');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('market_products', function (Blueprint $table) {
            // Remove seller_type column
            $table->dropColumn('seller_type');
        });
    }
};
