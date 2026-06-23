<?php

namespace App\Services;

use App\Models\Invoice;
use App\Models\Agency;
use App\Models\RevenueDistributionRule;
use App\Models\RevenueDistribution;
use App\Models\Person;
use App\Models\User;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;

class RevenueDistributionService
{
    public function distributeRevenue(Invoice $invoice)
    {
        try {
            DB::beginTransaction();

            // SPECIAL CASE: Local product purchases ALWAYS give 100% to business
            // No distribution rules needed - this is a core business rule
            if ($invoice->invoice_type === 'local_product_purchase') {
                $success = $this->distributeLocalProductPurchase($invoice);
                if ($success) {
                    DB::commit();
                    return true;
                } else {
                    DB::rollBack();
                    return false;
                }
            }

            // SPECIAL CASE: Admin invitation marketplace sales ALWAYS give 100% of markup to platform
            // The plan was free — no agent exists, no split possible
            if ($invoice->invoice_type === 'admin_invitation_marketplace_product_purchase') {
                $success = $this->distributeAdminInvitationMarketplacePurchase($invoice);
                if ($success) {
                    DB::commit();
                    return true;
                } else {
                    DB::rollBack();
                    return false;
                }
            }

            // Get the alfa_module_id from the associated entity
            $alfaModuleId = $this->getAlfaModuleFromInvoice($invoice);

            // ALL other purchases use geographic distribution based on user clarification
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

        // Get all geographic rules grouped by amount_source
        $rulesGroupedByAmountSource = RevenueDistributionRule::getRulesGroupedByAmountSource($invoice->invoice_type, $alfaModuleId);

        if ($rulesGroupedByAmountSource->isEmpty()) {
            throw new \Exception("No geographic distribution rules found for invoice type: {$invoice->invoice_type}, module: {$alfaModuleId}");
        }

        $distributions = [];

        // Process rules for each amount_source separately
        foreach ($rulesGroupedByAmountSource as $amountSource => $rulesForAmountSource) {
            // Validate that percentages sum to 100 for this amount_source
            $totalPercentage = $rulesForAmountSource->sum('percentage');
            
            if ($totalPercentage != 100) {
                throw new \Exception("Revenue distribution rules for amount_source '{$amountSource}' don't sum to 100% for invoice {$invoice->id}. Total: {$totalPercentage}%");
            }

            // Get the base amount from invoice for this amount_source
            $baseAmount = $rulesForAmountSource->first()->getAmountFromInvoice($invoice);
            
            if ($baseAmount <= 0) {
                Log::info("Skipping amount_source '{$amountSource}' for invoice {$invoice->id} - amount is {$baseAmount}");
                continue;
            }

            // Process each rule for this amount_source
            $missingPercentage = 0;
            $amountSourceDistributions = [];

            foreach ($rulesForAmountSource as $rule) {
                $receiverPersonIds = $this->resolveReceiverPersonIds(
                    $invoice,
                    $rule,
                    $clientLocation,
                    $planLocation,
                    $productLocation
                );

                if (empty($receiverPersonIds)) {
                    if ($rule->receiver_role === 'platform') {
                        // Platform always works (configured platform person)
                        $receiverPersonIds = [$this->getPlatformPersonId()];
                    } else {
                        // Missing stakeholders - track for redistribution
                        $missingPercentage += $rule->percentage;
                        Log::info("No {$rule->receiver_role} found for invoice {$invoice->id}, adding {$rule->percentage}% to redistribution pool for amount_source '{$amountSource}'");
                        continue;
                    }
                }

                // Split rule percentage among all found stakeholders
                $stakeholderCount = count($receiverPersonIds);
                $percentagePerStakeholder = $rule->percentage / $stakeholderCount;
                $amountPerStakeholder = ($baseAmount * $percentagePerStakeholder) / 100;

                // Create distribution for each stakeholder
                foreach ($receiverPersonIds as $receiverPersonId) {
                    $amountSourceDistributions[] = [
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

            // Send missing percentages to platform (no redistribution to other stakeholders)
            if ($missingPercentage > 0) {
                Log::info("Missing {$missingPercentage}% from stakeholders for invoice {$invoice->id} amount_source '{$amountSource}' - allocating to platform");
                
                // Add platform distribution for missing percentage
                $missingAmount = ($baseAmount * $missingPercentage) / 100;
                
                // Check if platform already has a distribution for this amount_source
                $platformDistributionIndex = null;
                foreach ($amountSourceDistributions as $index => $dist) {
                    if ($dist['receiver_person_id'] == $this->getPlatformPersonId() && $dist['receiver_role'] == 'platform') {
                        $platformDistributionIndex = $index;
                        break;
                    }
                }
                
                if ($platformDistributionIndex !== null) {
                    // Add to existing platform distribution
                    $amountSourceDistributions[$platformDistributionIndex]['percentage'] += $missingPercentage;
                    $amountSourceDistributions[$platformDistributionIndex]['amount'] += $missingAmount;
                } else {
                    // Create new platform distribution for missing amount
                    $amountSourceDistributions[] = [
                        'invoice_id' => $invoice->id,
                        'revenue_distribution_rule_id' => null, // No specific rule for missing percentage
                        'receiver_person_id' => $this->getPlatformPersonId(), // Platform
                        'receiver_role' => 'platform',
                        'percentage' => $missingPercentage,
                        'amount' => $missingAmount,
                        'status' => 'pending',
                    ];
                }
            }

            // Add this amount_source distributions to the main distributions array
            $distributions = array_merge($distributions, $amountSourceDistributions);
        }

        // Fallback: if no distributions at all, give everything to platform
        if (empty($distributions)) {
            Log::info("No stakeholders found for invoice {$invoice->id}, giving 100% to platform");
            $distributions[] = [
                'invoice_id' => $invoice->id,
                'revenue_distribution_rule_id' => null,
                'receiver_person_id' => $this->getPlatformPersonId(),
                'receiver_role' => 'platform',
                'percentage' => 100.00,
                'amount' => $invoice->total_paid ?? $invoice->total_price,
                'status' => 'pending',
            ];
        }

        // Create all distribution records
        foreach ($distributions as $distribution) {
            RevenueDistribution::create($distribution);
        }

        // Log final distribution summary
        $totalAmount = array_sum(array_column($distributions, 'amount'));
        $totalDistributions = count($distributions);
        Log::info("Revenue distribution completed for invoice {$invoice->id}: {$totalDistributions} distributions totaling {$totalAmount}");

        return true;
    }

    /**
     * Resolve the person_id used to represent the platform.
     * Prefers config('app.platform_person_id'), falls back to the first admin user person_id, then 1.
     */
    private function getPlatformPersonId(): int
    {
        $configured = (int) config('app.platform_person_id', 0);
        if ($configured > 0) {
            return $configured;
        }

        $adminPerson = Person::whereHas('user', function ($query) {
            $query->where('role', 'admin');
        })->orderBy('id')->first();

        return $adminPerson?->id ?? 1;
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
        $purchase = $invoice->purchases()->with('product.business')->first();
        if ($purchase && $purchase->product) {
            // Try product's alfa_module_id first, then fall back to business's alfa_module_id
            return $purchase->product->alfa_module_id 
                ?? $purchase->product->business->alfa_module_id;
        }

        return null; // Will fallback to global defaults
    }


    /**
     * Get client's geographic location (where they live)
     */
    private function getClientLocation(Invoice $invoice)
    {
        // For platform/host marketplace sales, use ORIGINAL PLAN HOLDER's location
        // (the person whose expired plan created this marketplace listing)
        // The agent share should go to agencies in the original plan holder's zone,
        // not the random marketplace buyer's zone.
        $marketplaceTypes = ['platform_marketplace_sale', 'host_marketplace_product_purchase'];
        if (in_array($invoice->invoice_type, $marketplaceTypes, true) && $invoice->originPlan) {
            $planHolderUser = User::where('email', $invoice->originPlan->user_email)->first();
            if ($planHolderUser?->person?->city_id) {
                return [
                    'neighborhood_id' => $planHolderUser->person->neighborhood_id,
                    'city_id' => $planHolderUser->person->city_id,
                    'state_id' => $planHolderUser->person->city->state_id ?? null,
                ];
            }
        }

        // First try to get location from buyer person (for completed registrations)
        if ($invoice->buyer && $invoice->buyer->city_id) {
            return [
                'neighborhood_id' => $invoice->buyer->neighborhood_id,
                'city_id' => $invoice->buyer->city_id,
                'state_id' => $invoice->buyer->city->state_id ?? null,
            ];
        }

        // For agency sales, try to get location from plan's temporary address fields
        if ($invoice->plan && $invoice->plan->temp_city_id) {
            return [
                'neighborhood_id' => $invoice->plan->temp_neighborhood_id ?? null,
                'city_id' => $invoice->plan->temp_city_id,
                'state_id' => $invoice->plan->temp_state_id,
            ];
        }

        return null;
    }

    /**
     * Distribute 100% of revenue to business (for local product purchases)
     * This is a core business rule - local purchases ALWAYS give full amount to business
     * No distribution rules needed
     *
     * Status is marked as 'processed' because the money goes DIRECTLY from buyer to business
     * via MercadoPago - there's nothing for the platform to process later
     */
    private function distributeLocalProductPurchase(Invoice $invoice)
    {
        try {
            // Get the business owner (seller) from the invoice
            if (!$invoice->seller_person_id) {
                throw new \Exception("Missing seller_person_id for local product purchase invoice {$invoice->id}");
            }

            // Create a single revenue distribution record giving 100% to business
            // Status is 'processed' because money already went directly to business
            $distribution = new RevenueDistribution([
                'invoice_id' => $invoice->id,
                'revenue_distribution_rule_id' => null, // No rule needed for 100% business
                'receiver_person_id' => $invoice->seller_person_id,
                'receiver_role' => 'business',
                'percentage' => 100.00,
                'amount' => $invoice->total_paid ?? $invoice->total_price,
                'status' => 'processed',
                'processed_at' => now(),
            ]);

            $distribution->save();

            Log::info("Local product purchase - 100% revenue to business (person {$invoice->seller_person_id}) for invoice {$invoice->id} - marked as processed (direct payment)");
            return true;

        } catch (\Exception $e) {
            Log::error("Failed to distribute local product purchase revenue for invoice {$invoice->id}: " . $e->getMessage());
            return false;
        }
    }

    private function distributeAdminInvitationMarketplacePurchase(Invoice $invoice): bool
    {
        try {
            $amount = $invoice->platform_markup_amount ?? 0;

            $distribution = new RevenueDistribution([
                'invoice_id'                   => $invoice->id,
                'revenue_distribution_rule_id' => null,
                'receiver_person_id'           => $this->getPlatformPersonId(),
                'receiver_role'                => 'platform',
                'percentage'                   => 100.00,
                'amount'                       => $amount,
                'status'                       => 'pending',
            ]);

            $distribution->save();

            Log::info("Admin invitation marketplace sale - 100% markup to platform for invoice {$invoice->id}");
            return true;

        } catch (\Exception $e) {
            Log::error("Failed to distribute admin invitation marketplace revenue for invoice {$invoice->id}: " . $e->getMessage());
            return false;
        }
    }


    /**
     * Get plan's target location (where plan will be used)
     */
    private function getPlanLocation(Invoice $invoice)
    {
        $plan = $invoice->originPlan ?? $invoice->plan;

        if (!$plan || !$plan->city_id) {
            return null;
        }

        return [
            'neighborhood_id' => $plan->neighborhood_id ?? null,
            'city_id' => $plan->city_id,
            'state_id' => $plan->city->state_id ?? null,
            'country_id' => $plan->city->state->country_id ?? null,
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
                if (is_null($rule->location_context)) {
                    // Direct: invoice carries agency_id (agency_plan_sale, host_plan_sale)
                    if ($invoice->agency_id) {
                        $agency = Agency::find($invoice->agency_id);
                        return $agency?->owner_id ? [$agency->owner_id] : [];
                    }
                    // Indirect: marketplace invoice → origin plan → plan's purchase invoice → agency_id
                    $originPlanInvoice = $invoice->originPlan?->invoice;
                    if ($originPlanInvoice?->agency_id) {
                        $agency = Agency::find($originPlanInvoice->agency_id);
                        return $agency?->owner_id ? [$agency->owner_id] : [];
                    }
                    // agency_plan_sale: the seller person is the agency
                    return [$invoice->seller_person_id];
                }
                return $this->resolveGeographicReceivers('agent', $rule, $clientLocation, $planLocation, $productLocation, $alfaModuleId);

            case 'business':
                if (is_null($rule->location_context)) {
                    // For marketplace invoices, seller_person_id is the expired plan holder —
                    // resolve the product's actual business owner instead.
                    $marketplaceTypes = [
                        'marketplace_product_purchase',
                        'platform_marketplace_sale',
                        'host_marketplace_product_purchase',
                    ];
                    if (in_array($invoice->invoice_type, $marketplaceTypes, true)) {
                        $purchase = $invoice->purchases()->with('product.business')->first();
                        $business = $purchase?->product?->business;
                        if ($business) {
                            $businessPerson = Person::where('business_id', $business->id)
                                ->whereHas('user', fn($q) => $q->where('role', 'business_user'))
                                ->first();
                            return $businessPerson ? [$businessPerson->id] : [];
                        }
                        return [];
                    }
                    return [$invoice->seller_person_id];
                }
                return $this->resolveGeographicReceivers('business', $rule, $clientLocation, $planLocation, $productLocation, $alfaModuleId);

            case 'marketplace_agent':
                // Special case for marketplace sales - agencies get revenue from expired discounts
                return $this->resolveGeographicReceivers('agent', $rule, $clientLocation, $planLocation, $productLocation, $alfaModuleId);

            case 'reseller':
                // Marketplace sale: reseller gets a share — use seller_person_id (original owner)
                return [$invoice->seller_person_id];

            case 'host':
                if (is_null($rule->location_context)) {
                    // For host_plan_sale: the buyer of this invoice IS the host
                    if ($invoice->invoice_type === 'host_plan_sale') {
                        return [$invoice->buyer_person_id];
                    }
                    // For host_marketplace_product_purchase: trace back to the host_plan_sale buyer
                    $originPlanInvoice = $invoice->originPlan?->invoice;
                    if ($originPlanInvoice?->invoice_type === 'host_plan_sale') {
                        return [$originPlanInvoice->buyer_person_id];
                    }
                    return [];
                }
                return $this->resolveGeographicReceivers('host', $rule, $clientLocation, $planLocation, $productLocation, $alfaModuleId);

            default:
                return [];
        }
    }

    /**
     * Resolve geographic stakeholders for a rule, honouring its geographic_scope.
     *
     * The rule's location_context selects WHICH location to use (client / plan / product);
     * the rule's geographic_scope selects the granularity:
     *   - 'zone': map the location's neighborhood to its alfa_zone and split among everyone in it
     *   - 'city': split among everyone located in the location's city (no neighborhood needed)
     *
     * Scope defaults to 'zone' when unset, preserving the prior zone-only behaviour.
     *
     * @param string $entity One of 'agent', 'business', 'host'.
     */
    private function resolveGeographicReceivers(string $entity, $rule, $clientLocation, $planLocation, $productLocation, ?int $alfaModuleId): array
    {
        $location = match ($rule->location_context) {
            'client_location'  => $clientLocation,
            'plan_location'    => $planLocation,
            'product_location' => $productLocation,
            default            => null,
        };

        if (!$location) {
            return [];
        }

        $scope = $rule->geographic_scope ?? 'zone';

        if ($scope === 'city') {
            return match ($entity) {
                'agent'    => $this->findAllAgenciesInLocation($location, 'city', $alfaModuleId),
                'business' => $this->findAllBusinessesInLocation($location, 'city', $alfaModuleId),
                'host'     => $this->findAllHostsInLocation($location, 'city', $alfaModuleId),
                default    => [],
            };
        }

        // 'zone' (default): neighborhood → alfa_zone lookup
        return match ($entity) {
            'agent'    => $this->findAllAgenciesInZone($location, $alfaModuleId),
            'business' => $this->findAllBusinessesInZone($location, $alfaModuleId),
            'host'     => $this->findAllHostsInZone($location, $alfaModuleId),
            default    => [],
        };
    }

    private function findAllAgenciesInZone(?array $location, ?int $alfaModuleId): array
    {
        if (!$location || !$location['neighborhood_id']) {
            return [];
        }

        $zoneId = DB::table('neighborhoods')->where('id', $location['neighborhood_id'])->value('alfa_zone_id');

        if ($zoneId === null) {
            return [];
        }

        $query = DB::table('people')
            ->join('agencies', 'people.agency_id', '=', 'agencies.id')
            ->join('neighborhoods', 'agencies.neighborhood_id', '=', 'neighborhoods.id')
            ->where('neighborhoods.alfa_zone_id', $zoneId)
            ->where('people.agency_id', '>', 0);

        if ($alfaModuleId !== null) {
            $query->where('agencies.alfa_module_id', $alfaModuleId);
        }

        return $query->pluck('people.id')->toArray();
    }

    private function findAllBusinessesInZone(?array $location, ?int $alfaModuleId): array
    {
        if (!$location || !$location['neighborhood_id']) {
            return [];
        }

        $zoneId = DB::table('neighborhoods')->where('id', $location['neighborhood_id'])->value('alfa_zone_id');

        if ($zoneId === null) {
            return [];
        }

        $query = DB::table('people')
            ->join('businesses', 'people.business_id', '=', 'businesses.id')
            ->join('users', 'users.person_id', '=', 'people.id')
            ->join('neighborhoods', 'businesses.neighborhood_id', '=', 'neighborhoods.id')
            ->where('users.role', 'business_user')
            ->where('neighborhoods.alfa_zone_id', $zoneId);

        if ($alfaModuleId !== null) {
            $query->where('businesses.alfa_module_id', $alfaModuleId);
        }

        return $query->pluck('people.id')->toArray();
    }

    private function findAllHostsInZone(?array $location, ?int $alfaModuleId): array
    {
        if (!$location || !$location['neighborhood_id']) {
            return [];
        }

        $zoneId = DB::table('neighborhoods')->where('id', $location['neighborhood_id'])->value('alfa_zone_id');

        if ($zoneId === null) {
            return [];
        }

        $query = DB::table('people')
            ->join('businesses', 'people.business_id', '=', 'businesses.id')
            ->join('users', 'users.person_id', '=', 'people.id')
            ->join('neighborhoods', 'businesses.neighborhood_id', '=', 'neighborhoods.id')
            ->where('users.role', 'host_user')
            ->where('neighborhoods.alfa_zone_id', $zoneId);

        if ($alfaModuleId !== null) {
            $query->where('businesses.alfa_module_id', $alfaModuleId);
        }

        return $query->pluck('people.id')->toArray();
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
            ->join('users', 'users.person_id', '=', 'people.id')
            ->where('users.role', 'business_user');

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
     * Find ALL host persons in specified location that match the alfa module
     */
    private function findAllHostsInLocation($location, $geographicScope, $alfaModuleId = null)
    {
        if (!$location) return [];

        $query = DB::table('people')
            ->join('businesses', 'people.business_id', '=', 'businesses.id')
            ->join('users', 'users.person_id', '=', 'people.id')
            ->where('users.role', 'host_user');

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
                if (!empty($location['state_id'])) {
                    $query->where('businesses.state_id', $location['state_id']);
                }
                break;
        }

        return $query->select('people.id')->get()->pluck('id')->toArray();
    }

    private function findAllHostsWithFallback($location, $scope, $alfaModuleId = null)
    {
        if (!$location) return [];

        if ($scope === 'country') {
            $scopes = ['country', 'state'];
        } elseif ($scope === 'state') {
            $scopes = ['state'];
        } elseif ($scope === 'city') {
            $scopes = ['city', 'state'];
        } elseif ($scope === 'neighborhood') {
            $scopes = ['neighborhood', 'city', 'state'];
        } else {
            $scopes = ['city', 'state'];
        }

        foreach ($scopes as $tryScope) {
            $ids = $this->findAllHostsInLocation($location, $tryScope, $alfaModuleId);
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
}
