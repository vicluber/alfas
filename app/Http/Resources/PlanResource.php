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
            'invoice_id' => $this->invoice_id,
            'file' => new FileResource($this->whenLoaded('file')),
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
