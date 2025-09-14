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
        // Add alfa_module_id to businesses
        Schema::table('businesses', function (Blueprint $table) {
            $table->unsignedBigInteger('alfa_module_id')->nullable()->after('id');
            $table->foreign('alfa_module_id')->references('id')->on('alfa_modules')->onDelete('set null');
        });

        // Add alfa_module_id to users  
        Schema::table('users', function (Blueprint $table) {
            $table->unsignedBigInteger('alfa_module_id')->nullable()->after('role');
            $table->foreign('alfa_module_id')->references('id')->on('alfa_modules')->onDelete('set null');
        });

        // Add alfa_module_id to products
        Schema::table('products', function (Blueprint $table) {
            $table->unsignedBigInteger('alfa_module_id')->nullable()->after('business_id');
            $table->foreign('alfa_module_id')->references('id')->on('alfa_modules')->onDelete('set null');
        });

        // Add alfa_module_id to plans
        Schema::table('plans', function (Blueprint $table) {
            $table->unsignedBigInteger('alfa_module_id')->nullable()->after('city_id');
            $table->foreign('alfa_module_id')->references('id')->on('alfa_modules')->onDelete('set null');
        });

        // Add alfa_module_id to agencies
        Schema::table('agencies', function (Blueprint $table) {
            $table->unsignedBigInteger('alfa_module_id')->nullable()->after('id');
            $table->foreign('alfa_module_id')->references('id')->on('alfa_modules')->onDelete('set null');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        // Remove from agencies
        Schema::table('agencies', function (Blueprint $table) {
            $table->dropForeign(['alfa_module_id']);
            $table->dropColumn('alfa_module_id');
        });

        // Remove from plans
        Schema::table('plans', function (Blueprint $table) {
            $table->dropForeign(['alfa_module_id']);
            $table->dropColumn('alfa_module_id');
        });

        // Remove from products
        Schema::table('products', function (Blueprint $table) {
            $table->dropForeign(['alfa_module_id']);
            $table->dropColumn('alfa_module_id');
        });

        // Remove from users
        Schema::table('users', function (Blueprint $table) {
            $table->dropForeign(['alfa_module_id']);
            $table->dropColumn('alfa_module_id');
        });

        // Remove from businesses
        Schema::table('businesses', function (Blueprint $table) {
            $table->dropForeign(['alfa_module_id']);
            $table->dropColumn('alfa_module_id');
        });
    }
};
