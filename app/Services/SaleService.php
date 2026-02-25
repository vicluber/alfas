<?php

namespace App\Services;

use App\Models\Invoice;
use App\Models\Plan;
use App\Models\User;
use App\Models\AlfaModule;
use App\Mail\PlanInvitationMail;
use App\Services\MercadoPagoService;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Str;
use Carbon\Carbon;
use Exception;
use App\Models\Person;
use Illuminate\Support\Facades\Log;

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
    protected MercadoPagoService $mercadoPago;

    public function __construct(RevenueDistributionService $revenueService, MercadoPagoService $mercadoPago)
    {
        $this->revenueService = $revenueService;
        $this->mercadoPago = $mercadoPago;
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
            // Step 1: Get agent's alfa module for pricing and plan type
            $agentPerson = Person::with('agency')->find($agencyPersonId);
            $alfaModuleId = $agentPerson?->agency?->alfa_module_id ?? 1; // Default to tourism

            // Step 2: Create invoice with proper buyer/seller assignment
            $invoice = $this->createSaleInvoice($saleData, $agencyPersonId, $alfaModuleId);

            // Step 3: Create plan linked to the invoice
            $plan = $this->createPlanFromSale($saleData, $invoice->id, $agencyPersonId, $alfaModuleId);

            // Update invoice with plan_id to establish two-way relationship
            $invoice->update(['plan_id' => $plan->id]);

            // Step 4: Process revenue distribution
            $this->revenueService->distributeRevenue($invoice);

            // Step 5: Send plan invitation email
            $this->sendPlanInvitation($plan);

            DB::commit();

            // Return both entities with their relationships loaded
            $invoice->load(['plan.city']);
            $plan->load(['city', 'alfaModule']);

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
     * Create a MercadoPago preference for an agency-paid plan sale
     * Or bypass payment if the agency user has pays_plan = false
     */
    public function createPlanSalePreference(array $saleData, int $agencyPersonId): array
    {
        // Check if this agency user bypasses payment
        $user = auth()->user();
        if ($user && $user->pays_plan === false) {
            return $this->createFreePlanSale($saleData, $agencyPersonId);
        }

        // Step 1: Get agent's alfa module for pricing and plan type
        $agentPerson = Person::with('agency')->find($agencyPersonId);
        $alfaModuleId = $agentPerson?->agency?->alfa_module_id ?? 1; // Default to tourism

        Log::info('[SaleService] createPlanSalePreference: agent resolved', [
            'agency_person_id' => $agencyPersonId,
            'alfa_module_id' => $alfaModuleId,
            'agency_id' => $agentPerson?->agency?->id ?? 'none',
        ]);

        // Step 2: Calculate server-side price (agent price)
        $alfaModule = AlfaModule::find($alfaModuleId);
        $planPrice = $alfaModule ? ($alfaModule->agent_price ?? $alfaModule->client_price ?? 0) : 0;

        Log::info('[SaleService] createPlanSalePreference: price resolved', [
            'alfa_module_id' => $alfaModuleId,
            'agent_price' => $alfaModule?->agent_price ?? null,
            'client_price' => $alfaModule?->client_price ?? null,
            'plan_price_used' => $planPrice,
        ]);

        // Step 3: Calculate plan dates based on module duration
        $planDates = $this->calculatePlanDates($alfaModuleId, $saleData['startDate'] ?? null);

        // Step 4: Build MercadoPago preference
        $product = (object) [
            'name' => "Plan de ahorro infinito - " . ($saleData['destination']['name'] ?? 'Destino'),
            'id' => 'agency_plan_' . time()
        ];

        $referenceData = [
            'plan_type' => 'agency_sale',
            'user_email' => $saleData['email'], // client email
            'agency_person_id' => $agencyPersonId,
            'alfa_module_id' => $alfaModuleId,
            'city_id' => $saleData['destination']['id'] ?? null,
            'neighborhood_id' => $saleData['destination']['neighborhood_id'] ?? null,
            'starting_at' => $planDates['starting_at'],
            'ending_at' => $planDates['ending_at'],
            'total_price' => $planPrice,
            'temp_state_id' => $saleData['clientAddress']['state_id'] ?? null,
            'temp_city_id' => $saleData['clientAddress']['city_id'] ?? null,
            'temp_neighborhood_id' => $saleData['clientAddress']['neighborhood_id'] ?? null,
        ];

        Log::info('[SaleService] createPlanSalePreference: referenceData prepared', $referenceData);

        $preference = $this->mercadoPago->createPreference($referenceData, $product);

        if (!$preference) {
            Log::error('[SaleService] createPlanSalePreference: MercadoPago returned null preference', [
                'agency_person_id' => $agencyPersonId,
                'plan_price' => $planPrice,
            ]);
            throw new Exception('Failed to create MercadoPago preference for agency sale');
        }

        $paymentUrl = $preference?->init_point ?? $preference?->sandbox_init_point;

        Log::info('[SaleService] createPlanSalePreference: preference created', [
            'preference_id' => $preference->id ?? null,
            'payment_url' => $paymentUrl,
        ]);

        return [
            'payment_url' => $paymentUrl,
            'preference_id' => $preference->id,
        ];
    }

    /**
     * Create a free plan sale (no MercadoPago payment)
     * Used when agency user has pays_plan = false
     */
    public function createFreePlanSale(array $saleData, int $agencyPersonId): array
    {
        DB::beginTransaction();

        try {
            // Step 1: Get agent's alfa module
            $agentPerson = Person::with('agency')->find($agencyPersonId);
            $alfaModuleId = $agentPerson?->agency?->alfa_module_id ?? 1;

            // Step 2: Calculate plan dates
            $planDates = $this->calculatePlanDates($alfaModuleId, $saleData['startDate'] ?? null);

            // Step 3: Create invoice with amount = 0 and special type
            $invoiceId = 'AGT-FREE-' . Str::upper(Str::random(8));
            $invoice = Invoice::create([
                'total_price' => 0,
                'invoice_id' => $invoiceId,
                'buyer_person_id' => $agencyPersonId,
                'seller_person_id' => (int) config('app.platform_person_id', 1),
                'invoice_type' => 'complimentary_agency_plan',
            ]);

            // Step 4: Create plan (same structure as paid flow)
            $clientAddress = $saleData['clientAddress'] ?? [];
            $plan = Plan::create([
                'user_email' => $saleData['email'],
                'token' => Str::random(64),
                'active' => false, // Client must accept invitation
                'acquisition_method' => 'invitation',
                'starting_at' => $planDates['starting_at'],
                'ending_at' => $planDates['ending_at'],
                'invoice_id' => $invoice->id,
                'file_id' => null,
                'city_id' => $saleData['destination']['id'] ?? null,
                'neighborhood_id' => $saleData['destination']['neighborhood_id'] ?? null,
                'alfa_module_id' => $alfaModuleId,
                'temp_state_id' => $clientAddress['state_id'] ?? null,
                'temp_city_id' => $clientAddress['city_id'] ?? null,
                'temp_neighborhood_id' => $clientAddress['neighborhood_id'] ?? null,
            ]);

            // Step 5: Link invoice to plan
            $invoice->update(['plan_id' => $plan->id]);

            // Step 6: Send invitation email to client
            Mail::to($plan->user_email)->send(new PlanInvitationMail($plan));

            // Skip revenue distribution for $0 invoices (no value to distribute)

            DB::commit();

            // Return success WITHOUT payment_url
            return [
                'success' => true,
                'plan_id' => $plan->id,
                'message' => 'Plan invitation sent successfully',
            ];

        } catch (Exception $e) {
            DB::rollBack();
            throw new Exception("Failed to create free plan sale: " . $e->getMessage());
        }
    }

    /**
     * Create invoice for the sale with proper buyer/seller assignment
     * Uses alfa module pricing instead of agent's external price
     */
    private function createSaleInvoice(array $saleData, int $agencyPersonId, int $alfaModuleId): Invoice
    {
        // Find client person for buyer assignment
        $clientUser = User::where('email', $saleData['email'])->first();
        $clientPersonId = $clientUser ? $clientUser->person_id : null;

        // Get the alfa module pricing
        $alfaModule = AlfaModule::find($alfaModuleId);
        $planPrice = $alfaModule ? ($alfaModule->agent_price ?? $alfaModule->client_price ?? 0) : 0;

        // Generate internal invoice ID
        $invoiceId = 'AGT-' . date('Ymd') . '-' . str_pad($agencyPersonId, 4, '0', STR_PAD_LEFT) . '-' . time();

        return Invoice::create([
            'total_price' => $planPrice,
            'invoice_id' => $invoiceId,
            'buyer_person_id' => $clientPersonId,
            'seller_person_id' => $agencyPersonId,
            'invoice_type' => 'agency_plan_sale',
        ]);
    }

    /**
     * Create plan from sale data with proper date formatting and configuration
     */
    private function createPlanFromSale(array $saleData, int $invoiceId, int $agencyPersonId, int $alfaModuleId): Plan
    {
        // Calculate end date automatically based on alfa module duration
        $planDates = $this->calculatePlanDates($alfaModuleId, $saleData['startDate']);
        $startAt = $planDates['starting_at'];
        $endAt = $planDates['ending_at'];
        
        // Extract client address data for revenue distribution
        $clientAddress = $saleData['clientAddress'] ?? [];

        return Plan::create([
            'user_email' => $saleData['email'],
            'token' => Str::random(64),
            'active' => false,
            'starting_at' => $startAt,
            'ending_at' => $endAt,
            'invoice_id' => $invoiceId,
            'file_id' => null, // No file upload needed anymore
            'city_id' => $saleData['destination']['id'] ?? null,
            'neighborhood_id' => $saleData['destination']['neighborhood_id'] ?? null,
            'alfa_module_id' => $alfaModuleId,
            'acquisition_method' => 'invitation',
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
        $startAt = $startDateStr ? Carbon::parse($startDateStr) : Carbon::now();
        $duration = $module->plan_duration ?? 7; // Default to 7 days if not set
        $endAt = $startAt->copy()->addDays($duration); // Exact duration from start time

        return [
            'starting_at' => $startAt->format('Y-m-d H:i:s'),
            'ending_at' => $endAt->format('Y-m-d H:i:s'),
            'duration_days' => $duration
        ];
    }
}
