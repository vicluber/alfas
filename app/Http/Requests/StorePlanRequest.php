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
            // user_email represents the invited email address
            'user_email' => 'required|email',
            'invoice_id' => 'nullable|exists:invoices,id',
            'file_id' => 'nullable|exists:files,id|unique:plans,file_id',
            'starting_date' => 'required|date',
            'ending_date' => 'required|date|after_or_equal:starting_date',
            'city_id' => 'nullable|exists:cities,id',
            'active' => 'sometimes|boolean',
        ];
    }
}
