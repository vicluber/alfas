<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use App\Models\MercadoPagoInvoice;

class Invoice extends Model
{
    use HasFactory;

    protected $fillable = [
        'total_price',
        'invoice_id',
    ];

    public function mercadoPagoInvoice()
    {
        return $this->hasOne(MercadoPagoInvoice::class);
    }

    public function plan()
    {
        return $this->hasOne(Plan::class);
    }
}
