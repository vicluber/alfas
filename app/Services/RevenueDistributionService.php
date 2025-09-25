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

            // For direct plan purchases, use geographic distribution
            if ($invoice->invoice_type === 'plan_purchase' && $this->isDirectPlanPurchase($invoice)) {
                $success = $this->distributeGeographicRevenue($invoice, $alfaModuleId);
            } else {
                // Use standard distribution for other invoice types
                $success = $this->distributeStandardRevenue($invoice, $alfaModuleId);
            }

            if ($success) {
                DB::commit();
                Log::info("Revenue distribution created for invoice {$invoice->id}");
                return true;
            } else {
                DB::rollBack();
                return false;
            }

        } catch (\Exception $e) {
            DB::rollBack();
            Log::error("Failed to distribute revenue for invoice {$invoice->id}: " . $e->getMessage());
            return false;
        }
    }

    /**
     * Distribute revenue geographically for direct plan purchases
     */
    private function distributeGeographicRevenue(Invoice $invoice, $alfaModuleId)
    {
        $clientLocation = $this->getClientLocation($invoice);
        $planLocation = $this->getPlanLocation($invoice);

        if (!$clientLocation || !$planLocation) {
            Log::warning("Cannot determine client or plan location for geographic distribution - invoice {$invoice->id}");
            return $this->distributeStandardRevenue($invoice, $alfaModuleId);
        }

        // Get all geographic rules (client_location + plan_location + null context)
        $allRules = RevenueDistributionRule::getGeographicRulesFor($invoice->invoice_type, $alfaModuleId);

        if ($allRules->isEmpty()) {
            Log::warning("No geographic distribution rules found for invoice type: {$invoice->invoice_type}, module: {$alfaModuleId}");
            return $this->distributeStandardRevenue($invoice, $alfaModuleId);
        }

        // Validate that percentages sum to 100
        $totalPercentage = $allRules->sum('percentage');
        
        if ($totalPercentage != 100) {
            Log::warning("Geographic revenue distribution rules don't sum to 100% for invoice {$invoice->id}. Total: {$totalPercentage}%");
            return $this->distributeStandardRevenue($invoice, $alfaModuleId);
        }

        // Create revenue distributions
        $distributionsCreated = 0;
        foreach ($allRules as $rule) {
            $amount = ($invoice->total_price * $rule->percentage) / 100;
            $receiverPersonId = $this->getGeographicReceiverPersonId($invoice, $rule, $clientLocation, $planLocation);

            if ($receiverPersonId) {
                RevenueDistribution::create([
                    'invoice_id' => $invoice->id,
                    'revenue_distribution_rule_id' => $rule->id,
                    'receiver_person_id' => $receiverPersonId,
                    'receiver_role' => $rule->receiver_role,
                    'percentage' => $rule->percentage,
                    'amount' => $amount,
                    'status' => 'pending',
                ]);
                $distributionsCreated++;
            }
        }

        return $distributionsCreated > 0;
    }

    /**
     * Distribute revenue using standard rules (non-geographic)
     */
    private function distributeStandardRevenue(Invoice $invoice, $alfaModuleId)
    {
        $rules = RevenueDistributionRule::getRulesFor($invoice->invoice_type, $alfaModuleId);

        if ($rules->isEmpty()) {
            Log::warning("No revenue distribution rules found for invoice type: {$invoice->invoice_type}, module: {$alfaModuleId}");
            return $this->createFallbackDistribution($invoice);
        }

        // Validate that percentages sum to 100
        $totalPercentage = $rules->sum('percentage');
        
        if ($totalPercentage != 100) {
            Log::error("Revenue distribution rules percentages don't sum to 100% for invoice {$invoice->id}. Total: {$totalPercentage}%");
            return $this->createFallbackDistribution($invoice);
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

        return true;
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
     * Check if this is a direct plan purchase (buyer and seller are different or no seller)
     */
    private function isDirectPlanPurchase(Invoice $invoice)
    {
        // Direct purchase means user bought directly from platform (not through agency)
        return $invoice->buyer_person_id !== $invoice->seller_person_id || 
               $invoice->seller_person_id === 1; // Platform person ID
    }

    /**
     * Get client's geographic location (where they live)
     */
    private function getClientLocation(Invoice $invoice)
    {
        if (!$invoice->buyer || !$invoice->buyer->city_id) {
            return null;
        }

        return [
            'city_id' => $invoice->buyer->city_id,
            'state_id' => $invoice->buyer->city->state_id ?? null,
            'country_id' => $invoice->buyer->city->state->country_id ?? null,
        ];
    }

    /**
     * Get plan's target location (where plan will be used)
     */
    private function getPlanLocation(Invoice $invoice)
    {
        if (!$invoice->plan || !$invoice->plan->city_id) {
            return null;
        }

        return [
            'city_id' => $invoice->plan->city_id,
            'state_id' => $invoice->plan->city->state_id ?? null,
            'country_id' => $invoice->plan->city->state->country_id ?? null,
        ];
    }

    /**
     * Get receiver person ID based on geographic context
     */
    private function getGeographicReceiverPersonId(Invoice $invoice, $rule, $clientLocation, $planLocation)
    {
        switch ($rule->receiver_role) {
            case 'platform':
                return 1; // Alfas platform

            case 'agent':
                // Find agencies in the appropriate location
                if ($rule->location_context === 'client_location') {
                    return $this->findAgencyInLocation($clientLocation, $rule->geographic_scope);
                } elseif ($rule->location_context === 'plan_location') {
                    return $this->findAgencyInLocation($planLocation, $rule->geographic_scope);
                }
                return null;

            case 'business':
                // Find businesses in the plan location (where services are provided)
                if ($rule->location_context === 'plan_location') {
                    return $this->findBusinessInLocation($planLocation, $rule->geographic_scope, $invoice);
                }
                return null;

            case 'marketplace_agent':
                // Special case for marketplace sales - agencies get revenue from expired discounts
                if ($rule->location_context === 'client_location') {
                    return $this->findAgencyInLocation($clientLocation, $rule->geographic_scope);
                }
                return null;

            default:
                return null;
        }
    }

    /**
     * Find agency person in specified location
     */
    private function findAgencyInLocation($location, $geographicScope)
    {
        if (!$location) return null;

        $query = DB::table('people')
            ->join('agencies', 'people.agency_id', '=', 'agencies.id')
            ->where('people.agency_id', '>', 0); // Has agency association

        switch ($geographicScope) {
            case 'city':
                $query->where('agencies.city_id', $location['city_id']);
                break;
            case 'state':
                $query->where('agencies.state_id', $location['state_id']);
                break;
            case 'country':
                $query->where('agencies.country_id', $location['country_id']);
                break;
        }

        // Get first available agency person (could be enhanced with load balancing)
        $result = $query->select('people.id')->first();
        return $result ? $result->id : null;
    }

    /**
     * Find business person in specified location
     */
    private function findBusinessInLocation($location, $geographicScope, $invoice)
    {
        if (!$location) return null;

        $query = DB::table('people')
            ->join('businesses', 'people.business_id', '=', 'businesses.id')
            ->where('people.business_id', '>', 0); // Has business association

        switch ($geographicScope) {
            case 'city':
                $query->where('businesses.city_id', $location['city_id']);
                break;
            case 'state':
                $query->where('businesses.state_id', $location['state_id']);
                break;
            case 'country':
                $query->where('businesses.country_id', $location['country_id']);
                break;
        }

        // Get first available business person (could be enhanced with relevance scoring)
        $result = $query->select('people.id')->first();
        return $result ? $result->id : null;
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

            case 'marketplace_agent':
                // For marketplace sales of expired discounts - agencies get revenue
                // Find agencies in client's location
                $clientLocation = $this->getClientLocation($invoice);
                return $this->findAgencyInLocation($clientLocation, 'city');

            case 'host':
                // For accommodation partnerships
                // This would need agreement/host logic
                return null;

            default:
                return null;
        }
    }

    /**
     * Create emergency fallback distribution (100% to platform)
     */
    private function createFallbackDistribution(Invoice $invoice)
    {
        // Find any existing platform rule to use as the rule_id, or create with rule ID 15
        $platformRule = RevenueDistributionRule::where('invoice_type', 'plan_purchase')
            ->where('receiver_role', 'platform')
            ->first();
            
        $ruleId = $platformRule ? $platformRule->id : 15; // Use existing rule or fallback to rule 15
        
        // Create 100% platform distribution as emergency fallback
        RevenueDistribution::create([
            'invoice_id' => $invoice->id,
            'revenue_distribution_rule_id' => $ruleId,
            'receiver_person_id' => 1, // Platform (Alfas person ID 1)
            'receiver_role' => 'platform',
            'percentage' => 100.00,
            'amount' => $invoice->total_price,
            'status' => 'pending',
        ]);
        
        return true;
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