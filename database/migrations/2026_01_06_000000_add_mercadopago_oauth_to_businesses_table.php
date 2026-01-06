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
        Schema::table('businesses', function (Blueprint $table) {
            // MercadoPago OAuth credentials
            $table->text('mp_access_token')->nullable()->after('alfa_module_id');
            $table->text('mp_refresh_token')->nullable()->after('mp_access_token');
            $table->string('mp_user_id')->nullable()->after('mp_refresh_token');
            $table->string('mp_public_key')->nullable()->after('mp_user_id');
            $table->timestamp('mp_token_expires_at')->nullable()->after('mp_public_key');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('businesses', function (Blueprint $table) {
            $table->dropColumn([
                'mp_access_token',
                'mp_refresh_token',
                'mp_user_id',
                'mp_public_key',
                'mp_token_expires_at',
            ]);
        });
    }
};
