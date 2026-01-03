<?php

namespace Tests\Unit;

use Tests\TestCase;
use App\Services\SaleService;
use App\Services\RevenueDistributionService;
use App\Models\File;
use App\Models\Invoice;
use App\Models\Plan;
use App\Models\Person;
use App\Models\User;
use App\Mail\PlanInvitationMail;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Facades\DB;
use Carbon\Carbon;
use Exception;
use Mockery;

class SaleServiceTest extends TestCase
{
    use RefreshDatabase;

    protected SaleService $saleService;
    protected $mockRevenueService;
    protected Person $agencyPerson;
    protected User $clientUser;

    protected function setUp(): void
    {
        parent::setUp();
        
        // Mock the RevenueDistributionService
        $this->mockRevenueService = Mockery::mock(RevenueDistributionService::class);
        $this->saleService = new SaleService($this->mockRevenueService);
        
        // Create test data
        $this->agencyPerson = Person::factory()->create();
        $this->clientUser = User::factory()->create([
            'email' => 'client@example.com'
        ]);
        
        // Mock mail system
        Mail::fake();
    }

    protected function tearDown(): void
    {
        Mockery::close();
        parent::tearDown();
    }

    /** @test */
    public function it_creates_plan_sale_successfully_without_file()
    {
        // Arrange
        $saleData = $this->getValidSaleData();
        $this->mockRevenueService->shouldReceive('distributeRevenue')->once();

        // Act
        $result = $this->saleService->createPlanSale($saleData, $this->agencyPerson->id);

        // Assert
        $this->assertArrayHasKey('invoice', $result);
        $this->assertArrayHasKey('plan', $result);
        $this->assertInstanceOf(Invoice::class, $result['invoice']);
        $this->assertInstanceOf(Plan::class, $result['plan']);

        // Verify invoice data
        $invoice = $result['invoice'];
        $this->assertEquals($saleData['price'], $invoice->total_price);
        $this->assertEquals($saleData['invoiceNumber'], $invoice->invoice_id);
        $this->assertEquals($this->clientUser->person_id, $invoice->buyer_person_id);
        $this->assertEquals($this->agencyPerson->id, $invoice->seller_person_id);
        $this->assertEquals('agency_plan_sale', $invoice->invoice_type);

        // Verify plan data
        $plan = $result['plan'];
        $this->assertEquals($saleData['email'], $plan->user_email);
        $this->assertEquals($invoice->id, $plan->invoice_id);
        $this->assertFalse($plan->active);
        $this->assertNotNull($plan->token);
        
        // Verify dates are formatted correctly
        $this->assertEquals('2024-12-01', Carbon::parse($plan->starting_at)->format('Y-m-d'));
        $this->assertEquals('2024-12-31', Carbon::parse($plan->ending_at)->format('Y-m-d'));
    }

    /** @test */
    public function it_creates_plan_sale_successfully_with_file()
    {
        // Arrange
        $saleData = $this->getValidSaleDataWithFile();
        $this->mockRevenueService->shouldReceive('distributeRevenue')->once();

        // Act
        $result = $this->saleService->createPlanSale($saleData, $this->agencyPerson->id);

        // Assert
        $this->assertArrayHasKey('invoice', $result);
        $this->assertArrayHasKey('plan', $result);

        // Verify file was created and linked
        $plan = $result['plan'];
        $this->assertNotNull($plan->file_id);
        
        $file = File::find($plan->file_id);
        $this->assertNotNull($file);
        $this->assertEquals('test-document.pdf', $file->file_name);
        $this->assertEquals('application/pdf', $file->mime_type);
        $this->assertEquals('stored/test-document.pdf', $file->file_path);
    }

    /** @test */
    public function it_sends_plan_invitation_email()
    {
        // Arrange
        $saleData = $this->getValidSaleData();
        $this->mockRevenueService->shouldReceive('distributeRevenue')->once();

        // Act
        $result = $this->saleService->createPlanSale($saleData, $this->agencyPerson->id);

        // Assert
        Mail::assertSent(PlanInvitationMail::class, function ($mail) use ($result) {
            return $mail->hasTo('client@example.com') && 
                   $mail->plan->id === $result['plan']->id;
        });
    }

    /** @test */
    public function it_triggers_revenue_distribution()
    {
        // Arrange
        $saleData = $this->getValidSaleData();
        $this->mockRevenueService->shouldReceive('distributeRevenue')
            ->once()
            ->with(Mockery::type(Invoice::class));

        // Act
        $this->saleService->createPlanSale($saleData, $this->agencyPerson->id);

        // Assert: Mock expectations are automatically verified in tearDown
    }

    /** @test */
    public function it_handles_client_address_data_correctly()
    {
        // Arrange
        $saleData = $this->getValidSaleData();
        $saleData['clientAddress'] = [
            'state_id' => 1,
            'city_id' => 2,
            'neighborhood_id' => 3,
        ];
        $this->mockRevenueService->shouldReceive('distributeRevenue')->once();

        // Act
        $result = $this->saleService->createPlanSale($saleData, $this->agencyPerson->id);

        // Assert
        $plan = $result['plan'];
        $this->assertEquals(1, $plan->temp_state_id);
        $this->assertEquals(2, $plan->temp_city_id);
        $this->assertEquals(3, $plan->temp_neighborhood_id);
    }

    /** @test */
    public function it_handles_agent_module_assignment()
    {
        // Arrange
        $agentUser = User::factory()->create([
            'person_id' => $this->agencyPerson->id,
            'alfa_module_id' => 2, // Cosmetics module
        ]);
        
        $saleData = $this->getValidSaleData();
        $this->mockRevenueService->shouldReceive('distributeRevenue')->once();

        // Act
        $result = $this->saleService->createPlanSale($saleData, $this->agencyPerson->id);

        // Assert
        $plan = $result['plan'];
        $this->assertEquals(2, $plan->alfa_module_id);
    }

    /** @test */
    public function it_validates_required_sale_data()
    {
        // Test missing email
        $this->expectException(Exception::class);
        $this->expectExceptionMessage('Client email is required');
        
        $saleData = $this->getValidSaleData();
        unset($saleData['email']);
        
        $this->saleService->validateSaleData($saleData);
    }

    /** @test */
    public function it_validates_price_data()
    {
        // Test invalid price
        $this->expectException(Exception::class);
        $this->expectExceptionMessage('Valid price is required');
        
        $saleData = $this->getValidSaleData();
        $saleData['price'] = 0;
        
        $this->saleService->validateSaleData($saleData);
    }

    /** @test */
    public function it_validates_date_requirements()
    {
        // Test missing dates
        $this->expectException(Exception::class);
        $this->expectExceptionMessage('Start and end dates are required');
        
        $saleData = $this->getValidSaleData();
        unset($saleData['startDate']);
        
        $this->saleService->validateSaleData($saleData);
    }

    /** @test */
    public function it_validates_date_order()
    {
        // Test end date before start date
        $this->expectException(Exception::class);
        $this->expectExceptionMessage('End date must be after start date');
        
        $saleData = $this->getValidSaleData();
        $saleData['startDate'] = '2024-12-31';
        $saleData['finishDate'] = '2024-12-01';
        
        $this->saleService->validateSaleData($saleData);
    }

    /** @test */
    public function it_handles_transaction_rollback_on_failure()
    {
        // Arrange
        $saleData = $this->getValidSaleData();
        
        // Mock revenue service to throw exception
        $this->mockRevenueService->shouldReceive('distributeRevenue')
            ->once()
            ->andThrow(new Exception('Revenue distribution failed'));

        // Act & Assert
        $this->expectException(Exception::class);
        $this->expectExceptionMessage('Failed to create plan sale');
        
        $this->saleService->createPlanSale($saleData, $this->agencyPerson->id);

        // Verify no records were created
        $this->assertEquals(0, Invoice::count());
        $this->assertEquals(0, Plan::count());
        $this->assertEquals(0, File::count());
    }

    /** @test */
    public function it_handles_nonexistent_client_user()
    {
        // Arrange
        $saleData = $this->getValidSaleData();
        $saleData['email'] = 'nonexistent@example.com';
        $this->mockRevenueService->shouldReceive('distributeRevenue')->once();

        // Act
        $result = $this->saleService->createPlanSale($saleData, $this->agencyPerson->id);

        // Assert: Should still create sale with null buyer_person_id
        $invoice = $result['invoice'];
        $this->assertNull($invoice->buyer_person_id);
        $this->assertEquals($this->agencyPerson->id, $invoice->seller_person_id);
    }

    /** @test */
    public function it_handles_destination_data_correctly()
    {
        // Arrange
        $saleData = $this->getValidSaleData();
        $saleData['destination'] = ['id' => 5];
        $this->mockRevenueService->shouldReceive('distributeRevenue')->once();

        // Act
        $result = $this->saleService->createPlanSale($saleData, $this->agencyPerson->id);

        // Assert
        $plan = $result['plan'];
        $this->assertEquals(5, $plan->city_id);
    }

    /** @test */
    public function it_loads_relationships_correctly()
    {
        // Arrange
        $saleData = $this->getValidSaleDataWithFile();
        $this->mockRevenueService->shouldReceive('distributeRevenue')->once();

        // Act
        $result = $this->saleService->createPlanSale($saleData, $this->agencyPerson->id);

        // Assert: Verify relationships are loaded
        $invoice = $result['invoice'];
        $plan = $result['plan'];

        $this->assertTrue($invoice->relationLoaded('plan'));
        $this->assertTrue($plan->relationLoaded('city'));
        $this->assertTrue($plan->relationLoaded('file'));
    }

    /**
     * Helper method to get valid sale data for testing
     */
    private function getValidSaleData(): array
    {
        return [
            'email' => 'client@example.com',
            'price' => 150.00,
            'invoiceNumber' => 'INV-TEST-001',
            'startDate' => '2024-12-01',
            'finishDate' => '2024-12-31',
            'destination' => ['id' => 1],
            'clientAddress' => [],
            'file' => null,
        ];
    }

    /**
     * Helper method to get valid sale data with file for testing
     */
    private function getValidSaleDataWithFile(): array
    {
        $saleData = $this->getValidSaleData();
        $saleData['file'] = [
            'original_file_name' => 'test-document.pdf',
            'mime_type' => 'application/pdf',
            'stored_file_name' => 'stored/test-document.pdf',
        ];
        return $saleData;
    }
}
