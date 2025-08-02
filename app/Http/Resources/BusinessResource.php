<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;
use App\Http\Resources\FileResource;
use App\Http\Resources\CityResource;
use App\Http\Resources\StateResource;

class BusinessResource extends JsonResource
{
    public function toArray($request)
    {
        return [
            'id' => $this->id,
            'name' => $this->name,
            'address' => $this->address,
            'postal_code' => $this->postal_code,
            'city' => new CityResource($this->whenLoaded('city')),
            'state' => new StateResource($this->whenLoaded('state')),
            'role' => $this->role,
            'tax_number' => $this->tax_number,
            'products' => ProductResource::collection($this->products),
            'logo' => new FileResource($this->whenLoaded('logo'))
        ];
    }
}
