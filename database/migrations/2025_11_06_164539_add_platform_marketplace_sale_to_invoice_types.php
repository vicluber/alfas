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
        // Add platform_marketplace_sale to invoice_type enum
        DB::statement("ALTER TABLE invoices MODIFY COLUMN invoice_type ENUM(
            'direct_plan_purchase',
            'local_product_purchase', 
            'agency_plan_sale',
            'marketplace_product_purchase',
            'host_plan_invitation',
            'platform_marketplace_sale'
        ) NOT NULL DEFAULT 'direct_plan_purchase'");
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        // Remove platform_marketplace_sale from invoice_type enum
        DB::statement("ALTER TABLE invoices MODIFY COLUMN invoice_type ENUM(
            'direct_plan_purchase',
            'local_product_purchase', 
            'agency_plan_sale',
            'marketplace_product_purchase',
            'host_plan_invitation'
        ) NOT NULL DEFAULT 'direct_plan_purchase'");
    }
};
