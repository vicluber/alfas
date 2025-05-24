<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class UpdateStateRequest extends FormRequest
{
    public function authorize()
    {
        return true;
    }

    public function rules()
    {
        $stateId = $this->route('state');
        return [
            'name' => 'sometimes|required|string|max:50',
            'iso31662_code' => 'sometimes|required|string|max:4|unique:states,iso31662_code,' . $stateId,
        ];
    }
}
