<?php

namespace App\Http\Controllers;

use App\Models\Purchase;
use App\Models\Invoice;
use Illuminate\Support\Str;
use App\Http\Requests\StorePurchaseRequest;
use App\Http\Requests\UpdatePurchaseRequest;
use App\Http\Resources\PurchaseResource;
use App\Services\MercadoPagoService;

class PurchaseController extends Controller
{
    protected MercadoPagoService $mercadoPago;

    public function __construct(MercadoPagoService $mercadoPago)
    {
        $this->mercadoPago = $mercadoPago;
    }
    public function index()
    {
        return PurchaseResource::collection(
            Purchase::with(['user', 'product', 'invoice'])->get()
        );
    }

    public function store(StorePurchaseRequest $request)
    {
        $data = $request->validated();
        if (empty($data['user_id'])) {
            $data['user_id'] = auth()->id();
        }

        if (empty($data['invoice_id'])) {
            $agencyId = auth()->user()?->person?->agency_id;
            $invoice = Invoice::create([
                'agency_id' => $agencyId,
                'total_price' => $data['total_price'],
                'invoice_id' => 'INV-' . Str::upper(Str::random(8)),
            ]);
            $data['invoice_id'] = $invoice->id;
        }

        $purchase = Purchase::create($data);
        return new PurchaseResource($purchase->load(['user', 'product', 'invoice']));
    }

    public function storeWithMercadoPago(StorePurchaseRequest $request)
    {
        $data = $request->validated();
        if (empty($data['user_id'])) {
            $data['user_id'] = auth()->id();
        }

        if (empty($data['invoice_id'])) {
            $agencyId = auth()->user()?->person?->agency_id;
            $invoice = Invoice::create([
                'agency_id' => $agencyId,
                'total_price' => $data['total_price'],
                'invoice_id' => 'INV-' . Str::upper(Str::random(8)),
            ]);
            $data['invoice_id'] = $invoice->id;
        }

        $purchase = Purchase::create($data);
        $preference = $this->mercadoPago->createPreference($purchase, $purchase->product);

        $paymentUrl = $preference?->init_point ?? $preference?->sandbox_init_point;

        if (!$request->expectsJson()) {
            return redirect()->away($paymentUrl);
        }

        return response()->json([
            'purchase' => new PurchaseResource($purchase->load(['user', 'product', 'invoice'])),
            'payment_url' => $paymentUrl,
        ]);
    }

    public function show(Purchase $purchase)
    {
        return new PurchaseResource($purchase->load(['user', 'product', 'invoice']));
    }

    public function update(UpdatePurchaseRequest $request, Purchase $purchase)
    {
        $purchase->update($request->validated());
        return new PurchaseResource($purchase->load(['user', 'product', 'invoice']));
    }

    public function destroy(Purchase $purchase)
    {
        $purchase->delete();
        return response()->noContent();
    }
}
