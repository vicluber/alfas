<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class MercadoPagoInvoiceResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'invoice_id' => $this->invoice_id,
            'payment_id' => $this->payment_id,
            'status' => $this->status,
            'status_detail' => $this->status_detail,
            'payment_type_id' => $this->payment_type_id,
            'payment_method_id' => $this->payment_method_id,
            'preference_id' => $this->preference_id,
            'external_reference' => $this->external_reference,
        ];
    }
}
