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
        Schema::create('invoices', function (Blueprint $table) {
            $table->id();
            
            // Basic invoice info
            $table->decimal('total_price', 10, 2);
            $table->string('invoice_id');
            
            // Parties involved (added in 2025_09_12)
            $table->unsignedBigInteger('buyer_person_id')->nullable();
            $table->unsignedBigInteger('seller_person_id')->nullable();
            $table->enum('invoice_type', [
                'direct_plan_purchase',
                'local_product_purchase', 
                'agency_plan_sale',
                'marketplace_product_purchase',
                'host_plan_invitation',
                'platform_marketplace_sale'
            ])->default('direct_plan_purchase');
            
            // Financial breakdown fields (added in 2025_10_26)
            $table->decimal('total_paid', 10, 2)->nullable()
                  ->comment('Final amount client paid');

            $table->decimal('original_price', 10, 2)->nullable()
                  ->comment('Business original list price');

            $table->decimal('business_discount_rate', 5, 2)->nullable()
                  ->comment('Business discount percentage');

            $table->decimal('business_discount_amount', 10, 2)->nullable()
                  ->comment('Money amount of business discount');

            $table->decimal('business_expected_price', 10, 2)->nullable()
                  ->comment('Price after business discount (what business expects)');

            $table->decimal('platform_markup_rate', 5, 2)->nullable()
                  ->comment('Platform markup percentage on business discount');

            $table->decimal('platform_markup_amount', 10, 2)->nullable()
                  ->comment('Money amount platform adds back');

            $table->decimal('marketplace_discount_rate', 5, 2)->nullable()
                  ->comment('Final effective discount percentage to client');

            $table->decimal('marketplace_discount_amount', 10, 2)->nullable()
                  ->comment('Total discount amount client received');

            $table->decimal('business_net_amount', 10, 2)->nullable()
                  ->comment('Net amount business should receive');

            $table->decimal('platform_fee_amount', 10, 2)->nullable()
                  ->comment('Platform total fee amount');

            // Status & Lifecycle
            $table->enum('status', ['draft', 'pending', 'paid', 'overdue', 'cancelled', 'refunded'])->default('pending')
                  ->comment('Invoice status');

            $table->enum('payment_status', ['pending', 'partial', 'completed', 'failed'])->default('pending')
                  ->comment('Payment status');

            $table->date('issue_date')->nullable()
                  ->comment('Invoice issue date');

            $table->date('due_date')->nullable()
                  ->comment('Payment due date');

            $table->timestamp('paid_at')->nullable()
                  ->comment('When payment was completed');

            $table->timestamp('cancelled_at')->nullable()
                  ->comment('When invoice was cancelled');

            $table->timestamp('refunded_at')->nullable()
                  ->comment('When refund was processed');

            $table->text('refund_reason')->nullable()
                  ->comment('Reason for refund');

            // Business Context
            $table->string('external_reference')->nullable()
                  ->comment('Client PO number, booking reference, etc.');

            $table->text('description')->nullable()
                  ->comment('Invoice description/notes');

            $table->date('service_period_start')->nullable()
                  ->comment('When service/plan starts');

            $table->date('service_period_end')->nullable()
                  ->comment('When service/plan ends');

            $table->unsignedBigInteger('business_id')->nullable()
                  ->comment('Direct reference to business for quick lookups');

            $table->unsignedBigInteger('agency_id')->nullable()
                  ->comment('Direct reference to agency for quick lookups');

            $table->unsignedBigInteger('plan_id')->nullable()
                  ->comment('Direct reference to plan for quick lookups');

            // Tax & Currency
            $table->string('currency', 3)->default('ARS')
                  ->comment('Currency code (USD, ARS, etc.)');

            $table->decimal('subtotal', 10, 2)->nullable()
                  ->comment('Amount before tax');

            $table->decimal('tax_rate', 5, 2)->nullable()
                  ->comment('Tax percentage (e.g., 21.00 for Argentina IVA)');

            $table->decimal('tax_amount', 10, 2)->nullable()
                  ->comment('Calculated tax amount');

            // Location & Compliance
            $table->unsignedBigInteger('billing_city_id')->nullable()
                  ->comment('Billing address city');

            $table->unsignedBigInteger('service_city_id')->nullable()
                  ->comment('Where service is provided');

            $table->boolean('tax_compliant')->default(false)
                  ->comment('Meets tax requirements');

            $table->string('invoice_number')->nullable()
                  ->comment('Sequential legal invoice number');

            $table->enum('fiscal_document_type', ['A', 'B', 'C', 'international'])->nullable()
                  ->comment('Fiscal document type (A, B, C for Argentina)');

            // Communication & Tracking
            $table->timestamp('sent_at')->nullable()
                  ->comment('When invoice was sent to customer');

            $table->timestamp('viewed_at')->nullable()
                  ->comment('When customer viewed invoice');

            $table->integer('reminder_count')->default(0)
                  ->comment('How many reminders sent');

            $table->timestamp('last_reminder_at')->nullable()
                  ->comment('When last reminder was sent');

            $table->boolean('payment_reminder_enabled')->default(true)
                  ->comment('Whether to send payment reminders');

            $table->timestamps();

            // Foreign key constraints - only for tables that exist at this point
            $table->foreign('buyer_person_id')->references('id')->on('people')->onDelete('set null');
            $table->foreign('seller_person_id')->references('id')->on('people')->onDelete('set null');
            $table->foreign('business_id')->references('id')->on('businesses')->onDelete('set null');
            $table->foreign('agency_id')->references('id')->on('agencies')->onDelete('set null');
            $table->foreign('billing_city_id')->references('id')->on('cities')->onDelete('set null');
            $table->foreign('service_city_id')->references('id')->on('cities')->onDelete('set null');
            
            // Note: plan_id foreign key will be added later after plans table is created
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('invoices');
    }
};