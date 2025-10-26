<?php

namespace App\Services;

use App\Models\Invoice;
use App\Models\MercadoPagoInvoice;
use App\Models\Product;
use App\Models\Purchase;
use App\Models\User;
use Illuminate\Support\Str;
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
    public function processMercadoPagoPayment(string $paymentId): Purchase
    {
        // Step 1: Validate payment with MercadoPago
        $payment = $this->validatePayment($paymentId);

        // Step 2: Extract and validate payment reference data
        $reference = $this->extractPaymentReference($payment);

        // Step 3: Create invoice(s) for the purchase - dual invoices for marketplace
        $invoices = $this->createInvoicesFromPayment($reference);
        $mainInvoice = is_array($invoices) ? $invoices[0] : $invoices;

        // Step 4: Record MercadoPago transaction details
        $this->recordMercadoPagoTransaction($mainInvoice, $payment);

        // Step 5: Create and return the purchase record
        return $this->createPurchaseFromPayment($reference, $mainInvoice->id);
    }

    /**
     * Validate payment status with MercadoPago API
     * 
     * Moved from PurchaseController::mercadoPagoCallback() lines 87-90
     */
    private function validatePayment(string $paymentId): object
    {
        $payment = $this->mercadoPagoService->getPayment($paymentId);
        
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
        if (empty($reference['user_id']) || empty($reference['product_id']) || empty($reference['total_price'])) {
            throw new Exception('Missing required payment reference fields');
        }

        return $reference;
    }

    /**
     * Create invoice(s) from payment reference - dual invoices for marketplace, single for local
     */
    private function createInvoicesFromPayment(array $reference)
    {
        $isMarketplace = !empty($reference['is_marketplace']);
        
        if ($isMarketplace) {
            return $this->createMarketplaceDualInvoices($reference);
        } else {
            return $this->createLocalProductInvoice($reference);
        }
    }

    /**
     * Create single invoice for local product purchases
     */
    private function createLocalProductInvoice(array $reference): Invoice
    {
        // Get buyer person from user ID
        $buyerUser = User::find($reference['user_id']);
        $buyerPersonId = $buyerUser ? $buyerUser->person_id : null;

        if (!$buyerPersonId) {
            throw new Exception('Buyer user not found or has no associated person');
        }

        // Get seller person from product's business
        $product = Product::find($reference['product_id']);
        if (!$product || !$product->business) {
            throw new Exception('Product not found or has no associated business');
        }
        
        $sellerPersonId = $product->business->person_id;
        if (!$sellerPersonId) {
            throw new Exception('Product business has no associated person');
        }

        return Invoice::create([
            'total_price' => $reference['total_price'],
            'invoice_id' => 'INV-' . Str::upper(Str::random(8)),
            'buyer_person_id' => $buyerPersonId,
            'seller_person_id' => $sellerPersonId,
            'invoice_type' => 'local_product_purchase',
        ]);
    }

    /**
     * Create dual invoices for marketplace purchases
     * Returns [businessInvoice, platformInvoice]
     */
    private function createMarketplaceDualInvoices(array $reference): array
    {
        // Get buyer person from user ID
        $buyerUser = User::find($reference['user_id']);
        $buyerPersonId = $buyerUser ? $buyerUser->person_id : null;

        if (!$buyerPersonId) {
            throw new Exception('Buyer user not found or has no associated person');
        }

        // Get product and calculate amounts
        $product = Product::with(['business.alfa_module'])->find($reference['product_id']);
        if (!$product || !$product->business) {
            throw new Exception('Product not found or has no associated business');
        }
        
        $sellerPersonId = $product->business->person_id;
        if (!$sellerPersonId) {
            throw new Exception('Product business has no associated person');
        }

        $quantity = $reference['quantity'] ?? 1;
        $totalPaid = (float) $reference['total_price'];
        
        // Calculate business expected amount (what they'd get from local sale)
        $originalPrice = (float) $product->price;
        $businessDiscount = (float) $product->discount;
        $businessExpectedPrice = $originalPrice * (1 - $businessDiscount / 100);
        $businessExpectedAmount = $businessExpectedPrice * $quantity;
        
        // Platform markup is the difference
        $platformMarkupAmount = $totalPaid - $businessExpectedAmount;

        // Create business invoice (uses existing local_product_purchase rules)
        $businessInvoice = Invoice::create([
            'total_price' => $businessExpectedAmount,
            'invoice_id' => 'INV-BIZ-' . Str::upper(Str::random(8)),
            'buyer_person_id' => $buyerPersonId,
            'seller_person_id' => $sellerPersonId,
            'invoice_type' => 'local_product_purchase', // Uses existing rules
        ]);

        // Create platform markup invoice (uses new platform_markup_sale rules)
        $platformInvoice = Invoice::create([
            'total_price' => $platformMarkupAmount,
            'invoice_id' => 'INV-PLT-' . Str::upper(Str::random(8)),
            'buyer_person_id' => $buyerPersonId,
            'seller_person_id' => 1, // Platform person (Alfas)
            'invoice_type' => 'platform_markup_sale', // New invoice type
        ]);

        \Illuminate\Support\Facades\Log::info("Created dual invoices for marketplace purchase", [
            'business_invoice' => $businessInvoice->id,
            'business_amount' => $businessExpectedAmount,
            'platform_invoice' => $platformInvoice->id,
            'platform_amount' => $platformMarkupAmount,
            'total_paid' => $totalPaid
        ]);

        return [$businessInvoice, $platformInvoice];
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
        
        return Purchase::create($reference);
    }

    /**
     * Validate payment reference data before processing
     * 
     * Additional validation that can be expanded for business rules
     */
    public function validatePaymentReference(array $reference): void
    {
        $requiredFields = ['user_id', 'product_id', 'total_price', 'quantity'];
        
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

        // Additional business rule validations can be added here
        // e.g., product availability, user permissions, etc.
    }
}