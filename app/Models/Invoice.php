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
        'business_expected_amount',
        'platform_markup_amount',
        'distribution_type',
        'invoice_id',
        'buyer_person_id',
        'seller_person_id',
        'invoice_type',
    ];

    protected $casts = [
        'total_price' => 'decimal:2',
        'business_expected_amount' => 'decimal:2',
        'platform_markup_amount' => 'decimal:2',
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
}
