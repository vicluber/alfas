<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration {
    public function up(): void
    {
        Schema::create('mercado_pago_invoices', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('invoice_id');
            $table->string('payment_id');
            $table->string('status')->nullable();
            $table->string('status_detail')->nullable();
            $table->string('payment_type_id')->nullable();
            $table->string('payment_method_id')->nullable();
            $table->string('preference_id')->nullable();
            $table->string('external_reference')->nullable();
            $table->timestamps();

            $table->foreign('invoice_id')->references('id')->on('invoices')->onDelete('cascade');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('mercado_pago_invoices');
    }
};
