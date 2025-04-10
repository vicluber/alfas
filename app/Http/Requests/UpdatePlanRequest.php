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
            'user_id' => 'sometimes|required|exists:users,id',
            'invoice_id' => 'sometimes|required|exists:invoices,id',
            'starting_date' => 'sometimes|required|date',
            'ending_date' => 'sometimes|required|date|after_or_equal:starting_date',
        ];
    }
}
