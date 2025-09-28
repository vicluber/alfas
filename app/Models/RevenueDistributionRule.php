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
        'requires_geographic_match',
        'percentage',
        'is_global_default',
    ];

    protected $casts = [
        'percentage' => 'decimal:2',
        'is_global_default' => 'boolean',
        'requires_geographic_match' => 'boolean',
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

    public function scopeGlobalDefaults($query)
    {
        return $query->where('is_global_default', true);
    }

    // Static method to get rules for a specific invoice type and module
    public static function getRulesFor($invoiceType, $alfaModuleId = null, $locationContext = null)
    {
        // First try to get module-specific rules
        if ($alfaModuleId) {
            $query = self::forInvoiceType($invoiceType)->forModule($alfaModuleId);
            if ($locationContext) {
                $query->where('location_context', $locationContext);
            }
            $rules = $query->get();
            if ($rules->isNotEmpty()) {
                return $rules;
            }
        }

        // Fallback to global defaults
        $query = self::forInvoiceType($invoiceType)->globalDefaults();
        if ($locationContext) {
            $query->where('location_context', $locationContext);
        }
        return $query->get();
    }

    // Get all rules for an invoice type (module-specific or fallback globals)
    public static function getGeographicRulesFor($invoiceType, $alfaModuleId = null)
    {
        // Return the complete set (includes client/plan/product/null contexts)
        return self::getRulesFor($invoiceType, $alfaModuleId);
    }

    // Validation helper to ensure percentages sum to 100
    public static function validatePercentageSum($invoiceType, $alfaModuleId = null)
    {
        $rules = self::getRulesFor($invoiceType, $alfaModuleId);
        $totalPercentage = $rules->sum('percentage');
        
        return $totalPercentage == 100;
    }
}
