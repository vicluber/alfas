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
        Schema::create('revenue_distributions', function (Blueprint $table) {
            $table->id();
            $table->foreignId('invoice_id')->constrained('invoices')->onDelete('cascade');
            $table->foreignId('revenue_distribution_rule_id')->constrained('revenue_distribution_rules')->onDelete('cascade');
            $table->foreignId('receiver_person_id')->nullable()->constrained('people')->onDelete('set null');
            $table->string('receiver_role'); // business, agent, platform, reseller, host
            $table->decimal('percentage', 5, 2); // 0.00 to 100.00 (copied from rule)
            $table->decimal('amount', 10, 2); // Calculated amount based on percentage
            $table->string('status')->default('pending'); // pending, processed, failed
            $table->timestamp('processed_at')->nullable();
            $table->timestamps();

            // Indexes for performance
            $table->index(['invoice_id']);
            $table->index(['receiver_person_id']);
            $table->index(['status']);
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('revenue_distributions');
    }
};
