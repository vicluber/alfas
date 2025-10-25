<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::table('alfa_modules', function (Blueprint $table) {
            $table->decimal('market_markup', 5, 2)->default(50.00)->after('price')->comment('Percentage markup applied to marketplace products (e.g., 50.00 means platform takes 50% of original discount)');
        });
        
        // Set initial market markup for existing modules
        DB::table('alfa_modules')->where('name', 'tourism')->update(['market_markup' => 50.00]);
        DB::table('alfa_modules')->where('name', 'cosmetics')->update(['market_markup' => 50.00]);
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('alfa_modules', function (Blueprint $table) {
            $table->dropColumn('market_markup');
        });
    }
};
