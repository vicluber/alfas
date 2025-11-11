<?php

namespace App\Services;

use App\Models\File;
use App\Models\Invoice;
use App\Models\Plan;
use App\Models\User;
use App\Models\AlfaModule;
use App\Mail\PlanInvitationMail;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Str;
use Carbon\Carbon;
use Exception;

/**
 * SaleService handles the complex business logic for creating plan sales
 * 
 * Extracted from AgencyController::createSale() to improve separation of concerns.
 * This service encapsulates the multi-step process of:
 * 1. File handling and storage
 * 2. Invoice creation with buyer/seller assignment
 * 3. Plan creation and configuration
 * 4. Revenue distribution processing
 * 5. Email notification sending
 */
class SaleService
{
    protected RevenueDistributionService $revenueService;

    public function __construct(RevenueDistributionService $revenueService)
    {
        $this->revenueService = $revenueService;
    }

    /**
     * Create a complete plan sale with all associated entities
     * 
     * @param array $saleData - Validated sale data from request
     * @param int $agencyPersonId - ID of the agency person creating the sale
     * @return array - Contains created invoice and plan
     * @throws Exception - If any step of the sale creation fails
     */
    public function createPlanSale(array $saleData, int $agencyPersonId): array
    {
        DB::beginTransaction();

        try {
            // Step 1: Handle file upload if provided
            $fileId = $this->handleFileUpload($saleData['file'] ?? null);

            // Step 2: Create invoice with proper buyer/seller assignment
            $invoice = $this->createSaleInvoice($saleData, $agencyPersonId);

            // Step 3: Create plan linked to the invoice
            $plan = $this->createPlanFromSale($saleData, $invoice->id, $fileId, $agencyPersonId);

            // Step 4: Process revenue distribution
            $this->revenueService->distributeRevenue($invoice);

            // Step 5: Send plan invitation email
            $this->sendPlanInvitation($plan);

            DB::commit();

            // Return both entities with their relationships loaded
            $invoice->load(['plan.city']);
            $plan->load(['city', 'file']);

            return [
                'invoice' => $invoice,
                'plan' => $plan,
            ];

        } catch (Exception $e) {
            DB::rollBack();
            throw new Exception("Failed to create plan sale: " . $e->getMessage());
        }
    }

    /**
     * Handle file upload and create File record
     * 
     * Moved from AgencyController::createSale() lines 61-70
     */
    private function handleFileUpload(?array $fileData): ?int
    {
        if (!$fileData) {
            return null;
        }

        $file = File::create([
            'file_name' => $fileData['original_file_name'],
            'mime_type' => $fileData['mime_type'],
            'file_path' => $fileData['stored_file_name'],
        ]);

        return $file->id;
    }

    /**
     * Create invoice for the sale with proper buyer/seller assignment
     * 
     * Moved from AgencyController::createSale() lines 72-83
     */
    private function createSaleInvoice(array $saleData, int $agencyPersonId): Invoice
    {
        // Find client person for buyer assignment
        $clientUser = User::where('email', $saleData['email'])->first();
        $clientPersonId = $clientUser ? $clientUser->person_id : null;

        return Invoice::create([
            'total_price' => $saleData['price'],
            'invoice_id' => $saleData['invoiceNumber'],
            'buyer_person_id' => $clientPersonId,
            'seller_person_id' => $agencyPersonId,
            'invoice_type' => 'agency_plan_sale',
        ]);
    }

    /**
     * Create plan from sale data with proper date formatting and configuration
     * 
     * Moved from AgencyController::createSale() lines 85-109
     */
    private function createPlanFromSale(array $saleData, int $invoiceId, ?int $fileId, int $agencyPersonId): Plan
    {
        // Get the agent's user module to determine the plan type
        $agentUser = User::where('person_id', $agencyPersonId)->first();
        $userModuleId = $agentUser ? $agentUser->alfa_module_id : 1; // Default to tourism if not found
        
        // Calculate end date automatically based on alfa module duration
        $planDates = $this->calculatePlanDates($userModuleId, $saleData['startDate']);
        $startDate = $planDates['starting_date'];
        $endDate = $planDates['ending_date'];
        
        // Extract client address data for revenue distribution
        $clientAddress = $saleData['clientAddress'] ?? [];

        return Plan::create([
            'user_email' => $saleData['email'],
            'token' => Str::random(64),
            'active' => false,
            'starting_date' => $startDate,
            'ending_date' => $endDate,
            'invoice_id' => $invoiceId,
            'file_id' => $fileId,
            'city_id' => $saleData['destination']['id'] ?? null,
            'alfa_module_id' => $userModuleId,
            // Store temporary client address for revenue distribution
            'temp_state_id' => $clientAddress['state_id'] ?? null,
            'temp_city_id' => $clientAddress['city_id'] ?? null,
            'temp_neighborhood_id' => $clientAddress['neighborhood_id'] ?? null,
        ]);
    }

    /**
     * Send plan invitation email to the client
     * 
     * Moved from AgencyController::createSale() line 116
     */
    private function sendPlanInvitation(Plan $plan): void
    {
        Mail::to($plan->user_email)->send(new PlanInvitationMail($plan));
    }

    /**
     * Validate sale data before processing
     * 
     * Additional validation logic that can be expanded
     */
    public function validateSaleData(array $saleData): void
    {
        if (empty($saleData['email'])) {
            throw new Exception("Client email is required");
        }

        if (empty($saleData['price']) || $saleData['price'] <= 0) {
            throw new Exception("Valid price is required");
        }

        if (empty($saleData['startDate'])) {
            throw new Exception("Start date is required");
        }

        // Validate start date is not in the past
        $startDate = Carbon::parse($saleData['startDate']);
        if ($startDate->lt(Carbon::today())) {
            throw new Exception("Start date cannot be in the past");
        }
    }

    /**
     * Calculate plan dates based on alfa module duration
     */
    private function calculatePlanDates(int $alfaModuleId, ?string $startDateStr = null): array
    {
        // Get module for duration calculation
        $module = AlfaModule::find($alfaModuleId);
        if (!$module) {
            $module = AlfaModule::first(); // Fallback to first module
            if (!$module) {
                throw new Exception('No AlfaModule found');
            }
        }

        // Calculate dates automatically based on module duration
        $startDate = $startDateStr ? Carbon::parse($startDateStr) : Carbon::now();
        $duration = $module->plan_duration ?? 7; // Default to 7 days if not set
        $endDate = $startDate->copy()->addDays($duration - 1); // -1 because start day counts

        return [
            'starting_date' => $startDate->format('Y-m-d'),
            'ending_date' => $endDate->format('Y-m-d'),
            'duration_days' => $duration
        ];
    }
}