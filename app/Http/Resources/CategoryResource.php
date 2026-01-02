<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class CategoryResource extends JsonResource
{
    /**
     * Transform the resource into an array.
     *
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'name' => $this->name,
            'slug' => $this->slug,
            'description' => $this->description,
            'color' => $this->color,
            'icon' => $this->icon,
            'is_active' => $this->is_active,
            'alfa_module_id' => $this->alfa_module_id,
            'alfa_module' => $this->whenLoaded('alfaModule', function () {
                return [
                    'id' => $this->alfaModule->id,
                    'name' => $this->alfaModule->name,
                ];
            }),
            'created_at' => $this->created_at ? $this->created_at->format('Y-m-d H:i:s') : null,
            'updated_at' => $this->updated_at ? $this->updated_at->format('Y-m-d H:i:s') : null,
            'products_count' => $this->whenLoaded('products', function () {
                return $this->products->count();
            }),
            'products' => ProductResource::collection($this->whenLoaded('products'))
        ];
    }
}
