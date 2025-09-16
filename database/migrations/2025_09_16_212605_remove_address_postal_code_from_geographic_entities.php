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
        Schema::table('people', function (Blueprint $table) {
            $table->dropColumn(['address', 'postal_code']);
        });

        Schema::table('agencies', function (Blueprint $table) {
            $table->dropColumn(['address', 'postal_code']);
        });

        Schema::table('businesses', function (Blueprint $table) {
            $table->dropColumn(['address', 'postal_code']);
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('people', function (Blueprint $table) {
            $table->string('address')->nullable();
            $table->string('postal_code')->nullable();
        });

        Schema::table('agencies', function (Blueprint $table) {
            $table->string('address')->nullable();
            $table->string('postal_code')->nullable();
        });

        Schema::table('businesses', function (Blueprint $table) {
            $table->string('address')->nullable();
            $table->string('postal_code')->nullable();
        });
    }
};
