<?php

namespace App\Http\Controllers;

use App\Models\Purchase;
use App\Models\Invoice;
use App\Models\MercadoPagoInvoice;
use App\Models\Product;
use App\Models\User;
use Illuminate\Support\Str;
use App\Http\Requests\StorePurchaseRequest;
use App\Http\Requests\UpdatePurchaseRequest;
use App\Http\Resources\PurchaseResource;
use App\Services\MercadoPagoService;
use Illuminate\Http\Request;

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
            // Get buyer and seller persons for product purchase
            $buyerPersonId = auth()->user()->person_id;
            $product = Product::find($data['product_id']);
            $sellerPersonId = $product ? $product->business->person_id : null;

            $invoice = Invoice::create([
                'total_price' => $data['total_price'],
                'invoice_id' => 'INV-' . Str::upper(Str::random(8)),
                'buyer_person_id' => $buyerPersonId,
                'seller_person_id' => $sellerPersonId,
                'invoice_type' => 'local_product_purchase',
            ]);
            $data['invoice_id'] = $invoice->id;
        }

        $purchase = Purchase::create($data);
        return new PurchaseResource($purchase->load(['user', 'product', 'invoice']));
    }

    public function startMercadoPago(StorePurchaseRequest $request)
    {
        $data = $request->validated();
        if (empty($data['user_id'])) {
            $data['user_id'] = auth()->id();
        }

        $product = Product::findOrFail($data['product_id']);
        $preference = $this->mercadoPago->createPreference($data, $product);

        $paymentUrl = $preference?->init_point ?? $preference?->sandbox_init_point;

        if (!$request->expectsJson()) {
            return redirect()->away($paymentUrl);
        }

        return response()->json([
            'payment_url' => $paymentUrl,
        ]);
    }

    public function mercadoPagoCallback(Request $request)
    {
        $paymentId = $request->query('payment_id');
        if (!$paymentId) {
            return response()->json(['message' => 'Missing payment id'], 400);
        }

        $payment = $this->mercadoPago->getPayment($paymentId);
        if (!$payment || $payment->status !== 'approved') {
            return response()->json(['message' => 'Payment not approved'], 400);
        }

        $reference = json_decode($payment->external_reference, true);
        if (!$reference) {
            return response()->json(['message' => 'Invalid reference'], 400);
        }

        // Get buyer and seller persons for MercadoPago product purchase  
        $buyerUser = User::find($reference['user_id']);
        $buyerPersonId = $buyerUser ? $buyerUser->person_id : null;
        $product = Product::find($reference['product_id']);
        $sellerPersonId = $product ? $product->business->person_id : null;

        $invoice = Invoice::create([
            'total_price' => $reference['total_price'],
            'invoice_id' => 'INV-' . Str::upper(Str::random(8)),
            'buyer_person_id' => $buyerPersonId,
            'seller_person_id' => $sellerPersonId,
            'invoice_type' => 'local_product_purchase',
        ]);

        MercadoPagoInvoice::create([
            'invoice_id' => $invoice->id,
            'payment_id' => $payment->id,
            'status' => $payment->status,
            'status_detail' => $payment->status_detail ?? null,
            'payment_type_id' => $payment->payment_type_id ?? null,
            'payment_method_id' => $payment->payment_method_id ?? null,
            'preference_id' => $payment->order->id ?? null,
            'external_reference' => $payment->external_reference ?? null,
        ]);

        $reference['invoice_id'] = $invoice->id;

        $purchase = Purchase::create($reference);

        if (!$request->expectsJson()) {
            return redirect('/');
        }

        return response()->json([
            'purchase' => new PurchaseResource(
                $purchase->load(['user', 'product', 'invoice.mercadoPagoInvoice'])
            ),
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
