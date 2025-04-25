<?php

namespace App\Http\Controllers;

use App\Models\Invoice;
use App\Http\Requests\StoreInvoiceRequest;
use App\Http\Requests\UpdateInvoiceRequest;
use App\Http\Resources\InvoiceResource;

class InvoiceController extends Controller
{
    public function index()
    {
        $invoices = Invoice::with(['person', 'agency'])->get();
        return InvoiceResource::collection($invoices);
    }

    public function store(StoreInvoiceRequest $request)
    {   
        dd($request->all());
        $invoice = Invoice::create($request->validated());
        return new InvoiceResource($invoice->load(['person', 'agency']));
    }

    public function show(Invoice $invoice)
    {
        return new InvoiceResource($invoice->load(['person', 'agency']));
    }

    public function update(UpdateInvoiceRequest $request, Invoice $invoice)
    {
        $invoice->update($request->validated());
        return new InvoiceResource($invoice->load(['person', 'agency']));
    }

    public function destroy(Invoice $invoice)
    {
        $invoice->delete();
        return response()->noContent();
    }

    public function getByAgency($agencyId)
    {
        $invoices = Invoice::where('agency_id', $agencyId)
            ->with(['person', 'agency'])
            ->get();

        return InvoiceResource::collection($invoices);
    }
}
