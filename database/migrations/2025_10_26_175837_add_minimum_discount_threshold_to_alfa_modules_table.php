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
            $table->decimal('minimum_discount_threshold', 10, 2)->default(20000.00)->after('market_markup')
                  ->comment('Minimum total discount amount required for business to publish products');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('alfa_modules', function (Blueprint $table) {
            $table->dropColumn('minimum_discount_threshold');
        });
    }
};
