<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;
use App\Http\Resources\FileResource;

class PlanResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'user_email' => $this->user_email,
            'user_name' => $this->whenLoaded('user', fn() => trim(($this->user->person->first_name ?? '') . ' ' . ($this->user->person->last_name ?? '')) ?: null),
            'invoice_id' => $this->invoice_id,
            'file' => new FileResource($this->whenLoaded('file')),
            'token' => $this->token,
            'active' => $this->active,
            'starting_at' => $this->starting_at,
            'ending_at' => $this->ending_at,
            'created_at' => $this->created_at,
            'updated_at' => $this->updated_at,
            'acquisition_method' => $this->acquisition_method,
            'alfa_module_id' => $this->alfa_module_id,
            'alfa_module' => $this->whenLoaded('alfaModule'),
            'city_id' => $this->city_id,
            'city' => $this->whenLoaded('city'),
            'neighborhood_id' => $this->neighborhood_id,
            'neighborhood' => $this->whenLoaded('neighborhood'),
        ];
    }
}
