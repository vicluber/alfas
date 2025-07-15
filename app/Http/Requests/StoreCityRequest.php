<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class StoreCityRequest extends FormRequest
{
    public function authorize()
    {
        return true;
    }

    public function rules()
    {
        return [
            'name' => 'required|unique:cities,name|max:255',
            'state_id' => 'required|exists:states,id',
            'postal_code' => 'required|integer',
            'alfa_zone' => 'sometimes|string|max:50',
            'nomenclature' => 'sometimes|integer'
        ];
    }
}
