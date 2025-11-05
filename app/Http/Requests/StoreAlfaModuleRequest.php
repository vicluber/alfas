<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class StoreAlfaModuleRequest extends FormRequest
{
    public function authorize()
    {
        return true;
    }

    public function rules()
    {
        return [
            'name' => 'required|unique:alfa_modules,name|max:255',
            'client_price' => 'nullable|numeric|min:0|max:999999.99',
            'agent_price' => 'nullable|numeric|min:0|max:999999.99',
            'first_market_markup' => 'nullable|numeric|min:0|max:100',
            'second_market_markup' => 'nullable|numeric|min:0|max:100',
            'minimum_discount_threshold' => 'required|numeric|min:0|max:999999999.99',
            'plan_duration' => 'nullable|integer|min:1|max:365',
        ];
    }
}
