<?php

namespace Tests\Unit;

use Tests\TestCase;
use App\Services\PaymentProcessingService;
use App\Services\MercadoPagoService;
use App\Models\Invoice;
use App\Models\MercadoPagoInvoice;
use App\Models\Product;
use App\Models\Purchase;
use App\Models\User;
use App\Models\Person;
use App\Models\Business;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Exception;
use Mockery;
use stdClass;

class PaymentProcessingServiceTest extends TestCase
{
    use RefreshDatabase;

    protected PaymentProcessingService $paymentService;
    protected $mockMercadoPagoService;
    protected User $buyerUser;
    protected Person $buyerPerson;
    protected Person $sellerPerson;
    protected Business $business;
    protected Product $product;

    protected function setUp(): void
    {
        parent::setUp();
        
        // Mock the MercadoPagoService
        $this->mockMercadoPagoService = Mockery::mock(MercadoPagoService::class);
        $this->paymentService = new PaymentProcessingService($this->mockMercadoPagoService);
        
        // Create test data
        $this->buyerPerson = Person::factory()->create();
        $this->buyerUser = User::factory()->create([
            'person_id' => $this->buyerPerson->id
        ]);
        
        $this->sellerPerson = Person::factory()->create();
        $this->business = Business::factory()->create([
            'person_id' => $this->sellerPerson->id
        ]);
        
        $this->product = Product::factory()->create([
            'business_id' => $this->business->id
        ]);
    }

    protected function tearDown(): void
    {
        Mockery::close();
        parent::tearDown();
    }

    /** @test */
    public function it_processes_successful_mercadopago_payment()
    {
        // Arrange
        $paymentId = 'MP-12345';
        $mockPayment = $this->createMockPayment();
        
        $this->mockMercadoPagoService->shouldReceive('getPayment')
            ->once()
            ->with($paymentId)
            ->andReturn($mockPayment);

        // Act
        $purchase = $this->paymentService->processMercadoPagoPayment($paymentId);

        // Assert
        $this->assertInstanceOf(Purchase::class, $purchase);
        $this->assertEquals($this->buyerUser->id, $purchase->user_id);
        $this->assertEquals($this->product->id, $purchase->product_id);
        $this->assertEquals(100.00, $purchase->total_price);
        $this->assertEquals(2, $purchase->quantity);

        // Verify invoice was created
        $invoice = Invoice::where('id', $purchase->invoice_id)->first();
        $this->assertNotNull($invoice);
        $this->assertEquals(100.00, $invoice->total_price);
        $this->assertEquals($this->buyerPerson->id, $invoice->buyer_person_id);
        $this->assertEquals($this->sellerPerson->id, $invoice->seller_person_id);
        $this->assertEquals('local_product_purchase', $invoice->invoice_type);

        // Verify MercadoPago transaction was recorded
        $mpInvoice = MercadoPagoInvoice::where('invoice_id', $invoice->id)->first();
        $this->assertNotNull($mpInvoice);
        $this->assertEquals('12345', $mpInvoice->payment_id);
        $this->assertEquals('approved', $mpInvoice->status);
    }

    /** @test */
    public function it_throws_exception_when_payment_not_found()
    {
        // Arrange
        $paymentId = 'INVALID-PAYMENT';
        
        $this->mockMercadoPagoService->shouldReceive('getPayment')
            ->once()
            ->with($paymentId)
            ->andReturn(null);

        // Act & Assert
        $this->expectException(Exception::class);
        $this->expectExceptionMessage('Payment not found in MercadoPago');
        
        $this->paymentService->processMercadoPagoPayment($paymentId);
    }

    /** @test */
    public function it_throws_exception_when_payment_not_approved()
    {
        // Arrange
        $paymentId = 'MP-REJECTED';
        $mockPayment = $this->createMockPayment();
        $mockPayment->status = 'rejected';
        
        $this->mockMercadoPagoService->shouldReceive('getPayment')
            ->once()
            ->with($paymentId)
            ->andReturn($mockPayment);

        // Act & Assert
        $this->expectException(Exception::class);
        $this->expectExceptionMessage('Payment not approved. Status: rejected');
        
        $this->paymentService->processMercadoPagoPayment($paymentId);
    }

    /** @test */
    public function it_throws_exception_when_reference_is_invalid()
    {
        // Arrange
        $paymentId = 'MP-INVALID-REF';
        $mockPayment = $this->createMockPayment();
        $mockPayment->external_reference = 'invalid-json';
        
        $this->mockMercadoPagoService->shouldReceive('getPayment')
            ->once()
            ->with($paymentId)
            ->andReturn($mockPayment);

        // Act & Assert
        $this->expectException(Exception::class);
        $this->expectExceptionMessage('Invalid payment reference data');
        
        $this->paymentService->processMercadoPagoPayment($paymentId);
    }

    /** @test */
    public function it_throws_exception_when_buyer_user_not_found()
    {
        // Arrange
        $paymentId = 'MP-NO-USER';
        $mockPayment = $this->createMockPayment();
        $reference = json_decode($mockPayment->external_reference, true);
        $reference['user_id'] = 99999; // Non-existent user
        $mockPayment->external_reference = json_encode($reference);
        
        $this->mockMercadoPagoService->shouldReceive('getPayment')
            ->once()
            ->with($paymentId)
            ->andReturn($mockPayment);

        // Act & Assert
        $this->expectException(Exception::class);
        $this->expectExceptionMessage('Buyer user not found or has no associated person');
        
        $this->paymentService->processMercadoPagoPayment($paymentId);
    }

    /** @test */
    public function it_throws_exception_when_product_not_found()
    {
        // Arrange
        $paymentId = 'MP-NO-PRODUCT';
        $mockPayment = $this->createMockPayment();
        $reference = json_decode($mockPayment->external_reference, true);
        $reference['product_id'] = 99999; // Non-existent product
        $mockPayment->external_reference = json_encode($reference);
        
        $this->mockMercadoPagoService->shouldReceive('getPayment')
            ->once()
            ->with($paymentId)
            ->andReturn($mockPayment);

        // Act & Assert
        $this->expectException(Exception::class);
        $this->expectExceptionMessage('Product not found or has no associated business');
        
        $this->paymentService->processMercadoPagoPayment($paymentId);
    }

    /** @test */
    public function it_validates_required_reference_fields()
    {
        // Test missing user_id
        $this->expectException(Exception::class);
        $this->expectExceptionMessage('Missing required field: user_id');
        
        $reference = [
            'product_id' => 1,
            'total_price' => 100.00,
            'quantity' => 2,
        ];
        
        $this->paymentService->validatePaymentReference($reference);
    }

    /** @test */
    public function it_validates_numeric_fields()
    {
        // Test invalid total_price
        $this->expectException(Exception::class);
        $this->expectExceptionMessage('Invalid total price');
        
        $reference = [
            'user_id' => $this->buyerUser->id,
            'product_id' => $this->product->id,
            'total_price' => 0,
            'quantity' => 2,
        ];
        
        $this->paymentService->validatePaymentReference($reference);
    }

    /** @test */
    public function it_validates_quantity_field()
    {
        // Test invalid quantity
        $this->expectException(Exception::class);
        $this->expectExceptionMessage('Invalid quantity');
        
        $reference = [
            'user_id' => $this->buyerUser->id,
            'product_id' => $this->product->id,
            'total_price' => 100.00,
            'quantity' => 0,
        ];
        
        $this->paymentService->validatePaymentReference($reference);
    }

    /** @test */
    public function it_validates_user_exists()
    {
        // Test non-existent user
        $this->expectException(Exception::class);
        $this->expectExceptionMessage('User not found');
        
        $reference = [
            'user_id' => 99999,
            'product_id' => $this->product->id,
            'total_price' => 100.00,
            'quantity' => 2,
        ];
        
        $this->paymentService->validatePaymentReference($reference);
    }

    /** @test */
    public function it_validates_product_exists()
    {
        // Test non-existent product
        $this->expectException(Exception::class);
        $this->expectExceptionMessage('Product not found');
        
        $reference = [
            'user_id' => $this->buyerUser->id,
            'product_id' => 99999,
            'total_price' => 100.00,
            'quantity' => 2,
        ];
        
        $this->paymentService->validatePaymentReference($reference);
    }

    /** @test */
    public function it_passes_validation_with_valid_reference()
    {
        // Should not throw any exception
        $reference = [
            'user_id' => $this->buyerUser->id,
            'product_id' => $this->product->id,
            'total_price' => 100.00,
            'quantity' => 2,
        ];
        
        $this->paymentService->validatePaymentReference($reference);
        
        // If we reach here, validation passed
        $this->assertTrue(true);
    }

    /** @test */
    public function it_creates_invoice_with_correct_data()
    {
        // Arrange
        $paymentId = 'MP-INVOICE-TEST';
        $mockPayment = $this->createMockPayment();
        
        $this->mockMercadoPagoService->shouldReceive('getPayment')
            ->once()
            ->with($paymentId)
            ->andReturn($mockPayment);

        // Act
        $purchase = $this->paymentService->processMercadoPagoPayment($paymentId);

        // Assert
        $invoice = Invoice::find($purchase->invoice_id);
        
        $this->assertEquals(100.00, $invoice->total_price);
        $this->assertStringStartsWith('INV-', $invoice->invoice_id);
        $this->assertEquals($this->buyerPerson->id, $invoice->buyer_person_id);
        $this->assertEquals($this->sellerPerson->id, $invoice->seller_person_id);
        $this->assertEquals('local_product_purchase', $invoice->invoice_type);
    }

    /** @test */
    public function it_records_mercadopago_transaction_details()
    {
        // Arrange
        $paymentId = 'MP-TRANSACTION-TEST';
        $mockPayment = $this->createMockPayment();
        
        $this->mockMercadoPagoService->shouldReceive('getPayment')
            ->once()
            ->with($paymentId)
            ->andReturn($mockPayment);

        // Act
        $purchase = $this->paymentService->processMercadoPagoPayment($paymentId);

        // Assert
        $mpInvoice = MercadoPagoInvoice::where('invoice_id', $purchase->invoice_id)->first();
        
        $this->assertEquals('12345', $mpInvoice->payment_id);
        $this->assertEquals('approved', $mpInvoice->status);
        $this->assertEquals('accredited', $mpInvoice->status_detail);
        $this->assertEquals('credit_card', $mpInvoice->payment_type_id);
        $this->assertEquals('visa', $mpInvoice->payment_method_id);
        $this->assertEquals('ORDER-123', $mpInvoice->preference_id);
        $this->assertNotNull($mpInvoice->external_reference);
    }

    /** @test */
    public function it_handles_missing_optional_payment_fields()
    {
        // Arrange
        $paymentId = 'MP-MINIMAL';
        $mockPayment = $this->createMockPayment();
        
        // Remove optional fields
        unset($mockPayment->status_detail);
        unset($mockPayment->payment_type_id);
        unset($mockPayment->payment_method_id);
        unset($mockPayment->order);
        
        $this->mockMercadoPagoService->shouldReceive('getPayment')
            ->once()
            ->with($paymentId)
            ->andReturn($mockPayment);

        // Act
        $purchase = $this->paymentService->processMercadoPagoPayment($paymentId);

        // Assert
        $mpInvoice = MercadoPagoInvoice::where('invoice_id', $purchase->invoice_id)->first();
        
        $this->assertEquals('12345', $mpInvoice->payment_id);
        $this->assertEquals('approved', $mpInvoice->status);
        $this->assertNull($mpInvoice->status_detail);
        $this->assertNull($mpInvoice->payment_type_id);
        $this->assertNull($mpInvoice->payment_method_id);
        $this->assertNull($mpInvoice->preference_id);
    }

    /**
     * Create a mock MercadoPago payment object for testing
     */
    private function createMockPayment(): stdClass
    {
        $payment = new stdClass();
        $payment->id = '12345';
        $payment->status = 'approved';
        $payment->status_detail = 'accredited';
        $payment->payment_type_id = 'credit_card';
        $payment->payment_method_id = 'visa';
        
        $payment->order = new stdClass();
        $payment->order->id = 'ORDER-123';
        
        $payment->external_reference = json_encode([
            'user_id' => $this->buyerUser->id,
            'product_id' => $this->product->id,
            'total_price' => 100.00,
            'quantity' => 2,
        ]);
        
        return $payment;
    }
}