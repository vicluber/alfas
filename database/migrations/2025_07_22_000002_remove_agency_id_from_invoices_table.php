<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration {
    public function up(): void
    {
        if (Schema::getConnection()->getDriverName() === 'sqlite') {
            Schema::table('invoices', function (Blueprint $table) {
                if (Schema::hasColumn('invoices', 'agency_id')) {
                    $table->unsignedBigInteger('agency_id')->nullable()->change();
                }
            });
            return;
        }

        Schema::table('invoices', function (Blueprint $table) {
            if (Schema::hasColumn('invoices', 'agency_id')) {
                $table->dropForeign(['agency_id']);
                $table->dropColumn('agency_id');
            }
        });
    }

    public function down(): void
    {
        Schema::table('invoices', function (Blueprint $table) {
            if (!Schema::hasColumn('invoices', 'agency_id')) {
                $table->unsignedBigInteger('agency_id')->nullable();
                $table->foreign('agency_id')->references('id')->on('agencies')->onDelete('cascade');
            }
        });
    }
};
