<?php

namespace App\Console\Commands;

use Illuminate\Console\Command;
use App\Models\User;
use App\Models\Plan;
use App\Models\Product;
use App\Models\MarketProduct;
use Carbon\Carbon;
use Illuminate\Support\Facades\Log;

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

        Log::info('[plans:expire] Command started', ['now' => $now->toDateTimeString()]);

        $expiredPlans = Plan::where('active', true)
            ->where('ending_at', '<=', $now)
            ->get();

        Log::info('[plans:expire] Found expired plans', ['count' => $expiredPlans->count()]);

        $planExpired = 0;
        $productsListed = 0;

        foreach ($expiredPlans as $plan) {
            Log::info('[plans:expire] Expiring plan', [
                'plan_id' => $plan->id,
                'user_email' => $plan->user_email,
                'ending_at' => $plan->ending_at,
            ]);

            // 1. Mark plan as inactive (existing behavior)
            $plan->active = false;
            $plan->save();
            $planExpired++;

            // 2. Auto-list unused product allocations (NEW)
            $listed = $this->autoListUnusedProductAllocations($plan);
            $productsListed += $listed;
        }

        $message = "Expired {$planExpired} plans and auto-listed {$productsListed} products to marketplace.";
        Log::info('[plans:expire] Command completed', [
            'plans_expired' => $planExpired,
            'products_listed' => $productsListed,
        ]);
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
            Log::warning('[plans:expire] User not found for plan', [
                'plan_id' => $plan->id,
                'user_email' => $plan->user_email,
            ]);
            $this->error("User not found for plan: {$plan->user_email}");
            return 0;
        }

        // Find products client was eligible for but didn't purchase
        $eligibleProducts = Product::whereHas('business', function($query) use ($plan) {
            // Products from businesses matching plan's location and module
            $query->where('alfa_module_id', $plan->alfa_module_id);
                  // ->meetingMinimumDiscount(); // Commented: List all products, filter at display time instead

            if ($plan->neighborhood_id) {
                $query->where('neighborhood_id', $plan->neighborhood_id);
            } else {
                $query->where('city_id', $plan->city_id);
            }
        })->whereDoesntHave('purchases', function($query) use ($user) {
            // Products they DIDN'T purchase during their plan
            $query->where('user_id', $user->id);
        })->whereDoesntHave('marketProduct') // Not already in marketplace
          ->get();

        Log::info('[plans:expire] Found eligible products to list', [
            'plan_id' => $plan->id,
            'user_id' => $user->id,
            'eligible_count' => $eligibleProducts->count(),
        ]);

        $listedCount = 0;

        foreach ($eligibleProducts as $product) {
            try {
                MarketProduct::create([
                    'product_id' => $product->id,
                    'user_id' => $user->id, // Track original plan holder for reference
                    'status' => 'available',
                    'seller_type' => 'platform' // Platform is now selling this
                    // Note: No price is stored - it's calculated dynamically from product.price
                ]);
                $listedCount++;

                Log::info('[plans:expire] Listed product to marketplace', [
                    'product_id' => $product->id,
                    'product_name' => $product->name,
                ]);
                $this->line("Listed product {$product->id} ({$product->name}) to marketplace");
            } catch (\Exception $e) {
                Log::error('[plans:expire] Failed to list product', [
                    'product_id' => $product->id,
                    'error' => $e->getMessage(),
                ]);
                $this->error("Failed to list product {$product->id}: {$e->getMessage()}");
            }
        }

        return $listedCount;
    }
}
