<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class UpdateAgencyRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'name' => 'sometimes|required|string|max:255',
            'address' => 'sometimes|required|string|max:255',
            'postal_code' => 'sometimes|required|string|max:20',
            'city_id' => 'sometimes|required|exists:cities,id',
            'state_id' => 'sometimes|required|exists:states,id',
            'company_email' => 'sometimes|required|email',
            'owner_id' => 'sometimes|required|exists:people,id'
        ];
    }
}
