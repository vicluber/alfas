<?php

namespace App\Http\Controllers;

use App\Models\Invoice;
use App\Http\Requests\StoreInvoiceRequest;
use App\Http\Requests\UpdateInvoiceRequest;
use App\Http\Resources\InvoiceResource;
use Illuminate\Http\Request;

class InvoiceController extends Controller
{
    public function index()
    {
        // For agency users, only show their agency's invoices
        if (auth()->user()->role === 'agency_user') {
            $currentPersonId = auth()->user()->person_id;
            $invoices = Invoice::with(['plan.city', 'plan.user.person', 'buyer'])
                ->where('buyer_person_id', $currentPersonId)
                ->where('invoice_type', 'agency_plan_sale')
                ->orderBy('created_at', 'desc')
                ->get();
            
            return InvoiceResource::collection($invoices);
        }
        
        // For admin users, show all invoices
        return InvoiceResource::collection(Invoice::with(['plan.city', 'buyer'])->get());
    }

    public function indexForHost(Request $request)
    {
        $person = $request->user()->person;
        if (!$person) {
            throw new \Exception('No person record found for authenticated user');
        }

        $invoices = Invoice::with(['plan.city', 'buyer'])
            ->where('buyer_person_id', $person->id)
            ->where('invoice_type', 'host_plan_sale')
            ->orderBy('created_at', 'desc')
            ->get();

        return InvoiceResource::collection($invoices);
    }

    public function store(StoreInvoiceRequest $request)
    { 
        $invoice = Invoice::create($request->validated());
        return new InvoiceResource($invoice);
    }

    public function show(Invoice $invoice)
    {
        return new InvoiceResource($invoice);
    }

    public function update(UpdateInvoiceRequest $request, Invoice $invoice)
    {
        $invoice->update($request->validated());
        return new InvoiceResource($invoice);
    }

    public function destroy(Invoice $invoice)
    {
        $invoice->delete();
        return response()->noContent();
    }

}
