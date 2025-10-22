<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class RevenueDistribution extends Model
{
    use HasFactory;

    protected $fillable = [
        'invoice_id',
        'revenue_distribution_rule_id',
        'receiver_person_id',
        'receiver_role',
        'percentage',
        'amount',
        'status',
        'processed_at',
        'withdrawn_at',
    ];

    protected $casts = [
        'percentage' => 'decimal:2',
        'amount' => 'decimal:2',
        'processed_at' => 'datetime',
        'withdrawn_at' => 'datetime',
    ];

    // Relationships
    public function invoice()
    {
        return $this->belongsTo(Invoice::class);
    }

    public function rule()
    {
        return $this->belongsTo(RevenueDistributionRule::class, 'revenue_distribution_rule_id');
    }

    public function receiverPerson()
    {
        return $this->belongsTo(Person::class, 'receiver_person_id');
    }

    // Scopes
    public function scopePending($query)
    {
        return $query->where('status', 'pending');
    }

    public function scopeProcessed($query)
    {
        return $query->where('status', 'processed');
    }

    public function scopeFailed($query)
    {
        return $query->where('status', 'failed');
    }

    public function scopeForInvoice($query, $invoiceId)
    {
        return $query->where('invoice_id', $invoiceId);
    }

    public function scopeForReceiver($query, $receiverPersonId)
    {
        return $query->where('receiver_person_id', $receiverPersonId);
    }

    public function scopeWithdrawn($query)
    {
        return $query->whereNotNull('withdrawn_at');
    }

    public function scopeNotWithdrawn($query)
    {
        return $query->whereNull('withdrawn_at');
    }

    public function scopeAvailableForCashOut($query, $receiverPersonId)
    {
        return $query->where('receiver_person_id', $receiverPersonId)
                    ->where('status', 'processed')
                    ->whereNull('withdrawn_at');
    }

    // Methods
    public function markAsProcessed()
    {
        $this->update([
            'status' => 'processed',
            'processed_at' => now(),
        ]);
    }

    public function markAsFailed()
    {
        $this->update([
            'status' => 'failed',
        ]);
    }

    public function isPending()
    {
        return $this->status === 'pending';
    }

    public function isProcessed()
    {
        return $this->status === 'processed';
    }

    public function isFailed()
    {
        return $this->status === 'failed';
    }
}
