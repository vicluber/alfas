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
        'receiver_source',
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

    // Get amount from invoice based on amount_source.
    // Returns the column the rule actually names. No substitution: a rule that says
    // total_paid must get total_paid, or the distribution is wrong and we want to know.
    public function getAmountFromInvoice($invoice)
    {
        return match ($this->amount_source) {
            'total_paid' => $invoice->total_paid,
            'business_expected_price' => $invoice->business_expected_price,
            'platform_markup_amount' => $invoice->platform_markup_amount,
            default => throw new \Exception(
                "Rule {$this->id} has an unknown amount_source '{$this->amount_source}'"
            ),
        };
    }
}
