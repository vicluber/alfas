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
            $table->unsignedInteger('marketplace_listing_duration')->nullable()->after('plan_duration');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('alfa_modules', function (Blueprint $table) {
            $table->dropColumn('marketplace_listing_duration');
        });
    }
};
