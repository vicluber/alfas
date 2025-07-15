<?php

namespace App\Http\Resources;

use Illuminate\Http\Resources\Json\JsonResource;

class CityResource extends JsonResource
{
    public function toArray($request)
    {
        return [
            'id' => $this->id,
            'name' => $this->name,
            'state_id' => $this->state_id,
            'postal_code' => $this->postal_code,
            'alfa_zone' => $this->alfa_zone,
            'nomenclature' => $this->nomenclature
        ];
    }
}
