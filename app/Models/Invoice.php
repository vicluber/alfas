<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use App\Models\MercadoPagoInvoice;

class Invoice extends Model
{
    use HasFactory;

    protected $fillable = [
        'invoice_id',
        'invoice_type',
        'buyer_person_id',
        'seller_person_id',
        'agency_id',
        'plan_id',
        'total_price',
        'total_paid',
        'original_price',
        'business_discount_amount',
        'business_expected_price',
        'platform_markup_amount',
        'payment_status',
        'paid_at',
    ];

    protected $casts = [
        'total_price' => 'decimal:2',
        'total_paid' => 'decimal:2',
        'original_price' => 'decimal:2',
        'business_discount_amount' => 'decimal:2',
        'business_expected_price' => 'decimal:2',
        'platform_markup_amount' => 'decimal:2',
        'paid_at' => 'datetime',
    ];

    // Revenue distribution is NOT triggered from a model event. It must be called by
    // hand, after the plan or purchase rows exist, because the distributor walks
    // invoice -> purchase -> product -> business -> alfa_module to find the module.
    // See PaymentProcessingService and PlanService for the call sites.

    public function mercadoPagoInvoice()
    {
        return $this->hasOne(MercadoPagoInvoice::class);
    }

    public function plan()
    {
        return $this->hasOne(Plan::class);
    }

    public function originPlan()
    {
        return $this->belongsTo(Plan::class, 'plan_id');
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

    public function revenueDistributions()
    {
        return $this->hasMany(RevenueDistribution::class);
    }

    public function agency()
    {
        return $this->belongsTo(Agency::class);
    }
}
