<?php
namespace App\Models;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Factories\HasFactory;

class MarketProduct extends Model
{
    use HasFactory;

    protected $fillable = [
        'product_id',
        'user_id',
        'plan_id',
        'status',
        'seller_type',
        'expires_at',
    ];

    protected $casts = [
        'expires_at' => 'datetime',
    ];

    public function product()
    {
        return $this->belongsTo(Product::class);
    }

    public function user()
    {
        return $this->belongsTo(User::class);
    }

    public function plan()
    {
        return $this->belongsTo(Plan::class);
    }

    /**
     * Get the current marketplace price (calculated dynamically from product)
     * This ensures the price always reflects the product's current price,
     * which is critical in high-inflation environments.
     */
    public function getMarketplacePrice(int $quantity = 1): float
    {
        return $this->product->getMarketplacePrice($quantity);
    }

    /**
     * Check if this product is being sold by the platform (after plan expiration)
     */
    public function isSoldByPlatform(): bool
    {
        return $this->seller_type === 'platform';
    }

    /**
     * Check if this product is being sold by a client (manual listing)
     */
    public function isSoldByClient(): bool
    {
        return $this->seller_type === 'client';
    }
}
