<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class StoreAgencyRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'name' => 'required|string|max:255',
            'address' => 'required|string|max:255',
            'postal_code' => 'required|string|max:20',
            'city_id' => 'required|exists:cities,id',
            'state_id' => 'required|exists:states,id',
            'company_email' => 'required|email',
            'owner_id' => 'required|exists:people,id'
        ];
    }
}
