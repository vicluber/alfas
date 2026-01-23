<?php

namespace App\Http\Controllers;

use App\Models\Purchase;
use App\Models\Invoice;
use App\Models\MarketProduct;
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
        $purchaseContext = $data['purchase_context'];

        // SECURITY: Calculate price server-side to prevent manipulation
        $product = Product::findOrFail($data['product_id']);
        $quantity = $data['quantity'];
        $totalPrice = $product->getTotalPrice($quantity);

        if (empty($data['invoice_id'])) {
            // Get buyer person
            $buyerPersonId = auth()->user()->person_id;
            
            // Check if this is a marketplace product (context-required)
            $marketProduct = null;
            if ($purchaseContext === 'marketplace') {
                $marketProduct = MarketProduct::where('product_id', $data['product_id'])
                    ->where('status', 'available')
                    ->first();

                if (!$marketProduct) {
                    return response()->json(['message' => 'Marketplace product not available'], 422);
                }
            }
            
            // Determine invoice type and seller based on whether it's a marketplace product
            if ($marketProduct) {
                if ($marketProduct->seller_type === 'platform') {
                    // For platform-sold marketplace products (expired plan allocations)
                    $sellerPersonId = 1; // Platform (admin person_id)
                    $invoiceType = 'platform_marketplace_sale';
                } else {
                    // For client-sold marketplace products (manual listings)
                    $marketSellerUser = User::find($marketProduct->user_id);
                    if (!$marketSellerUser || !$marketSellerUser->person_id) {
                        return response()->json(['message' => 'Marketplace seller not found'], 400);
                    }
                    $sellerPersonId = $marketSellerUser->person_id;
                    $invoiceType = 'marketplace_product_purchase';
                }
            } else {
                // For local products, the seller is the business owner
                $sellerPersonId = $product->business->person_id;
                $invoiceType = 'local_product_purchase';
            }

            $invoice = Invoice::create([
                'total_price' => $totalPrice, // Use SERVER-calculated price
                'invoice_id' => 'INV-' . Str::upper(Str::random(8)),
                'buyer_person_id' => $buyerPersonId,
                'seller_person_id' => $sellerPersonId,
                'invoice_type' => $invoiceType,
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
        // DEBUG: Log request entry
        \Log::info('DEBUG: startMercadoPago called', [
            'authenticated_user_id' => auth()->id(),
            'user_email' => auth()->user()->email ?? null,
            'request_data' => $request->all(),
        ]);

        $data = $request->validated();
        if (empty($data['user_id'])) {
            $data['user_id'] = auth()->id();
        }
        $purchaseContext = $data['purchase_context'];

        // SECURITY: Calculate price server-side for MercadoPago
        $product = Product::with('business.alfaModule')->findOrFail($data['product_id']);
        $quantity = $data['quantity'];

        // Check if this is a marketplace product to calculate correct price (context-required)
        $marketProduct = null;
        if ($purchaseContext === 'marketplace') {
            $marketProduct = MarketProduct::where('product_id', $data['product_id'])
                ->where('status', 'available')
                ->first();

            if (!$marketProduct) {
                return response()->json(['message' => 'Marketplace product not available'], 422);
            }
        }

        // Always calculate what the business expects to receive
        $businessExpectedPrice = $product->getTotalPrice($quantity);

        if ($marketProduct) {
            // For marketplace products, user pays MORE than business expects (markup applied)
            $alfaModule = $product->business->alfaModule;
            $platformMarkupPercent = $alfaModule?->market_markup ?? 0;

            // Platform reduces discount, customer pays more
            $originalPrice = $product->price * $quantity;
            $businessDiscountPercent = $product->discount;
            $marketplaceDiscountPercent = $businessDiscountPercent * (1 - $platformMarkupPercent / 100);
            $totalPrice = $originalPrice * (1 - $marketplaceDiscountPercent / 100);
        } else {
            // For local products, user pays exactly what business expects (no markup)
            $totalPrice = $businessExpectedPrice;
        }

        // Add calculated price to data for MercadoPago
        $data['total_price'] = $totalPrice;

        // Check if business has MercadoPago OAuth connected (direct payment mode)
        $business = $product->business;
        $sellerAccessToken = null;
        $marketplaceFee = null;

        // Check if business has credentials in DB
        $hasCredentials = !empty($business->mp_access_token) && !empty($business->mp_user_id);

        // LIVE VALIDATION: If credentials exist, verify token is actually valid
        $isConnected = false;
        if ($hasCredentials) {
            $isConnected = $this->mercadoPago->validateAccessToken($business->mp_access_token);

            if (!$isConnected) {
                \Log::error('Purchase blocked: Business MercadoPago token is invalid', [
                    'business_id' => $business->id,
                    'business_name' => $business->name,
                    'product_id' => $data['product_id'],
                    'user_id' => $data['user_id'],
                ]);

                // Clear expired/invalid MercadoPago credentials
                $business->update([
                    'mp_access_token' => null,
                    'mp_refresh_token' => null,
                    'mp_user_id' => null,
                    'mp_token_expires_at' => null,
                ]);

                // Notify business owner about expired connection
                try {
                    $businessContact = $business->people()
                        ->whereHas('user')
                        ->with('user')
                        ->first();

                    if ($businessContact && $businessContact->user) {
                        \Mail::to($businessContact->user->email)->send(
                            new \App\Mail\MercadoPagoConnectionExpired($business, $business->name)
                        );
                        \Log::info('MercadoPago expiration email sent to business', [
                            'business_id' => $business->id,
                            'email' => $businessContact->user->email,
                        ]);
                    }
                } catch (\Exception $e) {
                    \Log::error('Failed to send MercadoPago expiration email', [
                        'business_id' => $business->id,
                        'error' => $e->getMessage(),
                    ]);
                }

                return response()->json([
                    'message' => 'No se pudo procesar el pago. El negocio tiene problemas con su conexión de MercadoPago. Por favor, contacta al negocio o intenta más tarde.',
                    'error' => 'invalid_mercadopago_connection'
                ], 422);
            }
        }

        if ($isConnected) {
            // IMPORTANT: Payment goes directly to business's MercadoPago account
            // This is the whole point of OAuth - buyer pays seller directly
            $sellerAccessToken = $business->mp_access_token;

            // For MARKETPLACE products, platform keeps the MARKUP (difference between user payment and business expected)
            // For LOCAL products (client with plan), business gets 100% - NO commission
            if ($marketProduct) {
                // Marketplace purchase: platform keeps the markup
                // User pays $totalPrice, business expects $businessExpectedPrice
                // Platform keeps the difference (the alfa_module markup)
                $marketplaceFee = $totalPrice - $businessExpectedPrice;

                \Log::info('Direct payment to business (marketplace product with markup)', [
                    'business_id' => $business->id,
                    'user_pays' => $totalPrice,
                    'business_expects' => $businessExpectedPrice,
                    'platform_markup' => $marketplaceFee,
                    'business_receives' => $businessExpectedPrice,
                ]);
            } else {
                // Local product purchase: business gets 100%, NO commission
                $marketplaceFee = null;

                \Log::info('Direct payment to business (local purchase - 100% to business)', [
                    'business_id' => $business->id,
                    'total_price' => $totalPrice,
                    'marketplace_fee' => 0,
                    'business_receives' => $totalPrice,
                ]);
            }
        } else {
            // Legacy mode: platform receives all payment (business not OAuth connected)
            // This should NOT happen for local purchases due to MERCADOPAGO_MANDATORY requirement
            \Log::warning('Business not connected to MercadoPago - payment going to platform', [
                'business_id' => $business->id,
            ]);
        }

        // DEBUG: Log all data before creating preference
        \Log::info('DEBUG: About to create MercadoPago preference', [
            'user_id' => $data['user_id'],
            'product_id' => $data['product_id'],
            'product_name' => $product->name,
            'quantity' => $quantity,
            'total_price' => $totalPrice,
            'business_id' => $business->id,
            'business_name' => $business->name,
            'is_marketplace_product' => $marketProduct ? true : false,
            'has_seller_token' => $sellerAccessToken ? true : false,
            'marketplace_fee' => $marketplaceFee,
            'business_mp_connected' => $isConnected,
        ]);

        $preference = $this->mercadoPago->createPreference($data, $product, $sellerAccessToken, $marketplaceFee);

        // DEBUG: Log preference result
        if ($preference) {
            \Log::info('DEBUG: MercadoPago preference created successfully', [
                'preference_id' => $preference->id ?? 'unknown',
                'has_init_point' => isset($preference->init_point),
                'has_sandbox_init_point' => isset($preference->sandbox_init_point),
            ]);
        } else {
            \Log::error('DEBUG: MercadoPago preference is NULL', [
                'user_id' => $data['user_id'],
                'product_id' => $data['product_id'],
                'business_id' => $business->id,
            ]);
        }

        $paymentUrl = $preference?->init_point ?? $preference?->sandbox_init_point;

        // DEBUG: Log final payment URL
        \Log::info('DEBUG: Payment URL result', [
            'payment_url' => $paymentUrl,
            'is_null' => $paymentUrl === null,
        ]);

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

    /**
     * Mark a purchase as used/consumed
     * Called when client presents product at business
     *
     * Updates purchase.status from 'paid' to 'used'
     * (Purchase records are only created after payment, so status is never 'available')
     */
    public function markAsUsed(Request $request)
    {
        $request->validate([
            'product_id' => 'required|exists:products,id',
        ]);

        $user = auth()->user();
        $productId = $request->product_id;

        // Find the purchase
        $purchase = Purchase::where('user_id', $user->id)
            ->where('product_id', $productId)
            ->with(['invoice', 'product.business'])
            ->first();

        if (!$purchase) {
            return response()->json([
                'message' => 'No se encontró la compra de este producto.',
            ], 404);
        }

        // Check if already used
        if ($purchase->status === 'used') {
            return response()->json([
                'message' => 'Este producto ya fue utilizado.',
            ], 400);
        }

        // Check if status is 'paid'
        if ($purchase->status !== 'paid') {
            return response()->json([
                'message' => 'Este producto no está en estado válido para ser usado.',
            ], 400);
        }

        // Mark as used
        $purchase->status = 'used';
        $purchase->save();

        // Send notification emails to client and business
        try {
            $product = $purchase->product;
            $business = $product->business;
            $businessName = $business->name ?? 'Negocio';
            $referenceCode = $purchase->invoice->invoice_id ?? 'N/A';

            // Send email to client
            \Mail::to($user->email)->send(
                new \App\Mail\ProductUsedClientNotification($purchase, $product, $businessName)
            );

            // Send email to business
            $businessContact = $business->people()
                ->whereHas('user')
                ->with('user')
                ->first();

            if ($businessContact && $businessContact->user) {
                \Mail::to($businessContact->user->email)->send(
                    new \App\Mail\ProductUsedBusinessNotification($purchase, $product, $user, $businessName, $referenceCode)
                );
            }
        } catch (\Exception $e) {
            \Log::error("Failed to send product used emails for purchase {$purchase->id}: " . $e->getMessage());
            // Don't fail the request if emails fail - purchase is already marked as used
        }

        return response()->json([
            'message' => 'Producto marcado como usado correctamente.',
            'purchase' => new PurchaseResource($purchase),
        ], 200);
    }
}
