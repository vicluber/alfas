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
use App\Services\PaymentProcessingService;
use Illuminate\Http\Request;

class PurchaseController extends Controller
{
    protected MercadoPagoService $mercadoPago;
    protected PaymentProcessingService $paymentService;

    public function __construct(MercadoPagoService $mercadoPago, PaymentProcessingService $paymentService)
    {
        $this->mercadoPago = $mercadoPago;
        $this->paymentService = $paymentService;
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

        // SECURITY: Calculate price server-side to prevent manipulation
        $product = Product::findOrFail($data['product_id']);
        $quantity = $data['quantity'];
        $totalPrice = $product->getTotalPrice($quantity);

        if (empty($data['invoice_id'])) {
            // Get buyer and seller persons for product purchase
            $buyerPersonId = auth()->user()->person_id;
            $sellerPersonId = $product->business->person_id;

            $invoice = Invoice::create([
                'total_price' => $totalPrice, // Use SERVER-calculated price
                'invoice_id' => 'INV-' . Str::upper(Str::random(8)),
                'buyer_person_id' => $buyerPersonId,
                'seller_person_id' => $sellerPersonId,
                'invoice_type' => 'local_product_purchase',
            ]);
            $data['invoice_id'] = $invoice->id;
        }

        // Add calculated total_price to purchase data
        $data['total_price'] = $totalPrice;
        
        $purchase = Purchase::create($data);
        return new PurchaseResource($purchase->load(['user', 'product', 'invoice']));
    }

    public function startMercadoPago(StorePurchaseRequest $request)
    {
        $data = $request->validated();
        if (empty($data['user_id'])) {
            $data['user_id'] = auth()->id();
        }

        // SECURITY: Calculate price server-side for MercadoPago
        $product = Product::findOrFail($data['product_id']);
        $quantity = $data['quantity'];
        $totalPrice = $product->getTotalPrice($quantity);
        
        // Add calculated price to data for MercadoPago
        $data['total_price'] = $totalPrice;

        $preference = $this->mercadoPago->createPreference($data, $product);

        $paymentUrl = $preference?->init_point ?? $preference?->sandbox_init_point;

        if (!$request->expectsJson()) {
            return redirect()->away($paymentUrl);
        }

        return response()->json([
            'payment_url' => $paymentUrl,
        ]);
    }

    /**
     * Handle MercadoPago payment callback
     * 
     * REFACTORED: Moved complex payment processing logic to PaymentProcessingService
     * Previous implementation was 55+ lines of mixed HTTP/business logic
     * Now controller focuses on HTTP validation and response formatting only
     */
    public function mercadoPagoCallback(Request $request)
    {
        try {
            // HTTP validation - ensure payment ID is provided
            $paymentId = $request->query('payment_id');
            if (!$paymentId) {
                return response()->json(['message' => 'Missing payment id'], 400);
            }

            // Delegate complex payment processing to service
            $purchase = $this->paymentService->processMercadoPagoPayment($paymentId);

            // Handle different response formats based on request type
            if (!$request->expectsJson()) {
                return redirect('/');
            }

            // Format HTTP response with purchase data
            return response()->json([
                'purchase' => new PurchaseResource(
                    $purchase->load(['user', 'product', 'invoice.mercadoPagoInvoice'])
                ),
            ]);

        } catch (\Exception $e) {
            // Handle all payment processing errors consistently
            return response()->json([
                'message' => 'Payment processing failed',
                'error' => $e->getMessage()
            ], 400);
        }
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
