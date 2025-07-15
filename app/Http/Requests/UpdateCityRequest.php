<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class UpdateCityRequest extends FormRequest
{
    public function authorize()
    {
        return true;
    }

    public function rules()
    {
        // Note: if you route-model-bind City, this route('city') will be the ID
        $cityId = $this->route('city');

        return [
            'name' => 'required|unique:cities,name,' . $cityId . '|max:255',
            'state_id' => 'sometimes|required|exists:states,id',
            'postal_code' => 'sometimes|required|integer',
            'alfa_zone' => 'sometimes|string|max:50',
            'nomenclature' => 'sometimes|integer'
        ];
    }
}
