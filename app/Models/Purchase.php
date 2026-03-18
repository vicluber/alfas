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
     * - 'expired': Redemption window passed without the client using it
     */
    protected $fillable = [
        'user_id',
        'product_id',
        'invoice_id',
        'quantity',
        'total_price',
        'status',
        'expires_at',
    ];

    protected $casts = [
        'expires_at' => 'datetime',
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
