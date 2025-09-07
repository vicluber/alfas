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
        Schema::table('modulables', function (Blueprint $table) {
            $table->renameColumn('assignable_type', 'modulable_type');
            $table->renameColumn('assignable_id', 'modulable_id');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('modulables', function (Blueprint $table) {
            $table->renameColumn('modulable_type', 'assignable_type');
            $table->renameColumn('modulable_id', 'assignable_id');
        });
    }
};
