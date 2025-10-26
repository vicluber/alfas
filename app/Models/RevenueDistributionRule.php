<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class RevenueDistributionRule extends Model
{
    use HasFactory;

    protected $fillable = [
        'invoice_type',
        'alfa_module_id',
        'receiver_role',
        'location_context',
        'geographic_scope',
        'percentage',
        'amount_source',
    ];

    protected $casts = [
        'percentage' => 'decimal:2',
    ];

    // Relationships
    public function alfaModule()
    {
        return $this->belongsTo(AlfaModule::class);
    }

    // Scopes for easy querying
    public function scopeForInvoiceType($query, $invoiceType)
    {
        return $query->where('invoice_type', $invoiceType);
    }

    public function scopeForModule($query, $alfaModuleId)
    {
        return $query->where('alfa_module_id', $alfaModuleId);
    }


    // Static method to get rules for a specific invoice type and module
    public static function getRulesFor($invoiceType, $alfaModuleId, $locationContext = null)
    {
        $query = self::forInvoiceType($invoiceType)->forModule($alfaModuleId);
        if ($locationContext) {
            $query->where('location_context', $locationContext);
        }
        return $query->get();
    }

    // Get all rules for an invoice type and module (includes client/plan/product/null contexts)
    public static function getGeographicRulesFor($invoiceType, $alfaModuleId)
    {
        return self::getRulesFor($invoiceType, $alfaModuleId);
    }

    // Validation helper to ensure percentages sum to 100 per amount_source
    public static function validatePercentageSum($invoiceType, $alfaModuleId, $amountSource = null)
    {
        $query = self::forInvoiceType($invoiceType)->forModule($alfaModuleId);
        
        if ($amountSource) {
            $query->where('amount_source', $amountSource);
        }
        
        $rules = $query->get();
        $totalPercentage = $rules->sum('percentage');
        
        return $totalPercentage == 100;
    }

    // Get rules grouped by amount_source for better distribution logic
    public static function getRulesGroupedByAmountSource($invoiceType, $alfaModuleId)
    {
        $rules = self::getRulesFor($invoiceType, $alfaModuleId);
        return $rules->groupBy('amount_source');
    }

    // Get amount from invoice based on amount_source
    public function getAmountFromInvoice($invoice)
    {
        switch ($this->amount_source) {
            case 'total_paid':
                return $invoice->total_paid ?? $invoice->total_price;
            case 'business_expected_price':
                return $invoice->business_expected_price ?? 0;
            case 'platform_markup_amount':
                return $invoice->platform_markup_amount ?? 0;
            case 'subtotal':
                return $invoice->subtotal ?? 0;
            case 'tax_amount':
                return $invoice->tax_amount ?? 0;
            case 'business_discount_amount':
                return $invoice->business_discount_amount ?? 0;
            case 'original_price':
                return $invoice->original_price ?? 0;
            default:
                return $invoice->total_paid ?? $invoice->total_price;
        }
    }
}
