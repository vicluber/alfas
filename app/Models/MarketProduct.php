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
        'price',
        'status',
        'seller_type',
    ];

    public function product()
    {
        return $this->belongsTo(Product::class);
    }

    public function user()
    {
        return $this->belongsTo(User::class);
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
