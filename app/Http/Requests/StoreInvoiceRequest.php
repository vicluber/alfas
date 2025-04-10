<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class StoreInvoiceRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'user_id' => 'required|exists:users,id',
            'agency_id' => 'required|exists:agencies,id',
            'total_price' => 'required|numeric|min:0',
            'invoice_id' => 'required|string|max:255|unique:invoices,invoice_id',
        ];
    }
}
