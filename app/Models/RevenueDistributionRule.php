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

    // Validation helper to ensure percentages sum to 100
    public static function validatePercentageSum($invoiceType, $alfaModuleId)
    {
        $rules = self::getRulesFor($invoiceType, $alfaModuleId);
        $totalPercentage = $rules->sum('percentage');
        
        return $totalPercentage == 100;
    }
}
