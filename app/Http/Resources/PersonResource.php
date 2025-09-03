<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;
use App\Http\Resources\CityResource;
use App\Http\Resources\StateResource;

class PersonResource extends JsonResource
{
    public function toArray($request)
    {
        return [
            'id' => $this->id,
            'first_name' => $this->first_name,
            'last_name' => $this->last_name,
            'address' => $this->address,
            'postal_code' => $this->postal_code,
            'city' => new CityResource($this->whenLoaded('city')),
            'state' => new StateResource($this->whenLoaded('state')),
            'business' => $this->whenLoaded('business'),
            'agency' => $this->whenLoaded('agency'),
            'created_at' => $this->created_at->format('Y-m-d H:i:s'),
            'user' => $this->user ? [
                'id' => $this->user->id,
                'email' => $this->user->email,
                'role' => $this->user->role,
                'has_active_plan' => $this->user->has_active_plan,
                'active_plan' => $this->user->active_plan
            ] : null,
        ];
    }
}
