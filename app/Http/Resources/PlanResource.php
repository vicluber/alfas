<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class PlanResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'user_id' => $this->user_id,
            'invoice_id' => $this->invoice_id,
            'email' => $this->email,
            'token' => $this->token,
            'active' => $this->active,
            'starting_date' => $this->starting_date,
            'ending_date' => $this->ending_date,
            'created_at' => $this->created_at,
            'updated_at' => $this->updated_at,
            'city' => $this->city
        ];
    }
}
