<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;
use App\Http\Resources\FileResource;
use App\Http\Resources\CategoryResource;

class ProductResource extends JsonResource
{
    public function toArray($request)
    {
        return [
            'id' => $this->id,
            'business_id' => $this->business_id,
            'name' => $this->name,
            'description' => $this->description,
            'price' => $this->price,
            'discount' => $this->discount,
            'created_at' => $this->created_at->format('Y-m-d H:i:s'),
            'file' => new FileResource($this->whenLoaded('file')),
            'business' => $this->business ? [
                'id' => $this->business->id,
                'name' => $this->business->name,
                'address' => $this->business->address,
                'city' => $this->business->city ? ['id' => $this->business->city->id, 'name' => $this->business->city->name] : null,
                'state' => $this->business->state ? ['id' => $this->business->state->id, 'name' => $this->business->state->name] : null,
            ] : null,
            'categories' => CategoryResource::collection($this->whenLoaded('categories')),
            // Purchase status (only included when set by controller)
            // Possible values:
            //   'available' - No purchase exists (computed value, NOT in database)
            //   'paid'      - Purchase exists, not yet used (database status)
            //   'used'      - Purchase exists, already consumed (database status)
            'purchase_status' => $this->purchase_status ?? 'available',
            'reference_code' => $this->reference_code ?? null,
            'purchased_at' => $this->purchased_at ?? null,
            'purchase_expires_at' => $this->purchase_expires_at ?? null,
        ];
    }
}
