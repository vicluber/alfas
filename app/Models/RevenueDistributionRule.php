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
        'percentage',
        'is_global_default',
    ];

    protected $casts = [
        'percentage' => 'decimal:2',
        'is_global_default' => 'boolean',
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
    public static function getRulesFor($invoiceType, $alfaModuleId = null)
    {
        // First try to get module-specific rules
        if ($alfaModuleId) {
            $rules = self::forInvoiceType($invoiceType)
                ->forModule($alfaModuleId)
                ->get();
            
            if ($rules->isNotEmpty()) {
                return $rules;
            }
        }

        // Fallback to global defaults
        return self::forInvoiceType($invoiceType)
            ->globalDefaults()
            ->get();
    }

    // Validation helper to ensure percentages sum to 100
    public static function validatePercentageSum($invoiceType, $alfaModuleId = null)
    {
        $rules = self::getRulesFor($invoiceType, $alfaModuleId);
        $totalPercentage = $rules->sum('percentage');
        
        return $totalPercentage == 100;
    }
}
