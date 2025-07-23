<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;
use App\Http\Resources\FileResource;

class BusinessResource extends JsonResource
{
    public function toArray($request)
    {
        return [
            'id' => $this->id,
            'name' => $this->name,
            'location' => $this->location,
            'role' => $this->role,
            'products' => ProductResource::collection($this->products),
            'logo' => new FileResource($this->whenLoaded('logo'))
        ];
    }
}
