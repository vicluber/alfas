<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class UpdateInvoiceRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'user_id' => 'sometimes|exists:users,id',
            'agency_id' => 'sometimes|exists:agencies,id',
            'total_price' => 'sometimes|numeric|min:0',
            'invoice_id' => 'sometimes|string|max:255|unique:invoices,invoice_id,' . $this->invoice->id,
        ];
    }
}
