<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('invoices', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('agency_id');
            $table->unsignedBigInteger('file_id')->nullable()->unique();
            $table->decimal('total_price', 10, 2);
            $table->string('invoice_id');
            $table->timestamps();

            $table->foreign('agency_id')->references('id')->on('agencies')->onDelete('cascade');
            // file_id foreign key added after files table creation
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('invoices');
    }
};
