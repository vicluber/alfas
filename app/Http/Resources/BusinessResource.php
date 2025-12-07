<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;
use App\Http\Resources\FileResource;
use App\Http\Resources\CityResource;
use App\Http\Resources\StateResource;
use App\Http\Resources\PersonResource;
use App\Http\Resources\ProductResource;
use App\Http\Resources\AlfaModuleResource;

class BusinessResource extends JsonResource
{
    public function toArray($request)
    {
        return [
            'id' => $this->id,
            'name' => $this->name,
            'company_email' => $this->company_email,
            'address' => $this->address,
            'city' => new CityResource($this->whenLoaded('city')),
            'state' => new StateResource($this->whenLoaded('state')),
            'neighborhood' => $this->whenLoaded('neighborhood', function() {
                return $this->neighborhood ? [
                    'id' => $this->neighborhood->id,
                    'name' => $this->neighborhood->name,
                ] : null;
            }),
            'tax_number' => $this->tax_number,
            'products' => ProductResource::collection($this->products),
            'logo' => new FileResource($this->whenLoaded('logo')),
            'people' => PersonResource::collection($this->whenLoaded('people')),
            'alfa_module_id' => $this->alfa_module_id,
            'alfa_module' => new AlfaModuleResource($this->whenLoaded('alfaModule')),
            'created_at' => $this->created_at,
            'updated_at' => $this->updated_at,
        ];
    }
}
