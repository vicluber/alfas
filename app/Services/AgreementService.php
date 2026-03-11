<?php

namespace App\Services;

use App\Models\Agreement;
use App\Mail\AgreementInvitationMail;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Str;
use Carbon\Carbon;
use Exception;

/**
 * AgreementService handles business logic for creating agency agreements
 * 
 * Extracted from AgencyController::createAgreement() to improve separation of concerns.
 * This service encapsulates the process of:
 * 1. Agreement data validation and processing
 * 2. Agreement creation with proper token generation
 * 3. Email invitation sending
 * 4. Transaction management
 */
class AgreementService
{
    /**
     * Create a new agency agreement with email invitation
     * 
     * @param array $agreementData - Validated agreement data
     * @param int $agencyId - ID of the agency creating the agreement
     * @return Agreement - The created agreement
     * @throws Exception - If agreement creation fails
     */
    public function createAgreement(array $agreementData, int $agencyId): Agreement
    {
        DB::beginTransaction();

        try {
            // Step 1: Create agreement with proper configuration
            $agreement = $this->createAgreementRecord($agreementData, $agencyId);

            // Step 2: Send invitation email to host
            $this->sendAgreementInvitation($agreement);

            DB::commit();

            return $agreement;

        } catch (Exception $e) {
            DB::rollBack();
            throw new Exception("Failed to create agreement: " . $e->getMessage());
        }
    }

    /**
     * Create agreement record with proper configuration
     * 
     * Moved from AgencyController::createAgreement() lines 148-157
     */
    private function createAgreementRecord(array $agreementData, int $agencyId): Agreement
    {
        return Agreement::create([
            'agency_id' => $agencyId,
            'business_id' => null, // Will be set when host accepts
            'start_date' => !empty($agreementData['startDate']) ? Carbon::parse($agreementData['startDate'])->format('Y-m-d') : null,
            'end_date' => !empty($agreementData['finishDate']) ? Carbon::parse($agreementData['finishDate'])->format('Y-m-d') : null,
            'profit' => $agreementData['profitable'],
            'token' => Str::random(64),
            'host_email' => $agreementData['email'],
            'accepted' => false,
        ]);
    }

    /**
     * Send agreement invitation email to the host
     * 
     * Moved from AgencyController::createAgreement() line 160
     */
    private function sendAgreementInvitation(Agreement $agreement): void
    {
        Mail::to($agreement->host_email)->send(new AgreementInvitationMail($agreement));
    }

    /**
     * Validate agreement data before processing
     * 
     * Business rules validation for agreement creation
     */
    public function validateAgreementData(array $agreementData): void
    {
        if (empty($agreementData['email'])) {
            throw new Exception("Host email is required");
        }

        if (!filter_var($agreementData['email'], FILTER_VALIDATE_EMAIL)) {
            throw new Exception("Invalid email format");
        }

        // Validate date order only if both dates are provided
        if (!empty($agreementData['startDate']) && !empty($agreementData['finishDate'])) {
            $startDate = Carbon::parse($agreementData['startDate']);
            $endDate = Carbon::parse($agreementData['finishDate']);

            if ($endDate->lte($startDate)) {
                throw new Exception("End date must be after start date");
            }
        }

        // Validate profitable field if required
        if (!isset($agreementData['profitable'])) {
            throw new Exception("Profit status is required");
        }

        // Additional business rule: prevent duplicate agreements
        $this->validateNoDuplicateAgreement($agreementData);
    }

    /**
     * Check for duplicate agreements with the same email and overlapping dates
     */
    private function validateNoDuplicateAgreement(array $agreementData): void
    {
        $startDate = Carbon::parse($agreementData['startDate']);
        $endDate = Carbon::parse($agreementData['finishDate']);

        $existingAgreement = Agreement::where('host_email', $agreementData['email'])
            ->where(function ($query) use ($startDate, $endDate) {
                $query->where(function ($q) use ($startDate, $endDate) {
                    // New agreement starts within existing agreement
                    $q->where('start_date', '<=', $startDate)
                      ->where('end_date', '>=', $startDate);
                })->orWhere(function ($q) use ($startDate, $endDate) {
                    // New agreement ends within existing agreement
                    $q->where('start_date', '<=', $endDate)
                      ->where('end_date', '>=', $endDate);
                })->orWhere(function ($q) use ($startDate, $endDate) {
                    // New agreement encompasses existing agreement
                    $q->where('start_date', '>=', $startDate)
                      ->where('end_date', '<=', $endDate);
                });
            })
            ->where('accepted', true) // Only check accepted agreements
            ->first();

        if ($existingAgreement) {
            throw new Exception("An active agreement already exists for this host during the specified dates");
        }
    }

    /**
     * Get agreement statistics for an agency
     */
    public function getAgreementStats(int $agencyId): array
    {
        return [
            'total_agreements' => Agreement::where('agency_id', $agencyId)->count(),
            'accepted_agreements' => Agreement::where('agency_id', $agencyId)->where('accepted', true)->count(),
            'pending_agreements' => Agreement::where('agency_id', $agencyId)->where('accepted', false)->count(),
            'active_agreements' => Agreement::where('agency_id', $agencyId)
                ->where('accepted', true)
                ->where('start_date', '<=', now())
                ->where('end_date', '>=', now())
                ->count(),
        ];
    }
}