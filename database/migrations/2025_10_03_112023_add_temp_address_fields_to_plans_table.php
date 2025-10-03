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
            // Add temporary address fields for client location (used for revenue distribution)
            // These fields will be transferred to the person entity when user registers
            $table->unsignedTinyInteger('temp_state_id')->nullable()->after('alfa_module_id');
            $table->unsignedBigInteger('temp_city_id')->nullable()->after('temp_state_id');
            $table->unsignedBigInteger('temp_neighborhood_id')->nullable()->after('temp_city_id');
            
            // Add foreign key constraints with correct types
            $table->foreign('temp_state_id')->references('id')->on('states')->onDelete('set null');
            $table->foreign('temp_city_id')->references('id')->on('cities')->onDelete('set null');
            $table->foreign('temp_neighborhood_id')->references('id')->on('neighborhoods')->onDelete('set null');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('plans', function (Blueprint $table) {
            // Drop foreign key constraints
            $table->dropForeign(['temp_state_id']);
            $table->dropForeign(['temp_city_id']);
            $table->dropForeign(['temp_neighborhood_id']);
            
            // Drop the columns
            $table->dropColumn(['temp_state_id', 'temp_city_id', 'temp_neighborhood_id']);
        });
    }
};
