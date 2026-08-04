<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Drops the `modulables` polymorphic pivot (AlfaModule <-> State/City/Neighborhood).
 *
 * The table has never held a row: it is empty in every database dump and its
 * identity sequence has never been called. It was created as
 * `alfa_zone_assignments` and renamed twice before being abandoned. The feature
 * that wrote to it (ModuleAssignmentController) and the six model relationships
 * that read it have been removed alongside this migration.
 *
 * down() recreates the structure exactly, so this is reversible.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::dropIfExists('modulables');
    }

    public function down(): void
    {
        Schema::create('modulables', function (Blueprint $table) {
            $table->id();
            $table->foreignId('alfa_module_id')->constrained('alfa_modules')->cascadeOnDelete();
            $table->string('modulable_type');
            $table->unsignedBigInteger('modulable_id');
            $table->timestamps();

            $table->unique(['alfa_module_id', 'modulable_id', 'modulable_type'], 'modulables_unique');
        });
    }
};
