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
        Schema::create('revenue_distribution_rules', function (Blueprint $table) {
            $table->id();
            $table->string('invoice_type'); // plan_purchase, product_purchase, marketplace_sale, agency_sale
            $table->foreignId('alfa_module_id')->nullable()->constrained('alfa_modules')->onDelete('cascade');
            $table->string('receiver_role'); // business, agent, platform, reseller, host
            $table->decimal('percentage', 5, 2); // 0.00 to 100.00
            $table->boolean('is_global_default')->default(false); // true when alfa_module_id is null
            $table->timestamps();

            // Ensure unique combinations
            $table->unique(['invoice_type', 'alfa_module_id', 'receiver_role'], 'unique_rule_combination');
            
            // Index for fast lookups
            $table->index(['invoice_type', 'alfa_module_id']);
            $table->index(['invoice_type', 'is_global_default']);
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('revenue_distribution_rules');
    }
};
