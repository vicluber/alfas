<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class UpdatePlanRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            // user_email is an email address
            'user_email' => 'sometimes|required|email',
            'invoice_id' => 'sometimes|nullable|exists:invoices,id',
            'file_id' => 'sometimes|nullable|exists:files,id|unique:plans,file_id,' . $this->plan->id,
            'starting_date' => 'sometimes|required|date',
            'ending_date' => 'sometimes|required|date|after_or_equal:starting_date',
            'city_id' => 'sometimes|nullable|exists:cities,id',
            'active' => 'sometimes|boolean',
        ];
    }
}
