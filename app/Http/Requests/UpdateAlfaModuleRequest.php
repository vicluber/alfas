<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class UpdateAlfaModuleRequest extends FormRequest
{
    public function authorize()
    {
        return true;
    }

    public function rules()
    {
        return [
            'name' => 'required|max:255|unique:alfa_modules,name,' . $this->route('alfa_module'),
            'price' => 'required|numeric|min:0|max:999999.99',
            'market_markup' => 'required|numeric|min:0|max:100',
        ];
    }
}
