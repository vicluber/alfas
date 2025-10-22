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
        Schema::table('invoices', function (Blueprint $table) {
            $table->unsignedBigInteger('buyer_person_id')->nullable()->after('invoice_id');
            $table->unsignedBigInteger('seller_person_id')->nullable()->after('buyer_person_id');
            $table->enum('invoice_type', ['direct_plan_purchase', 'local_product_purchase', 'agency_plan_sale', 'marketplace_product_purchase', 'host_plan_invitation'])->default('direct_plan_purchase')->after('seller_person_id');
            
            $table->foreign('buyer_person_id')->references('id')->on('people')->onDelete('set null');
            $table->foreign('seller_person_id')->references('id')->on('people')->onDelete('set null');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('invoices', function (Blueprint $table) {
            $table->dropForeign(['buyer_person_id']);
            $table->dropForeign(['seller_person_id']);
            $table->dropColumn(['buyer_person_id', 'seller_person_id', 'invoice_type']);
        });
    }
};
