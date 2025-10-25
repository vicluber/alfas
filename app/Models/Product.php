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

    public function marketProduct()
    {
        return $this->hasOne(MarketProduct::class);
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
}
