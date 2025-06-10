<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class StorePlanRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'user_id' => 'nullable|exists:users,id',
            'invoice_id' => 'nullable|exists:invoices,id',
            'email' => 'required|email',
            'starting_date' => 'required|date',
            'ending_date' => 'required|date|after_or_equal:starting_date',
            'city_id' => 'nullable|exists:cities,id',
            'active' => 'sometimes|boolean',
        ];
    }
}
