<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class UpdateBusinessRequest extends FormRequest
{
    public function authorize()
    {
        return true; // Modify for authorization rules
    }

    public function rules()
    {
        return [
            'name' => 'sometimes|string|max:255',
            'tax_number' => 'sometimes|nullable|string|max:50',
            'address' => 'sometimes|string|max:255',
            'postal_code' => 'sometimes|string|max:20',
            'city_id' => 'sometimes|exists:cities,id',
            'state_id' => 'sometimes|exists:states,id',
            'logo_id' => 'nullable|exists:files,id',
        ];
    }
}
