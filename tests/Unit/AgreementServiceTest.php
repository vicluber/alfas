<?php

namespace Tests\Unit;

use Tests\TestCase;
use App\Services\AgreementService;
use App\Models\Agreement;
use App\Models\Agency;
use App\Mail\AgreementInvitationMail;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Facades\DB;
use Carbon\Carbon;
use Exception;

class AgreementServiceTest extends TestCase
{
    use RefreshDatabase;

    protected AgreementService $agreementService;
    protected Agency $testAgency;

    protected function setUp(): void
    {
        parent::setUp();
        $this->agreementService = new AgreementService();
        $this->testAgency = Agency::factory()->create();
        
        // Mock mail system
        Mail::fake();
    }

    /** @test */
    public function it_creates_agreement_successfully()
    {
        // Arrange
        $agreementData = $this->getValidAgreementData();

        // Act
        $agreement = $this->agreementService->createAgreement($agreementData, $this->testAgency->id);

        // Assert
        $this->assertInstanceOf(Agreement::class, $agreement);
        $this->assertEquals($this->testAgency->id, $agreement->agency_id);
        $this->assertNull($agreement->business_id); // Should be null initially
        $this->assertEquals('2024-12-01', $agreement->start_date);
        $this->assertEquals('2024-12-31', $agreement->end_date);
        $this->assertTrue($agreement->profit);
        $this->assertEquals('host@example.com', $agreement->host_email);
        $this->assertFalse($agreement->accepted);
        $this->assertNotNull($agreement->token);
        $this->assertEquals(64, strlen($agreement->token)); // Token should be 64 characters
    }

    /** @test */
    public function it_sends_agreement_invitation_email()
    {
        // Arrange
        $agreementData = $this->getValidAgreementData();

        // Act
        $agreement = $this->agreementService->createAgreement($agreementData, $this->testAgency->id);

        // Assert
        Mail::assertSent(AgreementInvitationMail::class, function ($mail) use ($agreement) {
            return $mail->hasTo('host@example.com') && 
                   $mail->agreement->id === $agreement->id;
        });
    }

    /** @test */
    public function it_validates_required_fields()
    {
        // Test missing email
        $this->expectException(Exception::class);
        $this->expectExceptionMessage('Host email is required');
        
        $agreementData = $this->getValidAgreementData();
        unset($agreementData['email']);
        
        $this->agreementService->validateAgreementData($agreementData);
    }

    /** @test */
    public function it_validates_email_format()
    {
        // Test invalid email format
        $this->expectException(Exception::class);
        $this->expectExceptionMessage('Invalid email format');
        
        $agreementData = $this->getValidAgreementData();
        $agreementData['email'] = 'invalid-email';
        
        $this->agreementService->validateAgreementData($agreementData);
    }

    /** @test */
    public function it_validates_required_dates()
    {
        // Test missing start date
        $this->expectException(Exception::class);
        $this->expectExceptionMessage('Start and end dates are required');
        
        $agreementData = $this->getValidAgreementData();
        unset($agreementData['startDate']);
        
        $this->agreementService->validateAgreementData($agreementData);
    }

    /** @test */
    public function it_validates_date_order()
    {
        // Test end date before start date
        $this->expectException(Exception::class);
        $this->expectExceptionMessage('End date must be after start date');
        
        $agreementData = $this->getValidAgreementData();
        $agreementData['startDate'] = '2024-12-31';
        $agreementData['finishDate'] = '2024-12-01';
        
        $this->agreementService->validateAgreementData($agreementData);
    }

    /** @test */
    public function it_validates_profitable_field_is_set()
    {
        // Test missing profitable field
        $this->expectException(Exception::class);
        $this->expectExceptionMessage('Profit status is required');
        
        $agreementData = $this->getValidAgreementData();
        unset($agreementData['profitable']);
        
        $this->agreementService->validateAgreementData($agreementData);
    }

    /** @test */
    public function it_prevents_duplicate_overlapping_agreements()
    {
        // Arrange: Create an existing accepted agreement
        Agreement::factory()->create([
            'host_email' => 'host@example.com',
            'start_date' => '2024-12-01',
            'end_date' => '2024-12-31',
            'accepted' => true,
        ]);

        // Act & Assert: Try to create overlapping agreement
        $this->expectException(Exception::class);
        $this->expectExceptionMessage('An active agreement already exists for this host during the specified dates');
        
        $agreementData = [
            'email' => 'host@example.com',
            'startDate' => '2024-12-15', // Overlaps with existing
            'finishDate' => '2025-01-15',
            'profitable' => true,
        ];
        
        $this->agreementService->validateAgreementData($agreementData);
    }

    /** @test */
    public function it_allows_agreements_with_non_accepted_existing_agreements()
    {
        // Arrange: Create an existing non-accepted agreement
        Agreement::factory()->create([
            'host_email' => 'host@example.com',
            'start_date' => '2024-12-01',
            'end_date' => '2024-12-31',
            'accepted' => false, // Not accepted
        ]);

        // Act & Assert: Should allow overlapping non-accepted agreement
        $agreementData = [
            'email' => 'host@example.com',
            'startDate' => '2024-12-15',
            'finishDate' => '2025-01-15',
            'profitable' => true,
        ];
        
        // Should not throw exception
        $this->agreementService->validateAgreementData($agreementData);
        $this->assertTrue(true); // If we reach here, validation passed
    }

    /** @test */
    public function it_allows_non_overlapping_agreements_for_same_host()
    {
        // Arrange: Create an existing accepted agreement
        Agreement::factory()->create([
            'host_email' => 'host@example.com',
            'start_date' => '2024-12-01',
            'end_date' => '2024-12-31',
            'accepted' => true,
        ]);

        // Act & Assert: Should allow non-overlapping agreement
        $agreementData = [
            'email' => 'host@example.com',
            'startDate' => '2025-01-01', // After existing agreement
            'finishDate' => '2025-01-31',
            'profitable' => true,
        ];
        
        // Should not throw exception
        $this->agreementService->validateAgreementData($agreementData);
        $this->assertTrue(true);
    }

    /** @test */
    public function it_handles_transaction_rollback_on_failure()
    {
        // Arrange: Force a database error by using invalid data
        $agreementData = $this->getValidAgreementData();
        
        // Mock Mail to throw exception during sending
        Mail::shouldReceive('to->send')->andThrow(new Exception('Email service failed'));

        // Act & Assert
        $this->expectException(Exception::class);
        $this->expectExceptionMessage('Failed to create agreement');
        
        $this->agreementService->createAgreement($agreementData, $this->testAgency->id);

        // Verify no agreement was created
        $this->assertEquals(0, Agreement::count());
    }

    /** @test */
    public function it_passes_validation_with_valid_data()
    {
        // Should not throw any exception
        $agreementData = $this->getValidAgreementData();
        
        $this->agreementService->validateAgreementData($agreementData);
        
        // If we reach here, validation passed
        $this->assertTrue(true);
    }

    /** @test */
    public function it_handles_different_profitable_values()
    {
        // Test with profitable = false
        $agreementData = $this->getValidAgreementData();
        $agreementData['profitable'] = false;

        $agreement = $this->agreementService->createAgreement($agreementData, $this->testAgency->id);

        $this->assertFalse($agreement->profit);
    }

    /** @test */
    public function it_formats_dates_correctly()
    {
        // Test with different date formats
        $agreementData = [
            'email' => 'host@example.com',
            'startDate' => '12/01/2024', // Different format
            'finishDate' => '12/31/2024',
            'profitable' => true,
        ];

        $agreement = $this->agreementService->createAgreement($agreementData, $this->testAgency->id);

        // Should be converted to Y-m-d format
        $this->assertEquals('2024-12-01', $agreement->start_date);
        $this->assertEquals('2024-12-31', $agreement->end_date);
    }

    /** @test */
    public function it_provides_agreement_statistics()
    {
        // Arrange: Create various agreements for the agency
        Agreement::factory()->create(['agency_id' => $this->testAgency->id, 'accepted' => true]);
        Agreement::factory()->create(['agency_id' => $this->testAgency->id, 'accepted' => false]);
        Agreement::factory()->create(['agency_id' => $this->testAgency->id, 'accepted' => true]);
        
        // Create active agreement (current date within range)
        Agreement::factory()->create([
            'agency_id' => $this->testAgency->id,
            'accepted' => true,
            'start_date' => Carbon::now()->subDays(5),
            'end_date' => Carbon::now()->addDays(5),
        ]);
        
        // Create agreement for different agency (should not count)
        $otherAgency = Agency::factory()->create();
        Agreement::factory()->create(['agency_id' => $otherAgency->id, 'accepted' => true]);

        // Act
        $stats = $this->agreementService->getAgreementStats($this->testAgency->id);

        // Assert
        $this->assertEquals(4, $stats['total_agreements']);
        $this->assertEquals(3, $stats['accepted_agreements']);
        $this->assertEquals(1, $stats['pending_agreements']);
        $this->assertEquals(1, $stats['active_agreements']);
    }

    /** @test */
    public function it_generates_unique_tokens()
    {
        // Create multiple agreements and verify tokens are unique
        $tokens = [];
        
        for ($i = 0; $i < 5; $i++) {
            $agreementData = $this->getValidAgreementData();
            $agreementData['email'] = "host{$i}@example.com";
            
            $agreement = $this->agreementService->createAgreement($agreementData, $this->testAgency->id);
            $tokens[] = $agreement->token;
        }

        // All tokens should be unique
        $this->assertEquals(5, count(array_unique($tokens)));
    }

    /**
     * Helper method to get valid agreement data for testing
     */
    private function getValidAgreementData(): array
    {
        return [
            'email' => 'host@example.com',
            'startDate' => '2024-12-01',
            'finishDate' => '2024-12-31',
            'profitable' => true,
        ];
    }
}