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
        Schema::table('mercado_pago_invoices', function (Blueprint $table) {
            $table->text('external_reference')->change();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('mercado_pago_invoices', function (Blueprint $table) {
            $table->string('external_reference', 255)->change();
        });
    }
};
