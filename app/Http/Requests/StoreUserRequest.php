<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class StoreUserRequest extends FormRequest
{
    /**
     * Determine if the user is authorized to make this request.
     */
    public function authorize(): bool
    {
        return false;
    }

    /**
     * Get the validation rules that apply to the request.
     *
     * @return array<string, \Illuminate\Contracts\Validation\ValidationRule|array<mixed>|string>
     */
    public function rules(): array
    {
        return [
            'username' => 'required|string|max:255|unique:users',
            
            'email' => 'required|string|email|max:255|unique:users',
            'password' => 'required|string|min:6',
            
            'first_name' => 'required|string|max:255',
            'last_name' => 'required|string|max:255',
            
            'state_id' => 'sometimes|integer|exists:states,id',
            'city_id' => 'sometimes|integer|exists:cities,id',

            'postal_code' => 'sometimes|string|max:255',
            'address' => 'sometimes|string|max:255',

            'tax_number' => 'required|string|max:20',
            
            'role' => 'nullable|string|in:admin,tourist,agency_user,host_user,business_user,external_user',

            'is_new' => 'sometimes|boolean',
        ];
    }
}
