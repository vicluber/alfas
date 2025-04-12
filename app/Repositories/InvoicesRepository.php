<?php

namespace App\Repositories;

use App\Models\Invoice;
use Illuminate\Support\Collection;

class InvoicesRepository
{
    public function all(): Collection
    {
        return Invoice::all();
    }

    public function find(int $id): ?Invoice
    {
        return Invoice::find($id);
    }

    public function create(array $data): Invoice
    {
        return Invoice::create($data);
    }

    public function update(int $id, array $data): ?Invoice
    {
        $invoice = Invoice::find($id);
        if ($invoice) {
            $invoice->update($data);
        }
        return $invoice;
    }

    public function delete(int $id): bool
    {
        $invoice = Invoice::find($id);
        if ($invoice) {
            return $invoice->delete();
        }
        return false;
    }
}
