<?php
namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class UserResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'username' => $this->username,
            'person_id' => $this->person_id,
            'email' => $this->email,
            'email_verified_at' => $this->email_verified_at,
            'role' => $this->role,
            'is_new' => $this->isNew,
            'pays_plan' => $this->pays_plan,
            'created_at' => $this->created_at,
            'updated_at' => $this->updated_at,
            'person' => new PersonResource($this->whenLoaded('person')),
        ];
    }
}
