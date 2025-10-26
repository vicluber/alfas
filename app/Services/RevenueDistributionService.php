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

            // ALL purchases use geographic distribution based on user clarification
            $success = $this->distributeGeographicRevenue($invoice, $alfaModuleId);

            if ($success) {
                DB::commit();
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
     * Distribute revenue geographically for ALL purchases
     */
    private function distributeGeographicRevenue(Invoice $invoice, $alfaModuleId)
    {
        $clientLocation = $this->getClientLocation($invoice);
        
        if (!$clientLocation) {
            throw new \Exception("Missing buyer geographic data (city) for invoice {$invoice->id}");
        }

        // Check if this is a marketplace purchase with split amounts
        if ($invoice->distribution_type === 'marketplace_split') {
            return $this->distributeMarketplaceSplitRevenue($invoice, $alfaModuleId, $clientLocation);
        }

        // Check if this is a direct individual purchase by non-Argentina user
        if ($invoice->invoice_type === 'direct_plan_purchase' && 
            $clientLocation['country_id'] !== $this->getArgentinaCountryId()) {
            return $this->distributeToplatformOnly($invoice);
        }

        // Agency sales use geographic distribution regardless of client location
        // Argentina individual purchases also use geographic distribution
        $planLocation = $this->getPlanLocation($invoice);
        $productLocation = $this->getProductLocation($invoice);

        // For plan purchases, we need plan location; for product purchases, we need product location
        if ($invoice->invoice_type === 'direct_plan_purchase' && !$planLocation) {
            throw new \Exception("Missing plan destination location for invoice {$invoice->id}");
        }
        if ($invoice->invoice_type === 'local_product_purchase' && !$productLocation) {
            throw new \Exception("Missing product/business location for invoice {$invoice->id}");
        }

        // Get all geographic rules (client_location + plan_location + null context)
        $allRules = RevenueDistributionRule::getGeographicRulesFor($invoice->invoice_type, $alfaModuleId);

        if ($allRules->isEmpty()) {
            throw new \Exception("No geographic distribution rules found for invoice type: {$invoice->invoice_type}, module: {$alfaModuleId}");
        }

        // Validate that percentages sum to 100
        $totalPercentage = $allRules->sum('percentage');
        
        if ($totalPercentage != 100) {
            throw new \Exception("Geographic revenue distribution rules don't sum to 100% for invoice {$invoice->id}. Total: {$totalPercentage}%");
        }

        // Process each rule and collect distributions
        $distributions = [];
        $missingPercentage = 0;

        foreach ($allRules as $rule) {
            $receiverPersonIds = $this->resolveReceiverPersonIds(
                $invoice,
                $rule,
                $clientLocation,
                $planLocation,
                $productLocation
            );

            if (empty($receiverPersonIds)) {
                if ($rule->receiver_role === 'platform') {
                    // Platform always works (Person ID 1)
                    $receiverPersonIds = [1];
                } else {
                    // Missing stakeholders - track for redistribution
                    $missingPercentage += $rule->percentage;
                    Log::info("No {$rule->receiver_role} found for invoice {$invoice->id}, adding {$rule->percentage}% to redistribution pool");
                    continue;
                }
            }

            // Split rule percentage among all found stakeholders
            $stakeholderCount = count($receiverPersonIds);
            $percentagePerStakeholder = $rule->percentage / $stakeholderCount;
            $amountPerStakeholder = ($invoice->total_price * $percentagePerStakeholder) / 100;

            // Create distribution for each stakeholder
            foreach ($receiverPersonIds as $receiverPersonId) {
                $distributions[] = [
                    'invoice_id' => $invoice->id,
                    'revenue_distribution_rule_id' => $rule->id,
                    'receiver_person_id' => $receiverPersonId,
                    'receiver_role' => $rule->receiver_role,
                    'percentage' => $percentagePerStakeholder,
                    'amount' => $amountPerStakeholder,
                    'status' => 'pending',
                ];
            }
        }

        // Redistribute missing percentages proportionally
        if ($missingPercentage > 0 && !empty($distributions)) {
            Log::info("Redistributing {$missingPercentage}% among " . count($distributions) . " distributions");
            
            $currentTotalPercentage = array_sum(array_column($distributions, 'percentage'));
            
            for ($i = 0; $i < count($distributions); $i++) {
                $proportionalShare = ($distributions[$i]['percentage'] / $currentTotalPercentage) * $missingPercentage;
                $additionalAmount = ($invoice->total_price * $proportionalShare) / 100;
                
                $distributions[$i]['percentage'] += $proportionalShare;
                $distributions[$i]['amount'] += $additionalAmount;
            }
        }

        // Fallback: if no distributions at all, give everything to platform
        if (empty($distributions)) {
            Log::info("No stakeholders found for invoice {$invoice->id}, giving 100% to platform");
            $distributions[] = [
                'invoice_id' => $invoice->id,
                'revenue_distribution_rule_id' => null,
                'receiver_person_id' => 1,
                'receiver_role' => 'platform',
                'percentage' => 100.00,
                'amount' => $invoice->total_price,
                'status' => 'pending',
            ];
        }

        // Create all distribution records
        foreach ($distributions as $distribution) {
            RevenueDistribution::create($distribution);
        }

        // Validate total
        $totalPercentage = array_sum(array_column($distributions, 'percentage'));
        if (abs($totalPercentage - 100) > 0.01) {
            Log::warning("Total distributed percentage is {$totalPercentage}% instead of 100% for invoice {$invoice->id}");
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
     * Get client's geographic location (where they live)
     */
    private function getClientLocation(Invoice $invoice)
    {
        // First try to get location from buyer person (for completed registrations)
        if ($invoice->buyer && $invoice->buyer->city_id) {
            return [
                'neighborhood_id' => $invoice->buyer->neighborhood_id,
                'city_id' => $invoice->buyer->city_id,
                'state_id' => $invoice->buyer->city->state_id ?? null,
                'country_id' => $this->getArgentinaCountryId(), // Assume Argentina for now
            ];
        }

        // For agency sales, try to get location from plan's temporary address fields
        if ($invoice->plan && $invoice->plan->temp_city_id) {
            return [
                'neighborhood_id' => $invoice->plan->temp_neighborhood_id ?? null,
                'city_id' => $invoice->plan->temp_city_id,
                'state_id' => $invoice->plan->temp_state_id,
                'country_id' => $this->getArgentinaCountryId(), // Since we only collect Argentina addresses
            ];
        }

        return null;
    }

    /**
     * Get Argentina country ID (hardcoded as per frontend Location.vue)
     */
    private function getArgentinaCountryId()
    {
        return 7; // Argentina country ID as defined in the system
    }

    /**
     * Distribute 100% of revenue to platform (for non-Argentina individual plan purchases only)
     */
    private function distributeToplatformOnly(Invoice $invoice)
    {
        try {
            // Create a single revenue distribution record giving 100% to platform
            $distribution = new RevenueDistribution([
                'invoice_id' => $invoice->id,
                'revenue_distribution_rule_id' => null, // No rule needed for 100% platform
                'receiver_person_id' => 1, // Alfas platform person ID
                'receiver_role' => 'platform',
                'percentage' => 100.00,
                'amount' => $invoice->total_price,
                'status' => 'pending',
            ]);

            $distribution->save();

            Log::info("Non-Argentina individual plan purchase - 100% revenue to platform for invoice {$invoice->id}");
            return true;

        } catch (\Exception $e) {
            Log::error("Failed to distribute non-Argentina revenue for invoice {$invoice->id}: " . $e->getMessage());
            return false;
        }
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
            'neighborhood_id' => $invoice->plan->neighborhood_id ?? null,
            'city_id' => $invoice->plan->city_id,
            'state_id' => $invoice->plan->city->state_id ?? null,
            'country_id' => $invoice->plan->city->state->country_id ?? null,
        ];
    }

    /**
     * Get product's location for product purchases
     */
    private function getProductLocation(Invoice $invoice)
    {
        $purchase = $invoice->purchases()->with('product.business.city')->first();
        if (!$purchase || !$purchase->product || !$purchase->product->business || !$purchase->product->business->city_id) {
            return null;
        }

        $businessCity = $purchase->product->business->city;
        return [
            'neighborhood_id' => $purchase->product->business->neighborhood_id ?? null,
            'city_id' => $purchase->product->business->city_id,
            'state_id' => $businessCity->state_id ?? null,
            'country_id' => $businessCity->state->country_id ?? null,
        ];
    }

    /**
     * Get receiver person IDs based on geographic context (returns array for splitting)
     */
    private function resolveReceiverPersonIds(Invoice $invoice, $rule, $clientLocation, $planLocation, $productLocation)
    {
        // Get the alfa_module_id for filtering stakeholders
        $alfaModuleId = $this->getAlfaModuleFromInvoice($invoice);
        
        switch ($rule->receiver_role) {
            case 'platform':
                return [1]; // Alfas platform (single receiver)

            case 'agent':
                // Agency sale (module-specific, no geographic context): seller is the agency
                if (is_null($rule->location_context)) {
                    return [$invoice->seller_person_id];
                }
                if ($rule->location_context === 'client_location') {
                    return $this->findAllAgenciesWithFallback($clientLocation, $rule->geographic_scope, $alfaModuleId);
                }
                if ($rule->location_context === 'plan_location') {
                    return $this->findAllAgenciesWithFallback($planLocation, $rule->geographic_scope, $alfaModuleId);
                }
                if ($rule->location_context === 'product_location') {
                    return $this->findAllAgenciesWithFallback($productLocation, $rule->geographic_scope, $alfaModuleId);
                }
                return [];        

            case 'business':
                // If no geographic context, prefer seller on invoice (e.g., direct business sale)
                if (is_null($rule->location_context)) {
                    return [$invoice->seller_person_id];
                }
                if ($rule->location_context === 'plan_location') {
                    return $this->findAllBusinessesWithFallback($planLocation, $rule->geographic_scope, $alfaModuleId);
                }
                if ($rule->location_context === 'product_location') {
                    return $this->findAllBusinessesWithFallback($productLocation, $rule->geographic_scope, $alfaModuleId);
                }
                return [];

            case 'marketplace_agent':
                // Special case for marketplace sales - agencies get revenue from expired discounts
                if ($rule->location_context === 'client_location') {
                    return $this->findAllAgenciesWithFallback($clientLocation, $rule->geographic_scope, $alfaModuleId);
                }
                return [];

            case 'reseller':
                // Marketplace sale: reseller gets a share — use seller_person_id (original owner)
                return [$invoice->seller_person_id];

            default:
                return [];
        }
    }

    /**
     * Find ALL agency persons in specified location that match the alfa module
     */
    private function findAllAgenciesInLocation($location, $geographicScope, $alfaModuleId = null)
    {
        if (!$location) return [];

        $query = DB::table('people')
            ->join('agencies', 'people.agency_id', '=', 'agencies.id')
            ->where('people.agency_id', '>', 0); // Has agency association

        // Filter by alfa_module_id if specified
        if ($alfaModuleId !== null) {
            $query->where('agencies.alfa_module_id', $alfaModuleId);
        }

        switch ($geographicScope) {
            case 'neighborhood':
                $query->where('agencies.neighborhood_id', $location['neighborhood_id']);
                break;
            case 'city':
                $query->where('agencies.city_id', $location['city_id']);
                break;
            case 'state':
                $query->where('agencies.state_id', $location['state_id']);
                break;
            case 'country':
                // Country-level not modeled in current schema; fall back to state
                if (!empty($location['state_id'])) {
                    $query->where('agencies.state_id', $location['state_id']);
                }
                break;
            }

        // Get ALL agency persons in the location that match the module
        $results = $query->select('people.id')->get();
        return $results->pluck('id')->toArray();
    }

    /**
     * Find agency person in specified location (legacy method - returns first match)
     */
    private function findAgencyInLocation($location, $geographicScope)
    {
        $allAgencies = $this->findAllAgenciesInLocation($location, $geographicScope);
        return empty($allAgencies) ? null : $allAgencies[0];
    }

    /**
     * Find ALL business persons in specified location that match the alfa module
     */
    private function findAllBusinessesInLocation($location, $geographicScope, $alfaModuleId = null)
    {
        if (!$location) return [];

        $query = DB::table('people')
            ->join('businesses', 'people.business_id', '=', 'businesses.id')
            ->where('people.business_id', '>', 0); // Has business association

        // Filter by alfa_module_id if specified
        if ($alfaModuleId !== null) {
            $query->where('businesses.alfa_module_id', $alfaModuleId);
        }

        switch ($geographicScope) {
            case 'neighborhood':
                $query->where('businesses.neighborhood_id', $location['neighborhood_id']);
                break;
            case 'city':
                $query->where('businesses.city_id', $location['city_id']);
                break;
            case 'state':
                $query->where('businesses.state_id', $location['state_id']);
                break;
            case 'country':
                // Country-level not modeled in current schema; fall back to state
                if (!empty($location['state_id'])) {
                    $query->where('businesses.state_id', $location['state_id']);
                }
                break;
        }

        // Get ALL business persons in the location that match the module
        $results = $query->select('people.id')->get();
        return $results->pluck('id')->toArray();
    }

    /**
     * Find business person in specified location (legacy method - returns first match)
     */
    private function findBusinessInLocation($location, $geographicScope)
    {
        $allBusinesses = $this->findAllBusinessesInLocation($location, $geographicScope);
        return empty($allBusinesses) ? null : $allBusinesses[0];
    }

    /**
     * Attempt city → state fallback when no stakeholders found at initial scope (returns ALL matches)
     */
    private function findAllAgenciesWithFallback($location, $scope, $alfaModuleId = null)
    {
        if (!$location) return [];
        // Try requested scope first with automatic fallback hierarchy
        $scopes = [];
        if ($scope === 'country') {
            $scopes = ['country', 'state'];
        } elseif ($scope === 'state') {
            $scopes = ['state'];
        } elseif ($scope === 'city') {
            $scopes = ['city', 'state'];
        } elseif ($scope === 'neighborhood') {
            $scopes = ['neighborhood', 'city', 'state'];
        } else { // default fallback
            $scopes = ['city', 'state'];
        }

        foreach ($scopes as $tryScope) {
            $ids = $this->findAllAgenciesInLocation($location, $tryScope, $alfaModuleId);
            if (!empty($ids)) return $ids;
        }

        return [];
    }

    private function findAllBusinessesWithFallback($location, $scope, $alfaModuleId = null)
    {
        if (!$location) return [];
        // Try requested scope first with automatic fallback hierarchy
        $scopes = [];
        if ($scope === 'country') {
            $scopes = ['country', 'state'];
        } elseif ($scope === 'state') {
            $scopes = ['state'];
        } elseif ($scope === 'city') {
            $scopes = ['city', 'state'];
        } elseif ($scope === 'neighborhood') {
            $scopes = ['neighborhood', 'city', 'state'];
        } else { // default fallback
            $scopes = ['city', 'state'];
        }
        foreach ($scopes as $tryScope) {
            $ids = $this->findAllBusinessesInLocation($location, $tryScope, $alfaModuleId);
            if (!empty($ids)) return $ids;
        }
        return [];
    }

    /**
     * Legacy fallback methods for single stakeholder (kept for backward compatibility)
     */
    private function findAgencyWithFallback($location, $scope)
    {
        if (!$location) return null;
        // Try requested scope first
        $scopes = [];
        if ($scope === 'state') {
            $scopes = ['state'];
        } else { // default to city
            $scopes = ['city', 'state'];
        }

        foreach ($scopes as $tryScope) {
            $id = $this->findAgencyInLocation($location, $tryScope);
            if ($id) return $id;
        }

        return null;
    }

    private function findBusinessWithFallback($location, $scope)
    {
        if (!$location) return null;
        $scopes = [];
        if ($scope === 'state') {
            $scopes = ['state'];
        } else { // default to city
            $scopes = ['city', 'state'];
        }
        foreach ($scopes as $tryScope) {
            $id = $this->findBusinessInLocation($location, $tryScope);
            if ($id) return $id;
        }
        return null;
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

    /**
     * Distribute marketplace split revenue using the enhanced invoice approach
     * Single invoice with business_expected_amount + platform_markup_amount fields
     */
    private function distributeMarketplaceSplitRevenue(Invoice $invoice, $alfaModuleId, $clientLocation)
    {
        $productLocation = $this->getProductLocation($invoice);
        
        if (!$productLocation) {
            throw new \Exception("Missing product/business location for marketplace invoice {$invoice->id}");
        }

        $distributions = [];

        // 1. Distribute business expected amount using local_product_purchase rules
        if ($invoice->business_expected_amount > 0) {
            $businessRules = RevenueDistributionRule::getGeographicRulesFor('local_product_purchase', $alfaModuleId);
            $businessDistributions = $this->distributeAmountByRules(
                $invoice, 
                $invoice->business_expected_amount, 
                $businessRules, 
                $clientLocation, 
                null, 
                $productLocation,
                'business_expected'
            );
            $distributions = array_merge($distributions, $businessDistributions);
        }

        // 2. Distribute platform markup amount using platform_markup_sale rules
        if ($invoice->platform_markup_amount > 0) {
            $platformRules = RevenueDistributionRule::getGeographicRulesFor('platform_markup_sale', $alfaModuleId);
            $platformDistributions = $this->distributeAmountByRules(
                $invoice, 
                $invoice->platform_markup_amount, 
                $platformRules, 
                $clientLocation, 
                null, 
                $productLocation,
                'platform_markup'
            );
            $distributions = array_merge($distributions, $platformDistributions);
        }

        Log::info("Marketplace split revenue distributed for invoice {$invoice->id}", [
            'business_expected_amount' => $invoice->business_expected_amount,
            'platform_markup_amount' => $invoice->platform_markup_amount,
            'total_distributions' => count($distributions),
            'total_distributed' => collect($distributions)->sum('amount')
        ]);

        return count($distributions) > 0;
    }

    /**
     * Distribute a specific amount according to given rules for marketplace split
     */
    private function distributeAmountByRules(Invoice $invoice, float $amount, $rules, $clientLocation, $planLocation, $productLocation, $amountType = '')
    {
        if ($rules->isEmpty()) {
            Log::warning("No rules found for amount type '{$amountType}' in invoice {$invoice->id}");
            return [];
        }

        // Validate that percentages sum to 100
        $totalPercentage = $rules->sum('percentage');
        if ($totalPercentage != 100) {
            throw new \Exception("Rules for '{$amountType}' don't sum to 100% for invoice {$invoice->id}. Total: {$totalPercentage}%");
        }

        $distributions = [];
        
        foreach ($rules as $rule) {
            $receiverPersonIds = $this->resolveReceiverPersonIds($invoice, $rule, $clientLocation, $planLocation, $productLocation);
            
            if (empty($receiverPersonIds)) {
                if ($rule->receiver_role === 'platform') {
                    // Platform always works (Person ID 1)
                    $receiverPersonIds = [1];
                } else {
                    Log::warning("No receivers found for rule {$rule->id} in {$amountType} distribution for invoice {$invoice->id}");
                    continue;
                }
            }

            // Calculate amount for this rule
            $ruleAmount = ($amount * $rule->percentage) / 100;
            
            // Distribute among all found receivers for this rule
            $amountPerReceiver = $ruleAmount / count($receiverPersonIds);
            $percentagePerReceiver = $rule->percentage / count($receiverPersonIds);
            
            foreach ($receiverPersonIds as $personId) {
                $distribution = RevenueDistribution::create([
                    'invoice_id' => $invoice->id,
                    'revenue_distribution_rule_id' => $rule->id,
                    'receiver_person_id' => $personId,
                    'amount' => $amountPerReceiver,
                    'percentage' => $percentagePerReceiver,
                    'receiver_role' => $rule->receiver_role,
                    'status' => 'pending'
                ]);
                
                $distributions[] = $distribution;
            }
        }
        
        return $distributions;
    }
}
