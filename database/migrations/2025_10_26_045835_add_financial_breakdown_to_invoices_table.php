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
        Schema::table('invoices', function (Blueprint $table) {
            // Financial breakdown fields
            $table->decimal('total_paid', 10, 2)->nullable()->after('total_price')
                  ->comment('Final amount client paid');

            $table->decimal('original_price', 10, 2)->nullable()->after('total_paid')
                  ->comment('Business original list price');

            $table->decimal('business_discount_rate', 5, 2)->nullable()->after('original_price')
                  ->comment('Business discount percentage');

            $table->decimal('business_discount_amount', 10, 2)->nullable()->after('business_discount_rate')
                  ->comment('Money amount of business discount');

            $table->decimal('business_expected_price', 10, 2)->nullable()->after('business_discount_amount')
                  ->comment('Price after business discount (what business expects)');

            $table->decimal('platform_markup_rate', 5, 2)->nullable()->after('business_expected_price')
                  ->comment('Platform markup percentage on business discount');

            $table->decimal('platform_markup_amount', 10, 2)->nullable()->after('platform_markup_rate')
                  ->comment('Money amount platform adds back');

            $table->decimal('marketplace_discount_rate', 5, 2)->nullable()->after('platform_markup_amount')
                  ->comment('Final effective discount percentage to client');

            $table->decimal('marketplace_discount_amount', 10, 2)->nullable()->after('marketplace_discount_rate')
                  ->comment('Total discount amount client received');

            $table->decimal('business_net_amount', 10, 2)->nullable()->after('marketplace_discount_amount')
                  ->comment('Net amount business should receive');

            $table->decimal('platform_fee_amount', 10, 2)->nullable()->after('business_net_amount')
                  ->comment('Platform total fee amount');

            // Status & Lifecycle
            $table->enum('status', ['draft', 'pending', 'paid', 'overdue', 'cancelled', 'refunded'])->default('pending')->after('platform_fee_amount')
                  ->comment('Invoice status');

            $table->enum('payment_status', ['pending', 'partial', 'completed', 'failed'])->default('pending')->after('status')
                  ->comment('Payment status');

            $table->date('issue_date')->nullable()->after('payment_status')
                  ->comment('Invoice issue date');

            $table->date('due_date')->nullable()->after('issue_date')
                  ->comment('Payment due date');

            $table->timestamp('paid_at')->nullable()->after('due_date')
                  ->comment('When payment was completed');

            $table->timestamp('cancelled_at')->nullable()->after('paid_at')
                  ->comment('When invoice was cancelled');

            $table->timestamp('refunded_at')->nullable()->after('cancelled_at')
                  ->comment('When refund was processed');

            $table->text('refund_reason')->nullable()->after('refunded_at')
                  ->comment('Reason for refund');

            // Business Context
            $table->string('external_reference')->nullable()->after('refund_reason')
                  ->comment('Client PO number, booking reference, etc.');

            $table->text('description')->nullable()->after('external_reference')
                  ->comment('Invoice description/notes');

            $table->date('service_period_start')->nullable()->after('description')
                  ->comment('When service/plan starts');

            $table->date('service_period_end')->nullable()->after('service_period_start')
                  ->comment('When service/plan ends');

            $table->unsignedBigInteger('business_id')->nullable()->after('service_period_end')
                  ->comment('Direct reference to business for quick lookups');

            $table->unsignedBigInteger('agency_id')->nullable()->after('business_id')
                  ->comment('Direct reference to agency for quick lookups');

            $table->unsignedBigInteger('plan_id')->nullable()->after('agency_id')
                  ->comment('Direct reference to plan for quick lookups');

            // Tax & Currency
            $table->string('currency', 3)->default('ARS')->after('plan_id')
                  ->comment('Currency code (USD, ARS, etc.)');

            $table->decimal('subtotal', 10, 2)->nullable()->after('currency')
                  ->comment('Amount before tax');

            $table->decimal('tax_rate', 5, 2)->nullable()->after('subtotal')
                  ->comment('Tax percentage (e.g., 21.00 for Argentina IVA)');

            $table->decimal('tax_amount', 10, 2)->nullable()->after('tax_rate')
                  ->comment('Calculated tax amount');

            // Location & Compliance
            $table->unsignedBigInteger('billing_city_id')->nullable()->after('tax_amount')
                  ->comment('Billing address city');

            $table->unsignedBigInteger('service_city_id')->nullable()->after('billing_city_id')
                  ->comment('Where service is provided');

            $table->boolean('tax_compliant')->default(false)->after('service_city_id')
                  ->comment('Meets tax requirements');

            $table->string('invoice_number')->nullable()->after('tax_compliant')
                  ->comment('Sequential legal invoice number');

            $table->enum('fiscal_document_type', ['A', 'B', 'C', 'international'])->nullable()->after('invoice_number')
                  ->comment('Fiscal document type (A, B, C for Argentina)');

            // Communication & Tracking
            $table->timestamp('sent_at')->nullable()->after('fiscal_document_type')
                  ->comment('When invoice was sent to customer');

            $table->timestamp('viewed_at')->nullable()->after('sent_at')
                  ->comment('When customer viewed invoice');

            $table->integer('reminder_count')->default(0)->after('viewed_at')
                  ->comment('How many reminders sent');

            $table->timestamp('last_reminder_at')->nullable()->after('reminder_count')
                  ->comment('When last reminder was sent');

            $table->boolean('payment_reminder_enabled')->default(true)->after('last_reminder_at')
                  ->comment('Whether to send payment reminders');

            // Foreign key constraints
            $table->foreign('business_id')->references('id')->on('businesses')->onDelete('set null');
            $table->foreign('agency_id')->references('id')->on('agencies')->onDelete('set null');
            $table->foreign('plan_id')->references('id')->on('plans')->onDelete('set null');
            $table->foreign('billing_city_id')->references('id')->on('cities')->onDelete('set null');
            $table->foreign('service_city_id')->references('id')->on('cities')->onDelete('set null');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('invoices', function (Blueprint $table) {
            // Drop foreign key constraints first
            $table->dropForeign(['business_id']);
            $table->dropForeign(['agency_id']);
            $table->dropForeign(['plan_id']);
            $table->dropForeign(['billing_city_id']);
            $table->dropForeign(['service_city_id']);

            // Drop all added columns
            $table->dropColumn([
                'total_paid',
                'original_price',
                'business_discount_rate',
                'business_discount_amount',
                'business_expected_price',
                'platform_markup_rate',
                'platform_markup_amount',
                'marketplace_discount_rate',
                'marketplace_discount_amount',
                'business_net_amount',
                'platform_fee_amount',
                'status',
                'payment_status',
                'issue_date',
                'due_date',
                'paid_at',
                'cancelled_at',
                'refunded_at',
                'refund_reason',
                'external_reference',
                'description',
                'service_period_start',
                'service_period_end',
                'business_id',
                'agency_id',
                'plan_id',
                'currency',
                'subtotal',
                'tax_rate',
                'tax_amount',
                'billing_city_id',
                'service_city_id',
                'tax_compliant',
                'invoice_number',
                'fiscal_document_type',
                'sent_at',
                'viewed_at',
                'reminder_count',
                'last_reminder_at',
                'payment_reminder_enabled'
            ]);
        });
    }
};
