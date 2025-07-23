<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class MercadoPagoInvoice extends Model
{
    use HasFactory;

    protected $fillable = [
        'invoice_id',
        'payment_id',
        'status',
        'status_detail',
        'payment_type_id',
        'payment_method_id',
        'preference_id',
        'external_reference',
    ];

    public function invoice()
    {
        return $this->belongsTo(Invoice::class);
    }
}
