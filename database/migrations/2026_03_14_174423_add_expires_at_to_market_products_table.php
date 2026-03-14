<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::statement('ALTER TABLE market_products DROP CONSTRAINT market_products_status_check');
        DB::statement("ALTER TABLE market_products ADD CONSTRAINT market_products_status_check CHECK (status::text = ANY (ARRAY['available'::text, 'sold'::text, 'expired'::text]))");

        Schema::table('market_products', function (Blueprint $table) {
            $table->timestamp('expires_at')->nullable()->after('plan_id');
        });
    }

    public function down(): void
    {
        Schema::table('market_products', function (Blueprint $table) {
            $table->dropColumn('expires_at');
        });

        DB::statement('ALTER TABLE market_products DROP CONSTRAINT market_products_status_check');
        DB::statement("ALTER TABLE market_products ADD CONSTRAINT market_products_status_check CHECK (status::text = ANY (ARRAY['available'::text, 'sold'::text]))");
    }
};
