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
        // Add neighborhood_id to people table
        Schema::table('people', function (Blueprint $table) {
            $table->unsignedBigInteger('neighborhood_id')->nullable()->after('city_id');
            $table->foreign('neighborhood_id')->references('id')->on('neighborhoods')->onDelete('set null');
        });

        // Add neighborhood_id to agencies table
        Schema::table('agencies', function (Blueprint $table) {
            $table->unsignedBigInteger('neighborhood_id')->nullable()->after('city_id');
            $table->foreign('neighborhood_id')->references('id')->on('neighborhoods')->onDelete('set null');
        });

        // Add neighborhood_id to businesses table
        Schema::table('businesses', function (Blueprint $table) {
            $table->unsignedBigInteger('neighborhood_id')->nullable()->after('city_id');
            $table->foreign('neighborhood_id')->references('id')->on('neighborhoods')->onDelete('set null');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        // Remove neighborhood_id from people table
        Schema::table('people', function (Blueprint $table) {
            $table->dropForeign(['neighborhood_id']);
            $table->dropColumn('neighborhood_id');
        });

        // Remove neighborhood_id from agencies table
        Schema::table('agencies', function (Blueprint $table) {
            $table->dropForeign(['neighborhood_id']);
            $table->dropColumn('neighborhood_id');
        });

        // Remove neighborhood_id from businesses table
        Schema::table('businesses', function (Blueprint $table) {
            $table->dropForeign(['neighborhood_id']);
            $table->dropColumn('neighborhood_id');
        });
    }
};