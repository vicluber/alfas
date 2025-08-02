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
        Schema::create('plans', function (Blueprint $table) {
            $table->id();
            // The invited user's email acts as the identifier for the relation
            // and can exist even if the user record does not.
            $table->string('user_email');
            $table->unsignedBigInteger('invoice_id')->nullable();
            $table->unsignedBigInteger('file_id')->nullable()->unique();
            $table->unsignedBigInteger('city_id')->nullable();
            $table->string('token', 64)->unique();
            $table->boolean('active')->default(false);
            $table->date('starting_date');
            $table->date('ending_date');
            $table->timestamps();

            // Keep invoice and city relations. No foreign key for user_email
            // since the referenced user may not exist yet.
            $table->foreign('invoice_id')->references('id')->on('invoices')->onDelete('cascade');
            $table->foreign('file_id')->references('id')->on('files')->onDelete('cascade');
            $table->foreign('city_id')->references('id')->on('cities')->onDelete('cascade');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('plans');
    }
};
