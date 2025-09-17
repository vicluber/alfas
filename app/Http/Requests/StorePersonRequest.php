<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class StorePersonRequest extends FormRequest
{
    public function authorize()
    {
        return true; // Modify for authorization rules
    }

    public function rules()
    {
        return [
            'first_name' => 'required|string|max:255',
            'last_name' => 'required|string|max:255',
            'city_id' => 'nullable|exists:cities,id',
            'state_id' => 'nullable|exists:states,id',
            'neighborhood_id' => 'nullable|exists:neighborhoods,id',
            'business_id' => 'nullable|exists:businesses,id',
            'agency_id' => 'nullable|exists:agencies,id'
        ];
    }
}
