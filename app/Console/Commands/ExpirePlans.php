<?php

namespace App\Console\Commands;

use Illuminate\Console\Command;
use App\Models\User;
use App\Models\Plan;
use App\Models\Product;
use App\Models\MarketProduct;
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
