<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Factories\HasFactory;

class Purchase extends Model
{
    use HasFactory;

    /**
     * Status field values:
     * - 'paid' (default): Product purchased but not yet used/redeemed
     * - 'used': Product already consumed/redeemed by client at business
     *
     * Note: There is no 'available' status in the database - if a product hasn't
     * been purchased, no purchase record exists at all.
     */
    protected $fillable = [
        'user_id',
        'product_id',
        'invoice_id',
        'quantity',
        'total_price',
        'status',
    ];

    public function user()
    {
        return $this->belongsTo(User::class);
    }

    public function product()
    {
        return $this->belongsTo(Product::class);
    }

    public function invoice()
    {
        return $this->belongsTo(Invoice::class);
    }
}
