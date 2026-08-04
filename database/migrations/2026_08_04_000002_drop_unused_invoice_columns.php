<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * Drops 31 columns from `invoices`, leaving 17. Two groups:
 *
 *  - 26 columns that were NULL on every row in every database dump.
 *  - 5 columns that held the same value on every row and are read nowhere:
 *    `status` (superseded by payment_status), `reminder_count` and
 *    `payment_reminder_enabled` (leftovers of a payment-reminder feature whose
 *    other columns are dropped here too), `tax_compliant` (leftover of the tax
 *    feature dropped here too), and `currency` (always 'ARS' — Alfas is a
 *    single-currency business, and nothing ever wrote this column).
 *
 * None of them is read anywhere. `InvoiceResource` returns 6 fields to the API
 * (id, invoice_id, total_price, plan, mercadopago, timestamps) and none of these
 * columns is among them, so no screen can be affected. The only code that touched
 * them was the ten dead helper methods on the Invoice model, deleted alongside
 * this migration.
 *
 * `status` is dropped rather than repaired. It defaults to 'pending', is set to
 * 'paid' by PlanService for plan purchases only, and is never set at all for
 * product purchases. Nothing reads it, no query filters on it, and the API never
 * sends it. `payment_status` already carries the real state.
 *
 * Also narrows the amount_source CHECK on revenue_distribution_rules. Two of the
 * words it allowed — 'subtotal' and 'tax_amount' — name columns dropped here, and
 * two more — 'business_discount_amount', 'original_price' — are handled by no case
 * in RevenueDistributionRule::getAmountFromInvoice(). No rule uses any of the four.
 * The remaining three are exactly what the admin UI offers and the code handles.
 *
 * down() puts every column back, nullable, and restores the wider CHECK. Data is
 * not restored, and does not need to be: every database here is a development
 * instance rebuilt with migrate:fresh --seed or re-imported from staging.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('invoices', function (Blueprint $table) {
            $table->dropColumn([
                // unused rate columns (the amounts they describe are stored directly)
                'business_discount_rate',
                'platform_markup_rate',
                'marketplace_discount_rate',
                'marketplace_discount_amount',
                'business_net_amount',
                'platform_fee_amount',
                // formal invoicing / tax — no feature writes these
                'issue_date',
                'due_date',
                'invoice_number',
                'fiscal_document_type',
                'subtotal',
                'tax_rate',
                'tax_amount',
                'description',
                'service_period_start',
                'service_period_end',
                // cancellation / refund — no feature exists
                'cancelled_at',
                'refunded_at',
                'refund_reason',
                // payment reminders / delivery tracking — no feature exists
                'sent_at',
                'viewed_at',
                'last_reminder_at',
                'reminder_count',
                'payment_reminder_enabled',
                // duplicated elsewhere: the provider payload lives on mercado_pago_invoices
                'external_reference',
                // never populated; the business is reached through the purchase
                'business_id',
                'billing_city_id',
                'service_city_id',
                // superseded by payment_status
                'status',
                // single-currency business: always 'ARS', written by nobody, read by nobody
                'currency',
                // last survivor of the tax feature dropped above; false on every row
                'tax_compliant',
            ]);
        });

        DB::statement('ALTER TABLE revenue_distribution_rules DROP CONSTRAINT revenue_distribution_rules_amount_source_check');
        DB::statement("ALTER TABLE revenue_distribution_rules ADD CONSTRAINT revenue_distribution_rules_amount_source_check
            CHECK (amount_source IN ('total_paid', 'business_expected_price', 'platform_markup_amount'))");
    }

    public function down(): void
    {
        DB::statement('ALTER TABLE revenue_distribution_rules DROP CONSTRAINT revenue_distribution_rules_amount_source_check');
        DB::statement("ALTER TABLE revenue_distribution_rules ADD CONSTRAINT revenue_distribution_rules_amount_source_check
            CHECK (amount_source IN ('total_paid', 'business_expected_price', 'platform_markup_amount',
                                     'subtotal', 'tax_amount', 'business_discount_amount', 'original_price'))");

        Schema::table('invoices', function (Blueprint $table) {
            $table->decimal('business_discount_rate', 5, 2)->nullable();
            $table->decimal('platform_markup_rate', 5, 2)->nullable();
            $table->decimal('marketplace_discount_rate', 5, 2)->nullable();
            $table->decimal('marketplace_discount_amount', 10, 2)->nullable();
            $table->decimal('business_net_amount', 10, 2)->nullable();
            $table->decimal('platform_fee_amount', 10, 2)->nullable();
            $table->date('issue_date')->nullable();
            $table->date('due_date')->nullable();
            $table->string('invoice_number')->nullable();
            $table->string('fiscal_document_type')->nullable();
            $table->decimal('subtotal', 10, 2)->nullable();
            $table->decimal('tax_rate', 5, 2)->nullable();
            $table->decimal('tax_amount', 10, 2)->nullable();
            $table->text('description')->nullable();
            $table->date('service_period_start')->nullable();
            $table->date('service_period_end')->nullable();
            $table->timestamp('cancelled_at')->nullable();
            $table->timestamp('refunded_at')->nullable();
            $table->text('refund_reason')->nullable();
            $table->timestamp('sent_at')->nullable();
            $table->timestamp('viewed_at')->nullable();
            $table->timestamp('last_reminder_at')->nullable();
            $table->integer('reminder_count')->default(0);
            $table->boolean('payment_reminder_enabled')->default(true);
            $table->string('external_reference')->nullable();
            $table->foreignId('business_id')->nullable()->constrained('businesses');
            $table->foreignId('billing_city_id')->nullable()->constrained('cities');
            $table->foreignId('service_city_id')->nullable()->constrained('cities');
            $table->string('status')->default('pending');
            $table->string('currency', 3)->default('ARS');
            $table->boolean('tax_compliant')->default(false);
        });

        DB::statement("ALTER TABLE invoices ADD CONSTRAINT invoices_status_check
            CHECK (status IN ('draft', 'pending', 'paid', 'overdue', 'cancelled', 'refunded'))");
        DB::statement("ALTER TABLE invoices ADD CONSTRAINT invoices_fiscal_document_type_check
            CHECK (fiscal_document_type IN ('A', 'B', 'C', 'international'))");
    }
};
