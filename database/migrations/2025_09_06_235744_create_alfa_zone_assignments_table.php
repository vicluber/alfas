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
        Schema::create('alfa_zone_assignments', function (Blueprint $table) {
            $table->id();
            $table->foreignId('alfa_module_id')->constrained('alfa_modules')->onDelete('cascade');
            $table->morphs('assignable'); // creates assignable_id and assignable_type
            $table->timestamps();
            
            $table->unique(['alfa_module_id', 'assignable_id', 'assignable_type'], 'alfa_zone_unique');
            $table->index(['alfa_module_id', 'assignable_type']);
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('alfa_zone_assignments');
    }
};
