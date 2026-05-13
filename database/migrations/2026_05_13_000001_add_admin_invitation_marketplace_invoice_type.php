<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::statement('ALTER TABLE invoices DROP CONSTRAINT IF EXISTS invoices_invoice_type_check');
        DB::statement("
            ALTER TABLE invoices ADD CONSTRAINT invoices_invoice_type_check
            CHECK (invoice_type IN (
                'direct_plan_purchase',
                'local_product_purchase',
                'agency_plan_sale',
                'host_plan_sale',
                'marketplace_product_purchase',
                'platform_marketplace_sale',
                'host_marketplace_product_purchase',
                'admin_invitation_marketplace_product_purchase'
            ))
        ");
    }

    public function down(): void
    {
        DB::statement('ALTER TABLE invoices DROP CONSTRAINT IF EXISTS invoices_invoice_type_check');
        DB::statement("
            ALTER TABLE invoices ADD CONSTRAINT invoices_invoice_type_check
            CHECK (invoice_type IN (
                'direct_plan_purchase',
                'local_product_purchase',
                'agency_plan_sale',
                'host_plan_sale',
                'marketplace_product_purchase',
                'platform_marketplace_sale',
                'host_marketplace_product_purchase'
            ))
        ");
    }
};
