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
        Schema::table('people', function (Blueprint $table) {
            $table->string('tax_id', 20)->nullable()->after('mp_alias'); // CUIL/CUIT
            $table->string('cbu_cvu', 22)->nullable()->after('tax_id'); // CBU/CVU (22 digits)
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('people', function (Blueprint $table) {
            $table->dropColumn(['tax_id', 'cbu_cvu']);
        });
    }
};
