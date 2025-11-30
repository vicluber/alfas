<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class RevenueDistributionResource extends JsonResource
{
    /**
     * Transform the resource into an array.
     */
    public function toArray(Request $request): array
    {
        $invoice = $this->whenLoaded('invoice');
        $rule = $this->whenLoaded('rule');
        $receiverName = $this->receiver_role === 'platform'
            ? 'Alfas'
            : ($this->receiverPerson
                ? trim(($this->receiverPerson->first_name ?? '') . ' ' . ($this->receiverPerson->last_name ?? ''))
                : null);

        return [
            'id' => $this->id,
            'invoice_id' => $this->invoice_id,
            'invoice_type' => $invoice->invoice_type ?? null,
            'invoice_number' => $invoice->invoice_number ?? null,
            'receiver_role' => $this->receiver_role,
            'receiver_person_id' => $this->receiver_person_id,
            'receiver_name' => $receiverName,
            'percentage' => (float) $this->percentage,
            'amount' => (float) $this->amount,
            'status' => $this->status,
            'processed_at' => $this->processed_at,
            'withdrawn_at' => $this->withdrawn_at,
            'created_at' => $this->created_at,
            'rule' => $rule ? [
                'id' => $rule->id,
                'invoice_type' => $rule->invoice_type,
                'receiver_role' => $rule->receiver_role,
                'amount_source' => $rule->amount_source,
                'alfa_module' => $rule->alfaModule ? [
                    'id' => $rule->alfaModule->id,
                    'name' => $rule->alfaModule->name,
                ] : null,
            ] : null,
            'buyer' => $invoice ? [
                'id' => $invoice->buyer_person_id,
                'name' => $invoice->buyer ? trim(($invoice->buyer->first_name ?? '') . ' ' . ($invoice->buyer->last_name ?? '')) : null,
            ] : null,
            'seller' => $invoice ? [
                'id' => $invoice->seller_person_id,
                'name' => $invoice->seller ? trim(($invoice->seller->first_name ?? '') . ' ' . ($invoice->seller->last_name ?? '')) : null,
            ] : null,
            'totals' => $invoice ? [
                'total_paid' => (float) ($invoice->total_paid ?? 0),
                'business_expected_price' => (float) ($invoice->business_expected_price ?? 0),
                'platform_markup_amount' => (float) ($invoice->platform_markup_amount ?? 0),
            ] : null,
        ];
    }
}
