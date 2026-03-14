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
            'client_price' => 'required|numeric|min:0|max:999999.99',
            'agent_price' => 'required|numeric|min:0|max:999999.99',
            'market_markup' => 'required|numeric|min:0|max:100',
            'minimum_discount_threshold' => 'required|numeric|min:0|max:999999999.99',
            'plan_duration' => 'required|integer|min:1|max:365',
            'marketplace_listing_duration' => 'nullable|integer|min:1|max:3650',
        ];
    }
}
