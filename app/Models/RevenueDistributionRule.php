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
        // First try to get module-specific rules with location context
        if ($alfaModuleId) {
            $query = self::forInvoiceType($invoiceType)->forModule($alfaModuleId);
            
            if ($locationContext) {
                $query->where('location_context', $locationContext);
            } else {
                $query->whereNull('location_context');
            }
            
            $rules = $query->get();
            
            if ($rules->isNotEmpty()) {
                return $rules;
            }
        }

        // Fallback to global defaults with location context
        $query = self::forInvoiceType($invoiceType)->globalDefaults();
        
        if ($locationContext) {
            $query->where('location_context', $locationContext);
        } else {
            $query->whereNull('location_context');
        }
        
        return $query->get();
    }

    // Get all geographic rules for an invoice type (both client and plan locations)
    public static function getGeographicRulesFor($invoiceType, $alfaModuleId = null)
    {
        $clientRules = self::getRulesFor($invoiceType, $alfaModuleId, 'client_location');
        $planRules = self::getRulesFor($invoiceType, $alfaModuleId, 'plan_location');
        $productRules = self::getRulesFor($invoiceType, $alfaModuleId, 'product_location');
        $standardRules = self::getRulesFor($invoiceType, $alfaModuleId, null);
        
        // Only include non-global-default standard rules for geographic distribution
        $nonGlobalStandardRules = $standardRules->where('is_global_default', false);
        
        return collect()
            ->merge($clientRules)
            ->merge($planRules)
            ->merge($productRules)
            ->merge($nonGlobalStandardRules);
    }

    // Validation helper to ensure percentages sum to 100
    public static function validatePercentageSum($invoiceType, $alfaModuleId = null)
    {
        $rules = self::getRulesFor($invoiceType, $alfaModuleId);
        $totalPercentage = $rules->sum('percentage');
        
        return $totalPercentage == 100;
    }
}
