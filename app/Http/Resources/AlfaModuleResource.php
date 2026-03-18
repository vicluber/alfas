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
            'market_markup' => $this->market_markup,
            'minimum_discount_threshold' => $this->minimum_discount_threshold,
            'plan_duration' => $this->plan_duration,
            'marketplace_listing_duration' => $this->marketplace_listing_duration,
            'purchase_redemption_days' => $this->purchase_redemption_days,
            'created_at' => $this->created_at,
            'updated_at' => $this->updated_at,
        ];
    }
}
