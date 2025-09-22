<?php

namespace App\Services;

use App\Models\Invoice;
use App\Models\RevenueDistributionRule;
use App\Models\RevenueDistribution;
use App\Models\Person;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;

class RevenueDistributionService
{
    public function distributeRevenue(Invoice $invoice)
    {
        try {
            DB::beginTransaction();

            // Get the alfa_module_id from the associated entity
            $alfaModuleId = $this->getAlfaModuleFromInvoice($invoice);

            // Get distribution rules
            $rules = RevenueDistributionRule::getRulesFor($invoice->invoice_type, $alfaModuleId);

            if ($rules->isEmpty()) {
                Log::warning("No revenue distribution rules found for invoice type: {$invoice->invoice_type}, module: {$alfaModuleId}");
                return false;
            }

            // Validate that percentages sum to 100
            $totalPercentage = $rules->sum('percentage');
            if ($totalPercentage != 100) {
                Log::error("Revenue distribution rules percentages don't sum to 100% for invoice {$invoice->id}. Total: {$totalPercentage}%");
                return false;
            }

            // Create revenue distributions
            foreach ($rules as $rule) {
                $amount = ($invoice->total_price * $rule->percentage) / 100;
                $receiverPersonId = $this->getReceiverPersonId($invoice, $rule->receiver_role);

                RevenueDistribution::create([
                    'invoice_id' => $invoice->id,
                    'revenue_distribution_rule_id' => $rule->id,
                    'receiver_person_id' => $receiverPersonId,
                    'receiver_role' => $rule->receiver_role,
                    'percentage' => $rule->percentage,
                    'amount' => $amount,
                    'status' => 'pending',
                ]);
            }

            DB::commit();
            Log::info("Revenue distribution created for invoice {$invoice->id}");
            return true;

        } catch (\Exception $e) {
            DB::rollBack();
            Log::error("Failed to distribute revenue for invoice {$invoice->id}: " . $e->getMessage());
            return false;
        }
    }

    /**
     * Get alfa_module_id from the invoice's associated entity
     */
    private function getAlfaModuleFromInvoice(Invoice $invoice)
    {
        // Check if invoice has a plan
        if ($invoice->plan) {
            return $invoice->plan->alfa_module_id;
        }

        // Check if invoice has purchases, get from first product
        $purchase = $invoice->purchases()->with('product')->first();
        if ($purchase && $purchase->product) {
            return $purchase->product->alfa_module_id;
        }

        // For direct plan purchases, check buyer's alfa_module
        if ($invoice->buyer && $invoice->buyer->user) {
            return $invoice->buyer->user->alfa_module_id;
        }

        return null; // Will fallback to global defaults
    }

    /**
     * Determine the receiver person based on role and invoice context
     */
    private function getReceiverPersonId(Invoice $invoice, string $receiverRole)
    {
        switch ($receiverRole) {
            case 'platform':
                // Platform gets Person ID 1 (Alfas company person)
                return 1;

            case 'business':
                // For product purchases, the business owner
                $purchase = $invoice->purchases()->with('product.business.people')->first();
                if ($purchase && $purchase->product && $purchase->product->business) {
                    // Get first person associated with the business (business owner)
                    $businessPerson = $purchase->product->business->people()->first();
                    return $businessPerson ? $businessPerson->id : null;
                }
                return null;

            case 'agent':
                // For agency sales, the seller person
                return $invoice->seller_person_id;

            case 'reseller':
                // For marketplace sales, the original product owner
                // This would need marketplace product logic
                return $invoice->seller_person_id;

            case 'host':
                // For accommodation partnerships
                // This would need agreement/host logic
                return null;

            default:
                return null;
        }
    }

    /**
     * Process pending distributions (placeholder for future payment processing)
     */
    public function processPendingDistributions()
    {
        $pendingDistributions = RevenueDistribution::pending()->get();

        foreach ($pendingDistributions as $distribution) {
            try {
                // Here you would integrate with payment processing
                // For now, we just mark as processed
                $this->processDistribution($distribution);
            } catch (\Exception $e) {
                Log::error("Failed to process distribution {$distribution->id}: " . $e->getMessage());
                $distribution->markAsFailed();
            }
        }
    }

    /**
     * Process a single distribution (placeholder for payment logic)
     */
    private function processDistribution(RevenueDistribution $distribution)
    {
        // Placeholder for actual payment processing logic
        // This could integrate with:
        // - MercadoPago transfers
        // - Bank transfers
        // - Wallet credits
        // - Etc.

        Log::info("Processing distribution {$distribution->id}: {$distribution->amount} to person {$distribution->receiver_person_id} for role {$distribution->receiver_role}");

        // For now, just mark as processed
        $distribution->markAsProcessed();
    }

    /**
     * Get revenue distribution summary for an invoice
     */
    public function getDistributionSummary(Invoice $invoice)
    {
        $distributions = $invoice->revenueDistributions()->with('receiverPerson', 'rule')->get();

        return [
            'total_amount' => $invoice->total_price,
            'distributions' => $distributions->map(function ($distribution) {
                return [
                    'role' => $distribution->receiver_role,
                    'percentage' => $distribution->percentage,
                    'amount' => $distribution->amount,
                    'receiver' => $distribution->receiverPerson ? 
                        $distribution->receiverPerson->first_name . ' ' . $distribution->receiverPerson->last_name : 
                        'Platform',
                    'status' => $distribution->status,
                ];
            }),
            'total_distributed' => $distributions->sum('amount'),
        ];
    }
}