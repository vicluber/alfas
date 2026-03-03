<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('market_products', function (Blueprint $table) {
            $table->foreignId('plan_id')->nullable()->constrained('plans')->nullOnDelete()->after('user_id');
        });

        DB::statement('ALTER TABLE invoices DROP CONSTRAINT IF EXISTS invoices_invoice_type_check');
        DB::statement("
            ALTER TABLE invoices ADD CONSTRAINT invoices_invoice_type_check
            CHECK (invoice_type IN (
                'direct_plan_purchase',
                'local_product_purchase',
                'agency_plan_sale',
                'host_plan_sale',
                'marketplace_product_purchase',
                'platform_marketplace_sale'
            ))
        ");
    }

    public function down(): void
    {
        Schema::table('market_products', function (Blueprint $table) {
            $table->dropConstrainedForeignId('plan_id');
        });

        DB::statement('ALTER TABLE invoices DROP CONSTRAINT IF EXISTS invoices_invoice_type_check');
        DB::statement("
            ALTER TABLE invoices ADD CONSTRAINT invoices_invoice_type_check
            CHECK (invoice_type IN (
                'direct_plan_purchase',
                'local_product_purchase',
                'agency_plan_sale',
                'host_plan_invitation',
                'marketplace_product_purchase',
                'platform_marketplace_sale'
            ))
        ");
    }
};
