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
        Schema::table('plans', function (Blueprint $table) {
            // Add neighborhood_id for neighborhood-specific plans
            $table->unsignedBigInteger('neighborhood_id')->nullable()->after('city_id');
            
            // Add foreign key constraint
            $table->foreign('neighborhood_id')->references('id')->on('neighborhoods')->onDelete('set null');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('plans', function (Blueprint $table) {
            // Drop foreign key constraint first
            $table->dropForeign(['neighborhood_id']);
            
            // Drop the column
            $table->dropColumn('neighborhood_id');
        });
    }
};
