<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use App\Models\File;
use App\Models\MarketProduct;

class Product extends Model
{
    use HasFactory;

    protected $fillable = ['business_id', 'name', 'description', 'price', 'discount', 'file_id', 'alfa_module_id'];

    public function business()
    {
        return $this->belongsTo(Business::class);
    }

    public function file()
    {
        return $this->belongsTo(File::class);
    }

    public function marketProducts()
    {
        return $this->hasMany(MarketProduct::class);
    }

    public function alfaModule()
    {
        return $this->belongsTo(AlfaModule::class);
    }

    public function purchases()
    {
        return $this->hasMany(Purchase::class);
    }

    /**
     * Many-to-many relationship with categories
     */
    public function categories()
    {
        return $this->belongsToMany(Category::class)
                    ->withTimestamps();
    }

    /**
     * Calculate the final price after applying discount
     * 
     * @return float
     */
    public function getDiscountedPrice(): float
    {
        $originalPrice = (float) $this->price;
        $discountPercent = (float) $this->discount;
        
        return $originalPrice * (1 - $discountPercent / 100);
    }

    /**
     * Calculate total price for given quantity
     * 
     * @param int $quantity
     * @return float
     */
    public function getTotalPrice(int $quantity = 1): float
    {
        return $this->getDiscountedPrice() * $quantity;
    }

    /**
     * Calculate marketplace price with platform markup
     * Platform takes a percentage of the original discount
     */
    public function getMarketplacePrice(int $quantity = 1): float
    {
        $originalPrice = (float) $this->price;
        $businessDiscount = (float) $this->discount; // e.g., 50%
        
        // Get platform markup from alfa module
        $alfaModule = $this->business->alfa_module ?? \App\Models\AlfaModule::first();
        $platformMarkup = (float) ($alfaModule->market_markup ?? 50.00); // e.g., 50%
        
        // Platform takes platformMarkup% of the business discount
        $platformDiscountReduction = ($businessDiscount * $platformMarkup / 100);
        
        // Final marketplace discount is reduced by platform markup
        $marketplaceDiscount = $businessDiscount - $platformDiscountReduction;
        
        // Calculate what client pays (marketplace discount applied)
        $clientPrice = $originalPrice * (1 - $marketplaceDiscount / 100);
        
        return $clientPrice * $quantity;
    }
}
