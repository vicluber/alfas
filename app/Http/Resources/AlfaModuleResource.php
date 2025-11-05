<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class AlfaModuleResource extends JsonResource
{
    public function toArray($request)
    {
        return [
            'id' => $this->id,
            'name' => $this->name,
            'client_price' => $this->client_price,
            'agent_price' => $this->agent_price,
            'first_market_markup' => $this->first_market_markup,
            'second_market_markup' => $this->second_market_markup,
            'minimum_discount_threshold' => $this->minimum_discount_threshold,
            'plan_duration' => $this->plan_duration,
            'created_at' => $this->created_at,
            'updated_at' => $this->updated_at,
        ];
    }
}
