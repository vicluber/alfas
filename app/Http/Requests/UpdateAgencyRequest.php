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
            'name' => 'sometimes|string|max:255',
            'address' => 'sometimes|nullable|string|max:255',
            'company_email' => 'sometimes|email|max:255',
            'tax_number' => 'sometimes|nullable|string|max:50',
            'city_id' => 'sometimes|nullable|exists:cities,id',
            'state_id' => 'sometimes|nullable|exists:states,id',
            'neighborhood_id' => 'sometimes|nullable|exists:neighborhoods,id',
        ];
    }
}
