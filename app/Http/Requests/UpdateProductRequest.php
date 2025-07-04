<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class UpdateProductRequest extends FormRequest
{
    public function authorize()
    {
        return true;
    }

    protected function prepareForValidation()
    {
        $user = auth()->user();
        if ($user && $user->hasRole('business_user')) {
            $this->merge([
                'business_id' => $user->person->business_id,
            ]);
        }
    }
    
    public function rules(): array
    {
        return [
            'name' => 'sometimes|required|string|max:255',
            'description' => 'sometimes|nullable|string',
            'price' => 'sometimes|required|numeric|min:0',
            'discount_price' => 'sometimes|nullable|numeric|min:0|lt:price',
            'file' => 'sometimes|nullable|array',
        ];
    }
}