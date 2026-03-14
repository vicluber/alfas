<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class AgreementResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'business' => new BusinessResource($this->whenLoaded('business')),
            'agency' => new AgencyResource($this->whenLoaded('agency')),
            'accepted' => (bool) $this->accepted,
            'host_user_email' => $this->whenLoaded('business', fn() => $this->business->people->first()?->user?->email),
            'start_date' => $this->start_date,
            'end_date' => $this->end_date,
            'profil' => $this->profit,
            'created_at' => $this->created_at,
            'updated_at' => $this->updated_at,
        ];
    }
}
