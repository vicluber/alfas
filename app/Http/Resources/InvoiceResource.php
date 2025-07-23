<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;
use App\Http\Resources\MercadoPagoInvoiceResource;


class InvoiceResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'invoice_id' => $this->invoice_id,
            'total_price' => $this->total_price,
            'plan' => new PlanResource($this->whenLoaded('plan')),
            'mercadopago' => new MercadoPagoInvoiceResource($this->whenLoaded('mercadoPagoInvoice')),
            'created_at' => $this->created_at,
            'updated_at' => $this->updated_at,
        ];
    }
}
