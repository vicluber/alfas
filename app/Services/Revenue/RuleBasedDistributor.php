<?php

namespace App\Services\Revenue;

use App\Models\Invoice;
use App\Models\RevenueDistribution;
use App\Models\RevenueDistributionRule;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;

/**
 * Distributes revenue for any invoice by reading distribution rules from the database.
 *
 * Rules drive everything: who gets paid, by what location context, at what percentage.
 * No receiver resolution logic lives here — that belongs in ReceiverResolver.
 * Adding or changing a rule in the database changes behaviour without touching code.
 *
 * To activate: replace the RevenueDistributionService call in PaymentProcessingService
 * and the plan services with this class once all invoice types have been verified.
 */
class RuleBasedDistributor
{
    public function __construct(
        private readonly ReceiverResolver $resolver,
    ) {}

    public function distribute(Invoice $invoice): bool
    {
        try {
            DB::beginTransaction();

            if ($invoice->invoice_type === 'local_product_purchase') {
                $this->distributeLocalProductPurchase($invoice);
                DB::commit();
                return true;
            }

            if ($invoice->invoice_type === 'admin_invitation_marketplace_product_purchase') {
                $this->distributeAdminInvitationMarketplacePurchase($invoice);
                DB::commit();
                return true;
            }

            $context = InvoiceContext::fromInvoice($invoice);
            $rules   = $this->loadRules($invoice->invoice_type, $context->alfaModuleId);

            foreach ($rules as $amountSource => $rulesForSource) {
                $baseAmount = $this->getBaseAmount($invoice, $amountSource);

                if ($baseAmount <= 0) {
                    Log::info("[RuleBasedDistributor] Skipping amount_source '{$amountSource}' for invoice {$invoice->id} — amount is {$baseAmount}");
                    continue;
                }

                $this->validatePercentages($rulesForSource, $amountSource, $invoice->id);
                $this->applyRules($invoice, $context, $rulesForSource, $baseAmount);
            }

            DB::commit();
            return true;

        } catch (\Exception $e) {
            DB::rollBack();
            Log::error("[RuleBasedDistributor] Failed for invoice {$invoice->id} ({$invoice->invoice_type}): " . $e->getMessage());
            return false;
        }
    }

    // -------------------------------------------------------------------------

    private function applyRules(Invoice $invoice, InvoiceContext $context, Collection $rules, float $baseAmount): void
    {
        foreach ($rules as $rule) {
            $personIds = $this->resolver->resolve($rule, $context);

            if (empty($personIds)) {
                // No stakeholders found in the location — redirect to platform and log
                Log::warning(
                    "[RuleBasedDistributor] No {$rule->receiver_role} found for rule {$rule->id} on invoice {$invoice->id}" .
                    " — {$rule->percentage}% redirected to platform"
                );
                $this->record($invoice, $rule, $context->platformPersonId, $rule->percentage, $baseAmount);
                continue;
            }

            // Multiple receivers (geographic split): divide percentage equally
            $splitPercentage = $rule->percentage / count($personIds);
            foreach ($personIds as $personId) {
                $this->record($invoice, $rule, $personId, $splitPercentage, $baseAmount);
            }
        }
    }

    private function distributeLocalProductPurchase(Invoice $invoice): void
    {
        // Business receives 100% — money already routed directly to business via MercadoPago OAuth.
        // No distribution rules apply; record is created immediately as 'processed'.
        if (!$invoice->seller_person_id) {
            throw new \Exception("Missing seller_person_id for local_product_purchase on invoice {$invoice->id}");
        }

        RevenueDistribution::create([
            'invoice_id'                   => $invoice->id,
            'revenue_distribution_rule_id' => null,
            'receiver_person_id'           => $invoice->seller_person_id,
            'receiver_role'                => 'business',
            'percentage'                   => 100.00,
            'amount'                       => $invoice->total_paid ?? $invoice->total_price,
            'status'                       => 'processed',
            'processed_at'                 => now(),
        ]);
    }

    private function distributeAdminInvitationMarketplacePurchase(Invoice $invoice): void
    {
        $context = InvoiceContext::fromInvoice($invoice);
        $amount  = (float) ($invoice->platform_markup_amount ?? 0);

        RevenueDistribution::create([
            'invoice_id'                   => $invoice->id,
            'revenue_distribution_rule_id' => null,
            'receiver_person_id'           => $context->platformPersonId,
            'receiver_role'                => 'platform',
            'percentage'                   => 100.00,
            'amount'                       => $amount,
            'status'                       => 'pending',
        ]);

        Log::info("[RuleBasedDistributor] Admin invitation marketplace sale — 100% markup to platform for invoice {$invoice->id}");
    }

    private function record(
        Invoice $invoice,
        RevenueDistributionRule $rule,
        int $personId,
        float $percentage,
        float $baseAmount,
    ): void {
        RevenueDistribution::create([
            'invoice_id'                   => $invoice->id,
            'revenue_distribution_rule_id' => $rule->id,
            'receiver_person_id'           => $personId,
            'receiver_role'                => $rule->receiver_role,
            'percentage'                   => $percentage,
            'amount'                       => round(($baseAmount * $percentage) / 100, 2),
            'status'                       => 'pending',
        ]);
    }

    // -------------------------------------------------------------------------

    private function loadRules(string $invoiceType, ?int $alfaModuleId): Collection
    {
        $rules = RevenueDistributionRule::where('invoice_type', $invoiceType)
            ->where(function ($q) use ($alfaModuleId) {
                $q->where('alfa_module_id', $alfaModuleId)
                  ->orWhereNull('alfa_module_id');
            })
            ->get();

        if ($rules->isEmpty()) {
            throw new \Exception("No distribution rules found for invoice type '{$invoiceType}', module '{$alfaModuleId}'");
        }

        return $rules->groupBy('amount_source');
    }

    private function validatePercentages(Collection $rules, string $amountSource, int $invoiceId): void
    {
        $total = $rules->sum('percentage');
        if (abs($total - 100) > 0.01) {
            throw new \Exception(
                "Rules for amount_source '{$amountSource}' sum to {$total}% instead of 100% for invoice {$invoiceId}"
            );
        }
    }

    private function getBaseAmount(Invoice $invoice, string $amountSource): float
    {
        return (float) match ($amountSource) {
            'total_paid'              => $invoice->total_paid ?? $invoice->total_price,
            'business_expected_price' => $invoice->business_expected_price,
            'platform_markup_amount'  => $invoice->platform_markup_amount,
            default                   => throw new \Exception("Unknown amount_source '{$amountSource}' for invoice {$invoice->id}"),
        };
    }
}
