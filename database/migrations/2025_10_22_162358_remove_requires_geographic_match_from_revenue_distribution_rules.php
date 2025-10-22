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
        Schema::table('revenue_distribution_rules', function (Blueprint $table) {
            $table->dropColumn('requires_geographic_match');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('revenue_distribution_rules', function (Blueprint $table) {
            $table->boolean('requires_geographic_match')->default(false);
        });
    }
};
