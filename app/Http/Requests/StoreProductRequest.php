<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class StoreProductRequest extends FormRequest
{
    public function authorize()
    {
        return true; // Modify for authorization rules
    }

    /**
     * Prepare the data for validation.
     *
     * @return void
     */
    protected function prepareForValidation()
    {
        $user = auth()->user();
        if ($user && $user->hasRole('business_user')) {
            $this->merge([
                'business_id' => $user->person->business_id,
            ]);
        }
    }

    public function rules()
    {
        return [
            'business_id' => 'required|exists:businesses,id',
            'name' => 'required|string|max:255',
            'description' => 'nullable|string',
            'price' => 'required|numeric|min:0',
            'discount_price' => 'required|numeric|min:0|lt:price',
            'file' => 'required|array',
        ];
    }
}
