<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class StoreBusinessRequest extends FormRequest
{
    public function authorize()
    {
        return true; // Modify for authorization rules
    }

    public function rules()
    {
        return [
            'name' => 'required|string|max:255',
            'company_email' => 'nullable|string|email|max:255',
            'address' => 'nullable|string|max:255',
            'tax_number' => 'nullable|string|max:50',
            'city_id' => 'nullable|exists:cities,id',
            'state_id' => 'nullable|exists:states,id',
            'neighborhood_id' => 'nullable|exists:neighborhoods,id',
            'logo_id' => 'nullable|exists:files,id',
        ];
    }
}
