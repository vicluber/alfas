<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use App\Models\MercadoPagoInvoice;
use App\Services\RevenueDistributionService;

class Invoice extends Model
{
    use HasFactory;

    protected $fillable = [
        'total_price',
        'total_paid',
        'original_price',
        'business_discount_rate',
        'business_discount_amount',
        'business_expected_price',
        'platform_markup_rate',
        'platform_markup_amount',
        'marketplace_discount_rate',
        'marketplace_discount_amount',
        'business_net_amount',
        'platform_fee_amount',
        'status',
        'payment_status',
        'issue_date',
        'due_date',
        'paid_at',
        'cancelled_at',
        'refunded_at',
        'refund_reason',
        'external_reference',
        'description',
        'service_period_start',
        'service_period_end',
        'business_id',
        'agency_id',
        'plan_id',
        'currency',
        'subtotal',
        'tax_rate',
        'tax_amount',
        'billing_city_id',
        'service_city_id',
        'tax_compliant',
        'invoice_number',
        'fiscal_document_type',
        'sent_at',
        'viewed_at',
        'reminder_count',
        'last_reminder_at',
        'payment_reminder_enabled',
        'invoice_id',
        'buyer_person_id',
        'seller_person_id',
        'invoice_type',
    ];

    protected $casts = [
        'total_price' => 'decimal:2',
        'total_paid' => 'decimal:2',
        'original_price' => 'decimal:2',
        'business_discount_rate' => 'decimal:2',
        'business_discount_amount' => 'decimal:2',
        'business_expected_price' => 'decimal:2',
        'platform_markup_rate' => 'decimal:2',
        'platform_markup_amount' => 'decimal:2',
        'marketplace_discount_rate' => 'decimal:2',
        'marketplace_discount_amount' => 'decimal:2',
        'business_net_amount' => 'decimal:2',
        'platform_fee_amount' => 'decimal:2',
        'subtotal' => 'decimal:2',
        'tax_rate' => 'decimal:2',
        'tax_amount' => 'decimal:2',
        'issue_date' => 'date',
        'due_date' => 'date',
        'paid_at' => 'datetime',
        'cancelled_at' => 'datetime',
        'refunded_at' => 'datetime',
        'service_period_start' => 'date',
        'service_period_end' => 'date',
        'sent_at' => 'datetime',
        'viewed_at' => 'datetime',
        'last_reminder_at' => 'datetime',
        'tax_compliant' => 'boolean',
        'payment_reminder_enabled' => 'boolean',
    ];

    // Boot method to automatically trigger revenue distribution
    // NOTE: Disabled because revenue distribution should be called manually 
    // after all related entities (plans, purchases) are created
    // protected static function booted()
    // {
    //     static::created(function ($invoice) {
    //         // Automatically create revenue distribution when invoice is created
    //         $revenueService = new RevenueDistributionService();
    //         $revenueService->distributeRevenue($invoice);
    //     });
    // }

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

    public function business()
    {
        return $this->belongsTo(Business::class);
    }

    public function agency()
    {
        return $this->belongsTo(Agency::class);
    }

    public function billingCity()
    {
        return $this->belongsTo(City::class, 'billing_city_id');
    }

    public function serviceCity()
    {
        return $this->belongsTo(City::class, 'service_city_id');
    }

    // Helper methods
    public function hasRevenueDistribution()
    {
        return $this->revenueDistributions()->exists();
    }

    public function getTotalDistributedAmount()
    {
        return $this->revenueDistributions()->sum('amount');
    }

    public function getDistributionSummary()
    {
        $revenueService = new RevenueDistributionService();
        return $revenueService->getDistributionSummary($this);
    }

    // Financial breakdown helper methods
    public function isMarketplacePurchase()
    {
        return $this->invoice_type === 'marketplace_product_purchase';
    }

    public function isPaid()
    {
        return $this->payment_status === 'completed' || $this->status === 'paid';
    }

    public function isOverdue()
    {
        return $this->due_date && $this->due_date->isPast() && !$this->isPaid();
    }

    public function getEffectiveDiscountPercentage()
    {
        if ($this->original_price && $this->total_paid) {
            return (($this->original_price - $this->total_paid) / $this->original_price) * 100;
        }
        return 0;
    }

    public function getBusinessRevenue()
    {
        return $this->business_net_amount ?? $this->business_expected_price ?? $this->total_paid;
    }

    public function getPlatformRevenue()
    {
        return $this->platform_fee_amount ?? $this->platform_markup_amount ?? 0;
    }

    public function getTotalWithTax()
    {
        return ($this->subtotal ?? $this->total_paid ?? 0) + ($this->tax_amount ?? 0);
    }
}
