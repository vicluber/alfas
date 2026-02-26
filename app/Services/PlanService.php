<?php

namespace App\Services;

use App\Models\Plan;
use App\Models\Person;
use App\Models\User;
use App\Models\Invoice;
use App\Models\MercadoPagoInvoice;
use App\Models\AlfaModule;
use Illuminate\Support\Str;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Facades\Hash;
use Carbon\Carbon;
use App\Mail\PlanInvitationMail;
use App\Mail\PlanPurchaseConfirmationMail;
use Illuminate\Support\Facades\Log;

class PlanService
{
    protected RevenueDistributionService $revenueService;
    protected MercadoPagoService $mercadoPago;

    public function __construct(RevenueDistributionService $revenueService, MercadoPagoService $mercadoPago)
    {
        $this->revenueService = $revenueService;
        $this->mercadoPago = $mercadoPago;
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
                throw new \Exception('No AlfaModule found');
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

    /**
     * Get server-side plan price from AlfaModule
     */
    public function getPlanPrice(?int $alfaModuleId, string $userType = 'client'): float
    {
        // Default to first module if none specified
        if (!$alfaModuleId) {
            $alfaModuleId = 1; // Tourism module as default
        }
        
        $module = AlfaModule::find($alfaModuleId);
        
        if (!$module) {
            // Fallback to first available module
            $module = AlfaModule::first();
            if (!$module) {
                throw new \Exception('No AlfaModule found for pricing');
            }
        }
        
        // Return appropriate price based on user type
        if ($userType === 'agent') {
            return (float) ($module->agent_price ?? $module->client_price ?? 0);
        }
        
        return (float) ($module->client_price ?? 0);
    }

    /**
     * Get plan pricing information for frontend display
     */
    public function getPlanPricingData(string $userType = 'client'): array
    {
        $modules = AlfaModule::all(['id', 'name', 'client_price', 'agent_price', 'plan_duration']);
        
        $prices = [];
        $defaultPrice = 0;
        
        foreach ($modules as $module) {
            $price = $userType === 'agent' 
                ? ($module->agent_price ?? $module->client_price ?? 0)
                : ($module->client_price ?? 0);
                
            $prices[strtolower($module->name)] = (float) $price;
            if ($module->id == 1) { // Tourism module as default
                $defaultPrice = (float) $price;
            }
        }
        
        return [
            'modules' => $modules,
            'prices' => $prices,
            'default_price' => $defaultPrice
        ];
    }

    /**
     * Create plan from store request
     */
    public function createPlanFromStore(array $data): Plan
    {
        // Calculate dates automatically based on module duration and provided start date
        $dates = $this->calculatePlanDates($data['alfa_module_id'], $data['starting_at'] ?? null);
        $data['starting_at'] = $dates['starting_at'];
        $data['ending_at'] = $dates['ending_at'];
        $data['token'] = Str::random(64);
        $data['active'] = $data['active'] ?? false;
        $data['acquisition_method'] = 'invitation'; // Plans created via store() are always invitations from agencies/hosts
        
        $plan = Plan::create($data);

        // Send invitation email
        Mail::to($plan->user_email)->send(new PlanInvitationMail($plan));

        return $plan;
    }

    /**
     * Create a plan invitation (admin initiated)
     */
    public function createPlanInvitation(array $data): Plan
    {
        // Calculate dates automatically based on module duration (starts now)
        $dates = $this->calculatePlanDates($data['alfa_module_id']);

        // Set default values for plan invitation
        $planData = [
            'user_email' => $data['user_email'],
            'alfa_module_id' => $data['alfa_module_id'],
            'starting_at' => $dates['starting_at'],
            'ending_at' => $dates['ending_at'],
            'total_amount' => 0.00, // Free plan
            'token' => Str::random(64),
            'active' => false,
            'acquisition_method' => 'admin_invitation',
            'invoice_id' => null, // No invoice for free plans
            'file_id' => $data['file_id'] ?? null, // Business proof document from external user
            // Plan destination (where it will be used)
            'city_id' => $data['destination_city_id'] ?? null,
            'neighborhood_id' => $data['destination_neighborhood_id'] ?? null,
            // Geographic info for revenue distribution (if provided)
            'temp_state_id' => $data['temp_state_id'] ?? null,
            'temp_city_id' => $data['temp_city_id'] ?? null,
            'temp_neighborhood_id' => $data['temp_neighborhood_id'] ?? null,
        ];

        // Add any additional context data
        if (isset($data['external_user_id'])) {
            $planData['notes'] = 'Recommended by external user ID: ' . $data['external_user_id'];
        }

        $plan = Plan::create($planData);

        // Send invitation email
        Mail::to($plan->user_email)->send(new PlanInvitationMail($plan));

        return $plan;
    }

    /**
     * Accept plan invitation and create user account
     */
    public function acceptPlanInvitation(array $data): array
    {
        $plan = Plan::where('token', $data['token'])
            ->where('user_email', $data['email'])
            ->where('active', false)
            ->firstOrFail();

        // Token expiry: default 7 days since issuance
        $planExpiresAt = $plan->created_at->addDays(config('auth.plan_invitation_token_ttl_days', 30));
        if (now()->greaterThan($planExpiresAt)) {
            // Expire old plan invitations to reduce risk from leaked or stale tokens.
            throw new \Exception('Plan invitation token has expired');
        }

        DB::beginTransaction();

        try {
            $person = Person::create([
                'first_name' => $data['first_name'],
                'last_name' => $data['last_name'],
                'city_id' => $data['city_id'] ?? null,
                'state_id' => $data['state_id'] ?? null,
                'neighborhood_id' => $data['neighborhood_id'] ?? null,
            ]);

            $user = User::create([
                'person_id' => $person->id,
                'username' => $data['email'],
                'email' => $data['email'],
                'password' => Hash::make($data['password']),
                'role' => 'client',
            ]);

            $user->sendEmailVerificationNotification();

            // Mark the plan as active once the user has registered
            $plan->active = true;
            $plan->save();

            DB::commit();

            return [
                'success' => true,
                'message' => 'Invitation accepted',
                'user' => $user,
                'plan' => $plan
            ];
        } catch (\Exception $e) {
            DB::rollBack();
            throw $e;
        }
    }

    /**
     * Create MercadoPago preference for plan purchase.
     * Handles both client (direct) and agent purchases.
     * Pass $agencyPersonId to trigger the agent flow.
     */
    public function createPlanPaymentPreference(array $data, ?int $agencyPersonId = null): array
    {
        if ($agencyPersonId !== null) {
            return $this->createAgencyPlanPaymentPreference($data, $agencyPersonId);
        }

        // --- Client flow ---
        if (!$data['alfa_module_id']) {
            $data['alfa_module_id'] = 1;
        }

        // SECURITY: Calculate price server-side based on module
        $serverPrice = $this->getPlanPrice($data['alfa_module_id']);

        $dates = $this->calculatePlanDates($data['alfa_module_id']);

        $planProduct = (object) [
            'name' => "Plan de ahorro infinito - {$data['destination']['name']}",
            'id' => 'plan_' . time()
        ];

        $mercadoPagoData = [
            'user_email' => $data['user_email'],
            'total_price' => $serverPrice,
            'alfa_module_id' => $data['alfa_module_id'],
            'city_id' => $data['destination']['id'],
            'starting_at' => $dates['starting_at'],
            'ending_at' => $dates['ending_at'],
            'plan_type' => 'external_purchase'
        ];

        $preference = $this->mercadoPago->createPreference($mercadoPagoData, $planProduct);

        if (!$preference) {
            throw new \Exception('Failed to create MercadoPago preference');
        }

        $paymentUrl = $preference?->init_point ?? $preference?->sandbox_init_point;

        return [
            'payment_url' => $paymentUrl,
            'preference_id' => $preference->id
        ];
    }

    /**
     * Agent flow: create MercadoPago preference or bypass to free plan.
     */
    private function createAgencyPlanPaymentPreference(array $data, int $agencyPersonId): array
    {
        $user = auth()->user();
        if ($user && $user->pays_plan === false) {
            return $this->createFreePlanSale($data, $agencyPersonId);
        }

        $agentPerson = Person::with('agency')->find($agencyPersonId);
        $alfaModuleId = $agentPerson?->agency?->alfa_module_id ?? 1;

        Log::info('[PlanService] createAgencyPlanPaymentPreference: agent resolved', [
            'agency_person_id' => $agencyPersonId,
            'alfa_module_id' => $alfaModuleId,
            'agency_id' => $agentPerson?->agency?->id ?? 'none',
        ]);

        $alfaModule = AlfaModule::find($alfaModuleId);
        $planPrice = $alfaModule ? ($alfaModule->agent_price ?? $alfaModule->client_price ?? 0) : 0;

        Log::info('[PlanService] createAgencyPlanPaymentPreference: price resolved', [
            'agent_price' => $alfaModule?->agent_price ?? null,
            'client_price' => $alfaModule?->client_price ?? null,
            'plan_price_used' => $planPrice,
        ]);

        $planDates = $this->calculatePlanDates($alfaModuleId, $data['startDate'] ?? null);

        $planProduct = (object) [
            'name' => "Plan de ahorro infinito - " . ($data['destination']['name'] ?? 'Destino'),
            'id' => 'agency_plan_' . time()
        ];

        $referenceData = [
            'plan_type' => 'agency_sale',
            'user_email' => $data['email'],
            'agency_person_id' => $agencyPersonId,
            'alfa_module_id' => $alfaModuleId,
            'city_id' => $data['destination']['id'] ?? null,
            'neighborhood_id' => $data['destination']['neighborhood_id'] ?? null,
            'starting_at' => $planDates['starting_at'],
            'ending_at' => $planDates['ending_at'],
            'total_price' => $planPrice,
            'temp_state_id' => $data['clientAddress']['state_id'] ?? null,
            'temp_city_id' => $data['clientAddress']['city_id'] ?? null,
            'temp_neighborhood_id' => $data['clientAddress']['neighborhood_id'] ?? null,
        ];

        Log::info('[PlanService] createAgencyPlanPaymentPreference: referenceData prepared', $referenceData);

        $preference = $this->mercadoPago->createPreference($referenceData, $planProduct);

        if (!$preference) {
            Log::error('[PlanService] createAgencyPlanPaymentPreference: MercadoPago returned null', [
                'agency_person_id' => $agencyPersonId,
                'plan_price' => $planPrice,
            ]);
            throw new \Exception('Failed to create MercadoPago preference for agency plan');
        }

        $paymentUrl = $preference?->init_point ?? $preference?->sandbox_init_point;

        Log::info('[PlanService] createAgencyPlanPaymentPreference: preference created', [
            'preference_id' => $preference->id ?? null,
            'payment_url' => $paymentUrl,
        ]);

        return [
            'payment_url' => $paymentUrl,
            'preference_id' => $preference->id,
        ];
    }

    /**
     * Create a free plan (no payment) for agents with pays_plan = false.
     */
    private function createFreePlanSale(array $data, int $agencyPersonId): array
    {
        $agentPerson = Person::with('agency')->find($agencyPersonId);
        $alfaModuleId = $agentPerson?->agency?->alfa_module_id ?? 1;

        $planDates = $this->calculatePlanDates($alfaModuleId, $data['startDate'] ?? null);

        DB::beginTransaction();
        try {
            $invoice = Invoice::create([
                'total_price' => 0,
                'invoice_id' => 'AGT-FREE-' . Str::upper(Str::random(8)),
                'buyer_person_id' => $agencyPersonId,
                'seller_person_id' => (int) config('app.platform_person_id', 1),
                'invoice_type' => 'complimentary_agency_plan',
            ]);

            $clientAddress = $data['clientAddress'] ?? [];
            $plan = Plan::create([
                'user_email' => $data['email'],
                'token' => Str::random(64),
                'active' => false,
                'acquisition_method' => 'invitation',
                'starting_at' => $planDates['starting_at'],
                'ending_at' => $planDates['ending_at'],
                'invoice_id' => $invoice->id,
                'file_id' => null,
                'city_id' => $data['destination']['id'] ?? null,
                'neighborhood_id' => $data['destination']['neighborhood_id'] ?? null,
                'alfa_module_id' => $alfaModuleId,
                'temp_state_id' => $clientAddress['state_id'] ?? null,
                'temp_city_id' => $clientAddress['city_id'] ?? null,
                'temp_neighborhood_id' => $clientAddress['neighborhood_id'] ?? null,
            ]);

            $invoice->update(['plan_id' => $plan->id]);

            Mail::to($plan->user_email)->send(new PlanInvitationMail($plan));

            DB::commit();

            return [
                'success' => true,
                'plan_id' => $plan->id,
                'message' => 'Plan invitation sent successfully',
            ];
        } catch (\Exception $e) {
            DB::rollBack();
            throw $e;
        }
    }

    /**
     * Process MercadoPago plan payment callback
     */
    public function processPlanPayment(string $paymentId): Plan
    {
        $payment = $this->mercadoPago->getPayment($paymentId);

        Log::info('[PlanService] processPlanPayment: payment fetched', [
            'payment_id' => $paymentId,
            'payment_status' => $payment?->status ?? 'null (payment not found)',
            'payment_status_detail' => $payment?->status_detail ?? null,
            'external_reference_raw' => $payment?->external_reference ?? null,
        ]);

        if (!$payment || $payment->status !== 'approved') {
            Log::warning('[PlanService] processPlanPayment: payment not approved or missing', [
                'payment_id' => $paymentId,
                'status' => $payment?->status ?? 'not found',
            ]);
            throw new \Exception('Payment not approved');
        }

        $reference = json_decode($payment->external_reference, true);

        Log::info('[PlanService] processPlanPayment: reference decoded', [
            'plan_type' => $reference['plan_type'] ?? 'missing',
            'user_email' => $reference['user_email'] ?? 'missing',
            'total_price' => $reference['total_price'] ?? 'missing',
            'alfa_module_id' => $reference['alfa_module_id'] ?? 'missing',
            'city_id' => $reference['city_id'] ?? 'missing',
            'agency_person_id' => $reference['agency_person_id'] ?? 'not present (client flow)',
        ]);

        if (!$reference || !isset($reference['plan_type'])) {
            Log::error('[PlanService] processPlanPayment: invalid or missing plan_type in reference', [
                'external_reference_raw' => $payment->external_reference,
            ]);
            throw new \Exception('Invalid payment reference');
        }

        // Route based on plan type
        if (($reference['plan_type'] ?? null) === 'agency_sale') {
            Log::info('[PlanService] processPlanPayment: routing to processAgencyPlanPayment');
            return $this->processAgencyPlanPayment($payment, $reference);
        }

        DB::beginTransaction();
        try {
            // Get buyer person (user who purchased the plan)
            $user = User::where('email', $reference['user_email'])->first();
            $buyerPersonId = $user ? $user->person_id : null;

            // Create invoice
            $invoice = Invoice::create([
                'total_price' => $reference['total_price'],
                'invoice_id' => 'PLN-' . Str::upper(Str::random(8)),
                'buyer_person_id' => $buyerPersonId,
                'seller_person_id' => 1, // Plan purchases are sold by Alfas (admin person id 1)
                'invoice_type' => 'direct_plan_purchase',
            ]);

            // Create MercadoPago invoice record
            MercadoPagoInvoice::create([
                'invoice_id' => $invoice->id,
                'payment_id' => $payment->id,
                'status' => $payment->status,
                'status_detail' => $payment->status_detail ?? null,
                'payment_type_id' => $payment->payment_type_id ?? null,
                'payment_method_id' => $payment->payment_method_id ?? null,
                'preference_id' => $payment->order->id ?? null,
                'external_reference' => $payment->external_reference ?? null,
            ]);

            // Create the plan
            $plan = Plan::create([
                'user_email' => $reference['user_email'],
                'token' => Str::random(64),
                'active' => true, // Immediately active for direct payments (no invitation needed)
                'acquisition_method' => 'purchase', // User bought this plan directly
                'starting_at' => $reference['starting_at'] ?? null,
                'ending_at' => $reference['ending_at'] ?? null,
                'invoice_id' => $invoice->id,
                'file_id' => null, // No file for external purchases
                'city_id' => $reference['city_id'],
                'alfa_module_id' => $reference['alfa_module_id'],
            ]);

            // Update invoice with plan_id to establish two-way relationship
            $invoice->update(['plan_id' => $plan->id]);

            // Send purchase confirmation email (plan is already active)
            Mail::to($plan->user_email)->send(new PlanPurchaseConfirmationMail($plan));

            // Trigger revenue distribution
            $this->revenueService->distributeRevenue($invoice);

            DB::commit();

            return $plan->load(['city', 'invoice']);

        } catch (\Exception $e) {
            DB::rollBack();
            throw $e;
        }
    }

    /**
     * Process MercadoPago payment for agency-paid plan sale
     */
    private function processAgencyPlanPayment($payment, array $reference): Plan
    {
        DB::beginTransaction();
        try {
            $agencyPersonId = $reference['agency_person_id'] ?? null;
            if (!$agencyPersonId) {
                Log::error('[PlanService] processAgencyPlanPayment: agency_person_id missing from reference', [
                    'reference' => $reference,
                ]);
                throw new \Exception('Missing agency person in payment reference');
            }

            // Buyer is the agency (pays the platform)
            $buyerPersonId = $agencyPersonId;
            $sellerPersonId = (int) config('app.platform_person_id', 1);

            Log::info('[PlanService] processAgencyPlanPayment: creating invoice', [
                'buyer_person_id' => $buyerPersonId,
                'seller_person_id' => $sellerPersonId,
                'total_price' => $reference['total_price'],
            ]);

            // Create invoice
            $invoice = Invoice::create([
                'total_price' => $reference['total_price'],
                'invoice_id' => 'AGT-' . Str::upper(Str::random(8)),
                'buyer_person_id' => $buyerPersonId,
                'seller_person_id' => $sellerPersonId,
                'invoice_type' => 'agency_plan_sale',
            ]);

            Log::info('[PlanService] processAgencyPlanPayment: invoice created', ['invoice_id' => $invoice->id]);

            // Record MercadoPago invoice
            MercadoPagoInvoice::create([
                'invoice_id' => $invoice->id,
                'payment_id' => $payment->id,
                'status' => $payment->status,
                'status_detail' => $payment->status_detail ?? null,
                'payment_type_id' => $payment->payment_type_id ?? null,
                'payment_method_id' => $payment->payment_method_id ?? null,
                'preference_id' => $payment->order->id ?? null,
                'external_reference' => $payment->external_reference ?? null,
            ]);

            Log::info('[PlanService] processAgencyPlanPayment: creating plan', [
                'user_email' => $reference['user_email'],
                'city_id' => $reference['city_id'] ?? null,
                'neighborhood_id' => $reference['neighborhood_id'] ?? null,
                'alfa_module_id' => $reference['alfa_module_id'],
                'starting_at' => $reference['starting_at'] ?? null,
                'ending_at' => $reference['ending_at'] ?? null,
            ]);

            // Create the plan for the client (invitation flow)
            $plan = Plan::create([
                'user_email' => $reference['user_email'],
                'token' => Str::random(64),
                'active' => false, // client must accept invitation
                'acquisition_method' => 'invitation',
                'starting_at' => $reference['starting_at'] ?? null,
                'ending_at' => $reference['ending_at'] ?? null,
                'invoice_id' => $invoice->id,
                'file_id' => null,
                'city_id' => $reference['city_id'] ?? null,
                'neighborhood_id' => $reference['neighborhood_id'] ?? null,
                'alfa_module_id' => $reference['alfa_module_id'],
                'temp_state_id' => $reference['temp_state_id'] ?? null,
                'temp_city_id' => $reference['temp_city_id'] ?? null,
                'temp_neighborhood_id' => $reference['temp_neighborhood_id'] ?? null,
            ]);

            Log::info('[PlanService] processAgencyPlanPayment: plan created', ['plan_id' => $plan->id]);

            // Link invoice to plan
            $invoice->update(['plan_id' => $plan->id]);

            // Send invitation email to client
            Mail::to($plan->user_email)->send(new PlanInvitationMail($plan));

            // Trigger revenue distribution
            $this->revenueService->distributeRevenue($invoice);

            DB::commit();

            Log::info('[PlanService] processAgencyPlanPayment: completed successfully', [
                'plan_id' => $plan->id,
                'invoice_id' => $invoice->id,
            ]);

            return $plan->load(['city', 'invoice']);

        } catch (\Exception $e) {
            DB::rollBack();
            Log::error('[PlanService] processAgencyPlanPayment: failed, rolling back', [
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString(),
            ]);
            throw $e;
        }
    }

    /**
     * Check plan status for a user email
     */
    public function checkPlanStatus(string $email): array
    {
        $plan = Plan::where('user_email', $email)
            ->with(['city', 'invoice', 'alfaModule'])
            ->orderBy('created_at', 'desc')
            ->first();

        if (!$plan) {
            return [
                'has_plan' => false,
                'message' => 'No se encontró ningún plan para este email.',
            ];
        }

        $now = Carbon::now();
        $startAt = Carbon::parse($plan->starting_at);
        $endAt = Carbon::parse($plan->ending_at);

        // Check if plan is currently active (within date range)
        $isCurrentlyActive = $plan->active && $now->between($startAt, $endAt);

        // Determine plan status
        $status = 'inactive';
        $statusMessage = '';

        if (!$plan->active) {
            $status = 'pending_activation';
            $statusMessage = 'Plan pendiente de activación. Revisa tu email para completar el registro.';
        } elseif ($now->lt($startAt)) {
            $status = 'scheduled';
            $statusMessage = "Plan programado para activarse el " . $startAt->format('d/m/Y H:i');
        } elseif ($now->gt($endAt)) {
            $status = 'expired';
            $statusMessage = "Plan expirado el " . $endAt->format('d/m/Y H:i');
        } else {
            $status = 'active';
            $statusMessage = 'Plan activo y válido';
        }

        return [
            'has_plan' => true,
            'plan' => $plan,
            'status' => $status,
            'status_message' => $statusMessage,
            'is_currently_active' => $isCurrentlyActive,
            'acquisition_method' => $plan->acquisition_method,
            'days_remaining' => $isCurrentlyActive ? $now->diffInDays($endAt) : null,
        ];
    }
}
