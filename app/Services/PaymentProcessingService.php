<?php

namespace App\Services;

use App\Models\Invoice;
use App\Models\MarketProduct;
use App\Models\MercadoPagoInvoice;
use App\Models\Product;
use App\Models\Purchase;
use App\Models\User;
use App\Mail\PurchaseBusinessNotification;
use App\Mail\PurchaseClientConfirmation;
use App\Services\RevenueDistributionService;
use Illuminate\Support\Str;
use Illuminate\Support\Facades\Mail;
use Exception;

/**
 * PaymentProcessingService handles MercadoPago payment processing business logic
 * 
 * Extracted from PurchaseController::mercadoPagoCallback() to improve separation of concerns.
 * This service encapsulates the complex process of:
 * 1. Payment validation and verification
 * 2. Data extraction from payment reference
 * 3. Invoice creation with proper buyer/seller assignment
 * 4. MercadoPago transaction recording
 * 5. Purchase finalization
 */
class PaymentProcessingService
{
    protected MercadoPagoService $mercadoPagoService;

    public function __construct(MercadoPagoService $mercadoPagoService)
    {
        $this->mercadoPagoService = $mercadoPagoService;
    }

    /**
     * Process a completed MercadoPago payment and create associated records
     * 
     * @param string $paymentId - MercadoPago payment ID
     * @return Purchase - The created purchase record
     * @throws Exception - If payment processing fails
     */
    public function processMercadoPagoPayment(string $paymentId, ?string $accessToken = null): Purchase
    {
        // Step 1: Validate payment with MercadoPago
        $payment = $this->validatePayment($paymentId, $accessToken);

        // Step 2: Extract and validate payment reference data
        $reference = $this->extractPaymentReference($payment);

        // Step 3: Create invoice for the purchase
        $invoice = $this->createInvoiceFromPayment($reference);

        // Step 4: Record MercadoPago transaction details
        $this->recordMercadoPagoTransaction($invoice, $payment);

        // Step 5: Mark marketplace product as sold if applicable
        $this->markMarketProductAsSold($reference);

        // Step 6: Create and return the purchase record
        $purchase = $this->createPurchaseFromPayment($reference, $invoice->id);

        // Step 7: Distribute revenue after all entities are created
        $this->distributeRevenue($invoice);

        // Step 8: Send purchase notifications to client and business
        $this->sendPurchaseEmails($purchase, $invoice);

        return $purchase;
    }

    /**
     * Validate payment status with MercadoPago API
     * 
     * Moved from PurchaseController::mercadoPagoCallback() lines 87-90
     */
    private function validatePayment(string $paymentId, ?string $accessToken = null): object
    {
        $payment = $this->mercadoPagoService->getPayment($paymentId, $accessToken);
        
        if (!$payment) {
            throw new Exception('Payment not found in MercadoPago');
        }

        if ($payment->status !== 'approved') {
            throw new Exception("Payment not approved. Status: {$payment->status}");
        }

        return $payment;
    }

    /**
     * Extract and validate payment reference data
     * 
     * Moved from PurchaseController::mercadoPagoCallback() lines 92-95
     */
    private function extractPaymentReference(object $payment): array
    {
        $reference = json_decode($payment->external_reference, true);
        
        if (!$reference) {
            throw new Exception('Invalid payment reference data');
        }

        // Validate required reference fields
        if (empty($reference['user_id']) || empty($reference['product_id']) || empty($reference['total_price']) || empty($reference['purchase_context'])) {
            throw new Exception('Missing required payment reference fields');
        }

        return $reference;
    }

    /**
     * Create invoice from payment reference with proper buyer/seller assignment
     * 
     * Moved from PurchaseController::mercadoPagoCallback() lines 97-109
     */
    private function createInvoiceFromPayment(array $reference): Invoice
    {
        // Get buyer person from user ID
        $buyerUser = User::find($reference['user_id']);
        $buyerPersonId = $buyerUser ? $buyerUser->person_id : null;

        if (!$buyerPersonId) {
            throw new Exception('Buyer user not found or has no associated person');
        }

        // Get seller person from product's business
        $product = Product::with(['business.people', 'business.alfaModule'])->find($reference['product_id']);
        if (!$product || !$product->business) {
            throw new Exception('Product not found or has no associated business');
        }
        
        $purchaseContext = $reference['purchase_context'] ?? null;
        if (!in_array($purchaseContext, ['local', 'marketplace'], true)) {
            throw new Exception('Invalid purchase context');
        }

        // Check if this is a marketplace product (context-required)
        $marketProduct = null;
        if ($purchaseContext === 'marketplace') {
            $marketProduct = MarketProduct::where('product_id', $reference['product_id'])
                ->where('status', 'available')
                ->first();

            if (!$marketProduct) {
                throw new Exception('Marketplace product not available');
            }
        }
        
        // Determine invoice type and seller based on whether it's a marketplace product
        if ($marketProduct) {
            // For marketplace products, the seller is the person who listed it (marketplace seller)
            $marketSellerUser = User::find($marketProduct->user_id);
            if (!$marketSellerUser || !$marketSellerUser->person_id) {
                throw new Exception('Marketplace seller not found or has no associated person');
            }
            $sellerPersonId = $marketSellerUser->person_id;

            // Differentiate by how the original plan was acquired:
            // 'purchase' = client bought it directly (no agent) → platform_marketplace_sale
            // 'invitation' via host → host_marketplace_product_purchase
            // 'invitation' via agency / 'admin_invitation' → marketplace_product_purchase
            $originPlan = $marketProduct->plan;
            if ($originPlan && $originPlan->acquisition_method === 'purchase') {
                $invoiceType = 'platform_marketplace_sale';
            } elseif ($originPlan && $originPlan->invoice?->invoice_type === 'host_plan_sale') {
                $invoiceType = 'host_marketplace_product_purchase';
            } else {
                $invoiceType = 'marketplace_product_purchase';
            }
        } else {
            // For local products, the seller is the business owner
            $sellerPerson = $product->business->people()->first();
            if (!$sellerPerson) {
                throw new Exception('Product business has no associated person');
            }
            $sellerPersonId = $sellerPerson->id;
            $invoiceType = 'local_product_purchase';
        }

        // Calculate financial breakdown for marketplace purchases
        $invoiceData = [
            'total_price' => $reference['total_price'],
            'invoice_id' => 'INV-' . Str::upper(Str::random(8)),
            'buyer_person_id' => $buyerPersonId,
            'seller_person_id' => $sellerPersonId,
            'invoice_type' => $invoiceType,
            'payment_status' => 'completed',
            'paid_at' => now(),
        ];

        if ($marketProduct) {
            // For marketplace products: platform reduces the discount, customer pays more
            $originalPrice = $product->price;
            $businessDiscountPercent = $product->discount;
            $businessExpectedPrice = $originalPrice * (1 - $businessDiscountPercent / 100);

            // Get platform markup percentage from business's alfa module
            $alfaModule = $product->business->alfaModule;
            $platformMarkupPercent = $alfaModule?->market_markup ?? 0;

            // Platform reduces the discount: new discount = original discount × (1 - markup%)
            $marketplaceDiscountPercent = $businessDiscountPercent * (1 - $platformMarkupPercent / 100);
            $customerPaysPrice = $originalPrice * (1 - $marketplaceDiscountPercent / 100);

            // Platform gets the difference between what customer pays and what business expects
            $platformMarkupAmount = $customerPaysPrice - $businessExpectedPrice;

            $invoiceData['business_expected_price'] = $businessExpectedPrice;    // Business gets what they want
            $invoiceData['platform_markup_amount'] = $platformMarkupAmount;     // Platform gets the extra
            $invoiceData['original_price'] = $originalPrice;
            $invoiceData['business_discount_amount'] = $originalPrice - $businessExpectedPrice;
            $invoiceData['plan_id'] = $originPlan?->id;
        } else {
            // For local products: business gets the full price (no platform markup)
            $invoiceData['business_expected_price'] = $reference['total_price'];
            $invoiceData['original_price'] = $product->price;
        }

        return Invoice::create($invoiceData);
    }

    /**
     * Record MercadoPago transaction details for audit and reconciliation
     * 
     * Moved from PurchaseController::mercadoPagoCallback() lines 111-120
     */
    private function recordMercadoPagoTransaction(Invoice $invoice, object $payment): MercadoPagoInvoice
    {
        return MercadoPagoInvoice::create([
            'invoice_id' => $invoice->id,
            'payment_id' => $payment->id,
            'status' => $payment->status,
            'status_detail' => $payment->status_detail ?? null,
            'payment_type_id' => $payment->payment_type_id ?? null,
            'payment_method_id' => $payment->payment_method_id ?? null,
            'preference_id' => $payment->order->id ?? null,
            'external_reference' => $payment->external_reference ?? null,
        ]);
    }

    /**
     * Create final purchase record linking all entities
     * 
     * Moved from PurchaseController::mercadoPagoCallback() lines 122-124
     */
    private function createPurchaseFromPayment(array $reference, int $invoiceId): Purchase
    {
        $reference['invoice_id'] = $invoiceId;

        $product = Product::with('business.alfaModule')->find($reference['product_id']);
        if (!$product || !$product->business || !$product->business->alfaModule) {
            throw new Exception("Cannot determine redemption window: product {$reference['product_id']} has no alfa module");
        }

        $reference['expires_at'] = now()->addDays($product->business->alfaModule->purchase_redemption_days);

        return Purchase::create($reference);
    }

    /**
     * Validate payment reference data before processing
     * 
     * Additional validation that can be expanded for business rules
     */
    public function validatePaymentReference(array $reference): void
    {
        $requiredFields = ['user_id', 'product_id', 'total_price', 'quantity', 'purchase_context'];
        
        foreach ($requiredFields as $field) {
            if (empty($reference[$field])) {
                throw new Exception("Missing required field: {$field}");
            }
        }

        // Validate numeric fields
        if (!is_numeric($reference['total_price']) || $reference['total_price'] <= 0) {
            throw new Exception('Invalid total price');
        }

        if (!is_numeric($reference['quantity']) || $reference['quantity'] <= 0) {
            throw new Exception('Invalid quantity');
        }

        // Validate user exists
        $user = User::find($reference['user_id']);
        if (!$user) {
            throw new Exception('User not found');
        }

        // Validate product exists and is available
        $product = Product::find($reference['product_id']);
        if (!$product) {
            throw new Exception('Product not found');
        }

        // Validate purchase context
        if (!in_array($reference['purchase_context'], ['local', 'marketplace'], true)) {
            throw new Exception('Invalid purchase context');
        }
    }

    /**
     * Mark marketplace product as sold after successful purchase
     * 
     * This prevents the product from appearing in marketplace listings
     * and ensures it can't be purchased again.
     */
    private function markMarketProductAsSold(array $reference): void
    {
        if (($reference['purchase_context'] ?? null) !== 'marketplace') {
            return;
        }

        MarketProduct::where('product_id', $reference['product_id'])
            ->where('status', 'available')
            ->update(['status' => 'sold']);
    }

    /**
     * Distribute revenue after all purchase entities are created
     * 
     * This ensures purchases exist when revenue distribution tries to
     * resolve alfa_module_id from invoice->purchases->product->business
     */
    private function distributeRevenue(Invoice $invoice): void
    {
        try {
            $revenueService = new RevenueDistributionService();
            $revenueService->distributeRevenue($invoice);
        } catch (Exception $e) {
            // Log but don't fail the entire payment process
            \Log::error("Revenue distribution failed for invoice {$invoice->id}: " . $e->getMessage());
        }
    }

    private function sendPurchaseEmails(Purchase $purchase, Invoice $invoice): void
    {
        try {
            $purchase->loadMissing(['user.person', 'product.business.people.user']);

            $buyer = $purchase->user;
            $product = $purchase->product;
            $business = $product?->business;

            if (! $buyer || ! $product || ! $business) {
                \Log::warning('Purchase email skipped: missing buyer, product, or business', [
                    'purchase_id' => $purchase->id,
                ]);
                return;
            }

            $businessContact = $business->people()
                ->whereHas('user')
                ->with('user')
                ->first();

            $businessEmail = $businessContact?->user?->email;
            $businessName = $business->name ?? 'Negocio';
            $businessAddress = $business->address;

            $referenceCode = $invoice->invoice_id ?? ('PUR-' . $purchase->id);

            Mail::to($buyer->email)->send(
                new PurchaseClientConfirmation($purchase, $product, $invoice, $businessName, $referenceCode, $businessAddress)
            );

            if ($businessEmail) {
                Mail::to($businessEmail)->send(
                    new PurchaseBusinessNotification($purchase, $product, $invoice, $buyer, $businessName, $referenceCode)
                );
            } else {
                \Log::warning('Business purchase email skipped: missing business contact email', [
                    'purchase_id' => $purchase->id,
                    'business_id' => $business->id,
                ]);
            }
        } catch (Exception $e) {
            \Log::error("Purchase email send failed for purchase {$purchase->id}: " . $e->getMessage());
        }
    }
}
