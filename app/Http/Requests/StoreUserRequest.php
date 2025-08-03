<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rules\Password;

class StoreUserRequest extends FormRequest
{
    /**
     * Determine if the user is authorized to make this request.
     */
    public function authorize(): bool
    {
        return true;
    }

    /**
     * Get the validation rules that apply to the request.
     *
     * @return array<string, \Illuminate\Contracts\Validation\ValidationRule|array<mixed>|string>
     */
    public function rules(): array
    {
        return [
            'username' => 'sometimes|nullable|string|max:255|unique:users',
            
            'email' => 'required|string|email|max:255|unique:users',
            'password' => ['required', 'string', Password::min(8)->mixedCase()->numbers()->symbols()],
            
            'first_name' => 'required|string|max:255',
            'last_name' => 'required|string|max:255',
            
            'state_id' => 'nullable|integer|exists:states,id',
            'city_id' => 'nullable|integer|exists:cities,id',

            'postal_code' => 'nullable|string|max:255',
            'address' => 'nullable|string|max:255',
            
            'role' => 'nullable|string|in:admin,tourist,agency_user,host_user,business_user,external_user',

            'is_new' => 'sometimes|boolean',
        ];
    }
}
