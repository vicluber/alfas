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
        Schema::table('plans', function (Blueprint $table) {
            $table->timestamp('starting_at')->nullable();
            $table->timestamp('ending_at')->nullable();
        });

        DB::statement("
            UPDATE plans
            SET starting_at = starting_date::timestamp,
                ending_at = (ending_date::timestamp + INTERVAL '1 day' - INTERVAL '1 second')
            WHERE starting_at IS NULL OR ending_at IS NULL
        ");
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('plans', function (Blueprint $table) {
            $table->dropColumn(['starting_at', 'ending_at']);
        });
    }
};
