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
                'name' => $this->business->name
            ] : null,
            'categories' => CategoryResource::collection($this->whenLoaded('categories')),
            // Purchase status (only included when set by controller)
            'is_purchased' => $this->is_purchased ?? false,
            'reference_code' => $this->reference_code ?? null,
            'purchased_at' => $this->purchased_at ?? null,
        ];
    }
}
