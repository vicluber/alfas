<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('neighborhoods', function (Blueprint $table) {
            $table->foreignId('alfa_zone_id')->nullable()->after('city_id')
                ->constrained('alfa_zones')
                ->nullOnDelete();
        });
    }

    public function down(): void
    {
        Schema::table('neighborhoods', function (Blueprint $table) {
            $table->dropForeign(['alfa_zone_id']);
            $table->dropColumn('alfa_zone_id');
        });
    }
};
