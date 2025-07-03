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
            'agency_id' => 'required|exists:agencies,id',
            'total_price' => 'required|numeric|min:0',
            'invoice_id' => 'required|string|max:255|unique:invoices,invoice_id',
            'file_id' => 'required|exists:files,id|unique:invoices,file_id',
        ];
    }
}
