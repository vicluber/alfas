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
        'buyer_person_id',
        'seller_person_id',
        'invoice_type',
    ];

    public function mercadoPagoInvoice()
    {
        return $this->hasOne(MercadoPagoInvoice::class);
    }

    public function plan()
    {
        return $this->hasOne(Plan::class);
    }

    public function buyer()
    {
        return $this->belongsTo(Person::class, 'buyer_person_id');
    }

    public function seller()
    {
        return $this->belongsTo(Person::class, 'seller_person_id');
    }

    public function purchases()
    {
        return $this->hasMany(Purchase::class);
    }
}
