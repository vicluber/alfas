<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;
use App\Http\Resources\CityResource;
use App\Http\Resources\StateResource;
use App\Http\Resources\BusinessResource;
use App\Http\Resources\AgencyResource;

class PersonResource extends JsonResource
{
    public function toArray($request)
    {
        return [
            'id' => $this->id,
            'first_name' => $this->first_name,
            'last_name' => $this->last_name,
            'mp_alias' => $this->mp_alias,
            'business_id' => $this->business_id,
            'agency_id' => $this->agency_id,
            'city' => new CityResource($this->whenLoaded('city')),
            'state' => new StateResource($this->whenLoaded('state')),
            'business' => new BusinessResource($this->whenLoaded('business')),
            'agency' => new AgencyResource($this->whenLoaded('agency')),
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
