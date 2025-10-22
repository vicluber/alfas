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
        Schema::table('revenue_distributions', function (Blueprint $table) {
            $table->timestamp('withdrawn_at')->nullable()->after('processed_at');
            $table->index(['receiver_person_id', 'withdrawn_at']); // For efficient credit queries
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('revenue_distributions', function (Blueprint $table) {
            $table->dropIndex(['receiver_person_id', 'withdrawn_at']);
            $table->dropColumn('withdrawn_at');
        });
    }
};