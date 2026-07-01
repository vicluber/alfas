<?php

namespace App\Console\Commands;

use Illuminate\Console\Command;
use App\Models\User;
use App\Models\Plan;
use App\Models\Product;
use App\Models\MarketProduct;
use App\Models\RevenueDistributionRule;
use App\Models\City;
use App\Models\Neighborhood;
use Carbon\Carbon;

class ExpirePlans extends Command
{
    /**
     * The name and signature of the console command.
     *
     * @var string
     */
    protected $signature = 'plans:expire';

    /**
     * The console command description.
     *
     * @var string
     */
    protected $description = 'Marks expired plans as inactive';

    /**
     * Execute the console command.
     */
    public function handle(): int
    {
        $now = Carbon::now();

        $expiredPlans = Plan::where('ending_at', '<=', $now)
            ->whereNull('marketplace_processed_at')
            ->get();

        $planExpired = 0;
        $productsListed = 0;

        foreach ($expiredPlans as $plan) {
            // 1. Mark plan as inactive and record processing
            $plan->active = false;
            $plan->marketplace_processed_at = $now;
            $plan->save();
            $planExpired++;

            // 2. Auto-list unused product allocations (NEW)
            $listed = $this->autoListUnusedProductAllocations($plan);
            $productsListed += $listed;
        }

        $message = "Expired {$planExpired} plans and auto-listed {$productsListed} products to marketplace.";
        $this->info($message);

        return Command::SUCCESS;
    }

    /**
     * Auto-list products that the client was eligible for but didn't purchase
     */
    private function autoListUnusedProductAllocations(Plan $plan): int
    {
        // Find user associated with plan
        $user = User::where('email', $plan->user_email)->first();
        if (!$user) {
            $this->error("User not found for plan: {$plan->user_email}");
            return 0;
        }

        // Determine the module's geographic granularity, consistent with the
        // listing filter (BusinessController::businessesForClient) and the revenue
        // rules: Turismo-style modules operate per-city ('city'); every other
        // module operates per-zone ('zone', the default when no rule is configured).
        $geographicScope = RevenueDistributionRule::where('alfa_module_id', $plan->alfa_module_id)
            ->where('location_context', 'plan_location')
            ->where('receiver_role', 'business')
            ->value('geographic_scope') ?? 'zone';

        $city = City::find($plan->city_id);
        $useCityScope = $geographicScope === 'city' || ! ($city && $city->alfa_zone);

        // For a zone-scoped plan in a zoned city, resolve the plan's alfa_zone up
        // front. If it can't be resolved we cannot know which businesses the client
        // was eligible for, so we skip auto-listing this plan rather than guessing.
        $zoneId = null;
        if (! $useCityScope) {
            if (! $plan->neighborhood_id) {
                $this->error("Plan {$plan->id} is zone-scoped but has no neighborhood_id; skipping auto-listing.");
                return 0;
            }
            $zoneId = Neighborhood::where('id', $plan->neighborhood_id)->value('alfa_zone_id');
            if ($zoneId === null) {
                $this->error("Plan {$plan->id} neighborhood {$plan->neighborhood_id} has no alfa_zone_id; skipping auto-listing.");
                return 0;
            }
        }

        // Find products client was eligible for but didn't purchase. The eligible
        // set MUST match what BusinessController::businessesForClient showed during
        // the plan, so the geographic filter is resolved identically here.
        $eligibleProducts = Product::whereHas('business', function($query) use ($plan, $useCityScope, $zoneId) {
            // Products from businesses matching plan's module
            $query->where('alfa_module_id', $plan->alfa_module_id);

            if ($useCityScope) {
                // City-based module (e.g. Turismo), or a zone-based module in a
                // non-zoned city (the whole city acts as a single zone).
                $query->where('city_id', $plan->city_id);
            } else {
                // Zone-based module in a zoned city: every business whose
                // neighborhood belongs to the plan's alfa_zone.
                $query->whereHas('neighborhood', function($q) use ($zoneId) {
                    $q->where('alfa_zone_id', $zoneId);
                });
            }
        })->whereDoesntHave('purchases', function($query) use ($user) {
            // Products they DIDN'T purchase during their plan
            $query->where('user_id', $user->id);
        })->get();

        $listedCount = 0;

        $alfaModule = $plan->alfaModule;
        $expiresAt = ($alfaModule && $alfaModule->marketplace_listing_duration)
            ? now()->addDays($alfaModule->marketplace_listing_duration)
            : null;

        foreach ($eligibleProducts as $product) {
            try {
                MarketProduct::create([
                    'product_id' => $product->id,
                    'user_id' => $user->id,
                    'plan_id' => $plan->id,
                    'status' => 'available',
                    'seller_type' => 'platform',
                    'expires_at' => $expiresAt,
                ]);
                $listedCount++;
                $this->line("Listed product {$product->id} ({$product->name}) to marketplace");
            } catch (\Exception $e) {
                $this->error("Failed to list product {$product->id}: {$e->getMessage()}");
            }
        }

        return $listedCount;
    }
}
