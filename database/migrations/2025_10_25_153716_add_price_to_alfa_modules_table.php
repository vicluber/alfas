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
            $table->decimal('price', 8, 2)->default(29.99)->after('name')->comment('Plan price for this module');
        });
        
        // Set initial prices for existing modules
        DB::table('alfa_modules')->where('name', 'Turismo')->update(['price' => 29.99]);
        DB::table('alfa_modules')->where('name', 'Cosmética')->update(['price' => 24.99]);
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('alfa_modules', function (Blueprint $table) {
            $table->dropColumn('price');
        });
    }
};
