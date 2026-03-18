<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('alfa_modules', function (Blueprint $table) {
            $table->unsignedInteger('purchase_redemption_days')->default(2)->after('marketplace_listing_duration');
        });
    }

    public function down(): void
    {
        Schema::table('alfa_modules', function (Blueprint $table) {
            $table->dropColumn('purchase_redemption_days');
        });
    }
};
