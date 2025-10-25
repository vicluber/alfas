<?php

namespace Tests\Unit;

use Tests\TestCase;
use App\Services\CreditService;
use App\Models\RevenueDistribution;
use App\Models\Person;
use App\Models\Invoice;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Carbon\Carbon;
use Exception;

class CreditServiceTest extends TestCase
{
    use RefreshDatabase;

    protected CreditService $creditService;
    protected Person $testPerson;

    protected function setUp(): void
    {
        parent::setUp();
        $this->creditService = new CreditService();
        
        // Create a test person for credit operations
        $this->testPerson = Person::factory()->create();
    }

    /** @test */
    public function it_calculates_available_credit_correctly()
    {
        // Arrange: Create processed revenue distributions
        $this->createRevenueDistribution($this->testPerson->id, 100.00, 'processed');
        $this->createRevenueDistribution($this->testPerson->id, 50.00, 'processed');
        $this->createRevenueDistribution($this->testPerson->id, 25.00, 'pending'); // Should not count

        // Act
        $availableCredit = $this->creditService->getAvailableCredit($this->testPerson->id);

        // Assert
        $this->assertEquals(150.00, $availableCredit);
    }

    /** @test */
    public function it_excludes_withdrawn_distributions_from_available_credit()
    {
        // Arrange: Create distributions, some withdrawn
        $this->createRevenueDistribution($this->testPerson->id, 100.00, 'processed');
        $this->createRevenueDistribution($this->testPerson->id, 50.00, 'processed', now());
        $this->createRevenueDistribution($this->testPerson->id, 75.00, 'processed');

        // Act
        $availableCredit = $this->creditService->getAvailableCredit($this->testPerson->id);

        // Assert: Should only count non-withdrawn distributions
        $this->assertEquals(175.00, $availableCredit);
    }

    /** @test */
    public function it_calculates_pending_credit_correctly()
    {
        // Arrange: Create pending and processed distributions
        $this->createRevenueDistribution($this->testPerson->id, 100.00, 'pending');
        $this->createRevenueDistribution($this->testPerson->id, 50.00, 'pending');
        $this->createRevenueDistribution($this->testPerson->id, 75.00, 'processed'); // Should not count

        // Act
        $pendingCredit = $this->creditService->getPendingCredit($this->testPerson->id);

        // Assert
        $this->assertEquals(150.00, $pendingCredit);
    }

    /** @test */
    public function it_calculates_lifetime_earnings_correctly()
    {
        // Arrange: Create various distributions
        $this->createRevenueDistribution($this->testPerson->id, 100.00, 'processed');
        $this->createRevenueDistribution($this->testPerson->id, 50.00, 'processed', now());
        $this->createRevenueDistribution($this->testPerson->id, 25.00, 'pending'); // Should not count
        $this->createRevenueDistribution($this->testPerson->id, 75.00, 'failed'); // Should not count

        // Act
        $lifetimeEarnings = $this->creditService->getLifetimeEarnings($this->testPerson->id);

        // Assert: Should count all processed, including withdrawn
        $this->assertEquals(150.00, $lifetimeEarnings);
    }

    /** @test */
    public function it_calculates_total_withdrawn_correctly()
    {
        // Arrange: Create distributions with some withdrawn
        $this->createRevenueDistribution($this->testPerson->id, 100.00, 'processed');
        $this->createRevenueDistribution($this->testPerson->id, 50.00, 'processed', now());
        $this->createRevenueDistribution($this->testPerson->id, 75.00, 'processed', now());

        // Act
        $totalWithdrawn = $this->creditService->getTotalWithdrawn($this->testPerson->id);

        // Assert: Should only count withdrawn distributions
        $this->assertEquals(125.00, $totalWithdrawn);
    }

    /** @test */
    public function it_provides_comprehensive_credit_summary()
    {
        // Arrange: Create comprehensive test data
        $this->createRevenueDistribution($this->testPerson->id, 100.00, 'processed');
        $this->createRevenueDistribution($this->testPerson->id, 50.00, 'processed', now());
        $this->createRevenueDistribution($this->testPerson->id, 25.00, 'pending');
        $this->createRevenueDistribution($this->testPerson->id, 75.00, 'processed');

        // Act
        $summary = $this->creditService->getCreditSummary($this->testPerson->id);

        // Assert
        $this->assertArrayHasKey('available_credit', $summary);
        $this->assertArrayHasKey('pending_credit', $summary);
        $this->assertArrayHasKey('lifetime_earnings', $summary);
        $this->assertArrayHasKey('total_withdrawn', $summary);
        $this->assertArrayHasKey('minimum_cash_out', $summary);
        $this->assertArrayHasKey('can_cash_out', $summary);

        $this->assertEquals(175.00, $summary['available_credit']); // 100 + 75
        $this->assertEquals(25.00, $summary['pending_credit']);
        $this->assertEquals(225.00, $summary['lifetime_earnings']); // 100 + 50 + 75
        $this->assertEquals(50.00, $summary['total_withdrawn']);
        $this->assertEquals(50.00, $summary['minimum_cash_out']);
        $this->assertTrue($summary['can_cash_out']); // 175 >= 50
    }

    /** @test */
    public function it_determines_cash_out_eligibility_correctly()
    {
        // Test case 1: Insufficient credit
        $this->createRevenueDistribution($this->testPerson->id, 25.00, 'processed');
        $this->assertFalse($this->creditService->canCashOut($this->testPerson->id));

        // Test case 2: Sufficient credit
        $this->createRevenueDistribution($this->testPerson->id, 30.00, 'processed');
        $this->assertTrue($this->creditService->canCashOut($this->testPerson->id));
    }

    /** @test */
    public function it_processes_cash_out_with_fifo_logic()
    {
        // Arrange: Create distributions with different dates (FIFO order)
        $oldDate = Carbon::now()->subDays(10);
        $middleDate = Carbon::now()->subDays(5);
        $recentDate = Carbon::now()->subDays(1);

        $distribution1 = $this->createRevenueDistribution($this->testPerson->id, 30.00, 'processed', null, $oldDate);
        $distribution2 = $this->createRevenueDistribution($this->testPerson->id, 40.00, 'processed', null, $middleDate);
        $distribution3 = $this->createRevenueDistribution($this->testPerson->id, 50.00, 'processed', null, $recentDate);

        // Act: Cash out $60 (should take first two distributions)
        $result = $this->creditService->processCashOut($this->testPerson->id, 60.00);

        // Assert
        $this->assertTrue($result['success']);
        $this->assertEquals(60.00, $result['withdrawn_amount']);
        $this->assertEquals(2, $result['distributions_count']);
        $this->assertEquals(50.00, $result['remaining_credit']); // Only distribution3 remains

        // Verify database state
        $distribution1->refresh();
        $distribution2->refresh();
        $distribution3->refresh();

        $this->assertNotNull($distribution1->withdrawn_at);
        $this->assertNotNull($distribution2->withdrawn_at);
        $this->assertNull($distribution3->withdrawn_at);
    }

    /** @test */
    public function it_rejects_cash_out_below_minimum_amount()
    {
        // Arrange
        $this->createRevenueDistribution($this->testPerson->id, 100.00, 'processed');

        // Act & Assert
        $this->expectException(Exception::class);
        $this->expectExceptionMessage('Minimum cash out amount is $50');
        
        $this->creditService->processCashOut($this->testPerson->id, 25.00);
    }

    /** @test */
    public function it_rejects_cash_out_exceeding_available_credit()
    {
        // Arrange
        $this->createRevenueDistribution($this->testPerson->id, 75.00, 'processed');

        // Act & Assert
        $this->expectException(Exception::class);
        $this->expectExceptionMessage('Insufficient credit');
        
        $this->creditService->processCashOut($this->testPerson->id, 100.00);
    }

    /** @test */
    public function it_handles_database_transaction_rollback_on_failure()
    {
        // Arrange
        $this->createRevenueDistribution($this->testPerson->id, 100.00, 'processed');

        // Mock database failure during transaction
        DB::shouldReceive('beginTransaction')->once();
        DB::shouldReceive('commit')->never();
        DB::shouldReceive('rollBack')->once();

        // Force an exception by trying to update a non-existent distribution
        RevenueDistribution::where('receiver_person_id', $this->testPerson->id)
            ->delete(); // Remove all distributions to cause failure

        // Act & Assert
        $this->expectException(Exception::class);
        $this->creditService->processCashOut($this->testPerson->id, 50.00);
    }

    /** @test */
    public function it_retrieves_withdrawal_history_correctly()
    {
        // Arrange: Create distributions with different withdrawal dates
        $date1 = Carbon::now()->subDays(10);
        $date2 = Carbon::now()->subDays(5);
        
        $this->createRevenueDistribution($this->testPerson->id, 30.00, 'processed', $date1);
        $this->createRevenueDistribution($this->testPerson->id, 20.00, 'processed', $date1); // Same date
        $this->createRevenueDistribution($this->testPerson->id, 50.00, 'processed', $date2);
        $this->createRevenueDistribution($this->testPerson->id, 25.00, 'processed'); // Not withdrawn

        // Act
        $history = $this->creditService->getWithdrawalHistory($this->testPerson->id);

        // Assert
        $this->assertCount(2, $history); // Two withdrawal dates
        
        // Check most recent withdrawal first (desc order)
        $this->assertEquals(50.00, $history[0]->total_amount);
        $this->assertEquals(1, $history[0]->distribution_count);
        
        // Check older withdrawal
        $this->assertEquals(50.00, $history[1]->total_amount); // 30 + 20
        $this->assertEquals(2, $history[1]->distribution_count);
    }

    /** @test */
    public function it_gets_eligible_distributions_for_cash_out_preview()
    {
        // Arrange: Create distributions with different dates
        $oldDate = Carbon::now()->subDays(10);
        $recentDate = Carbon::now()->subDays(1);

        $distribution1 = $this->createRevenueDistribution($this->testPerson->id, 30.00, 'processed', null, $oldDate);
        $distribution2 = $this->createRevenueDistribution($this->testPerson->id, 40.00, 'processed', null, $recentDate);
        $distribution3 = $this->createRevenueDistribution($this->testPerson->id, 50.00, 'processed', now()); // Already withdrawn

        // Act: Preview $60 cash out
        $eligible = $this->creditService->getEligibleDistributionsForCashOut($this->testPerson->id, 60.00);

        // Assert: Should select first two distributions in FIFO order
        $this->assertCount(2, $eligible);
        $this->assertEquals($distribution1->id, $eligible[0]->id);
        $this->assertEquals($distribution2->id, $eligible[1]->id);
    }

    /**
     * Helper method to create revenue distribution for testing
     */
    private function createRevenueDistribution(
        int $personId, 
        float $amount, 
        string $status, 
        ?Carbon $withdrawnAt = null,
        ?Carbon $processedAt = null
    ): RevenueDistribution {
        $invoice = Invoice::factory()->create();
        
        return RevenueDistribution::factory()->create([
            'receiver_person_id' => $personId,
            'amount' => $amount,
            'status' => $status,
            'withdrawn_at' => $withdrawnAt,
            'processed_at' => $processedAt ?? ($status === 'processed' ? now() : null),
            'invoice_id' => $invoice->id,
        ]);
    }
}