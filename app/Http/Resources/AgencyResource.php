<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;
use App\Http\Resources\AlfaModuleResource;

class AgencyResource extends JsonResource
{
    public function toArray($request)
    {
        return [
            'id' => $this->id,
            'name' => $this->name,
            'company_email' => $this->company_email,
            'address' => $this->address,
            'tax_number' => $this->tax_number,
            'city' => $this->city ? [
                'id' => $this->city->id,
                'name' => $this->city->name,
            ] : null,
            'state' => $this->state ? [
                'id' => $this->state->id,
                'name' => $this->state->name,
            ] : null,
            'neighborhood' => $this->neighborhood ? [
                'id' => $this->neighborhood->id,
                'name' => $this->neighborhood->name,
            ] : null,
            'owner' => $this->owner ? [
                'id' => $this->owner->id,
                'first_name' => $this->owner->first_name,
                'last_name' => $this->owner->last_name,
            ] : null,
            'alfa_module_id' => $this->alfa_module_id,
            'alfa_module' => $this->whenLoaded('alfaModule', function () {
                return new AlfaModuleResource($this->alfaModule);
            }),
            'created_at' => $this->created_at->format('Y-m-d H:i:s'),
        ];
    }
}
