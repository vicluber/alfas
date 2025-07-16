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
            'owner_id' => 'required|exists:users,id',
            'name' => 'required|string|max:255',
            'location' => 'nullable|string|max:255',
            'role' => 'required|in:service,retail,restaurant,host',
            'logo_id' => 'nullable|exists:files,id',
        ];
    }
}

