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
        $startDate = $startDateStr ? Carbon::parse($startDateStr) : Carbon::now();
        $duration = $module->plan_duration ?? 7; // Default to 7 days if not set
        $endDate = $startDate->copy()->addDays($duration - 1); // -1 because start day counts

        return [
            'starting_date' => $startDate->format('Y-m-d'),
            'ending_date' => $endDate->format('Y-m-d'),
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
        $dates = $this->calculatePlanDates($data['alfa_module_id'], $data['starting_date']);
        $data['starting_date'] = $dates['starting_date'];
        $data['ending_date'] = $dates['ending_date'];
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
            'starting_date' => $dates['starting_date'],
            'ending_date' => $dates['ending_date'],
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
     * Create MercadoPago preference for plan purchase
     */
    public function createPlanPaymentPreference(array $data): array
    {
        // Default to tourism module (ID 1) if not provided
        if (!$data['alfa_module_id']) {
            $data['alfa_module_id'] = 1; // Tourism module as default
        }

        // SECURITY: Calculate price server-side based on module
        $serverPrice = $this->getPlanPrice($data['alfa_module_id']);

        // Calculate dates automatically based on module duration
        $dates = $this->calculatePlanDates($data['alfa_module_id']);

        // Create a mock plan product for MercadoPago
        $planProduct = (object) [
            'name' => "Plan de ahorro infinito - {$data['destination']['name']}",
            'id' => 'plan_' . time()
        ];

        $mercadoPagoData = [
            'user_email' => $data['user_email'],
            'total_price' => $serverPrice, // Use SERVER-calculated price
            'alfa_module_id' => $data['alfa_module_id'],
            'city_id' => $data['destination']['id'],
            'starting_date' => $dates['starting_date'],
            'ending_date' => $dates['ending_date'],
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
     * Process MercadoPago plan payment callback
     */
    public function processPlanPayment(string $paymentId): Plan
    {
        $payment = $this->mercadoPago->getPayment($paymentId);
        if (!$payment || $payment->status !== 'approved') {
            throw new \Exception('Payment not approved');
        }

        $reference = json_decode($payment->external_reference, true);
        
        if (!$reference || !isset($reference['plan_type'])) {
            throw new \Exception('Invalid payment reference');
        }

        // Route based on plan type
        if (($reference['plan_type'] ?? null) === 'agency_sale') {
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
                'starting_date' => $reference['starting_date'],
                'ending_date' => $reference['ending_date'],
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
                throw new \Exception('Missing agency person in payment reference');
            }

            // Buyer is the agency (pays the platform)
            $buyerPersonId = $agencyPersonId;
            $sellerPersonId = (int) config('app.platform_person_id', 1);

            // Create invoice
            $invoice = Invoice::create([
                'total_price' => $reference['total_price'],
                'invoice_id' => 'AGT-' . Str::upper(Str::random(8)),
                'buyer_person_id' => $buyerPersonId,
                'seller_person_id' => $sellerPersonId,
                'invoice_type' => 'agency_plan_sale',
            ]);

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

            // Create the plan for the client (invitation flow)
            $plan = Plan::create([
                'user_email' => $reference['user_email'],
                'token' => Str::random(64),
                'active' => false, // client must accept invitation
                'acquisition_method' => 'invitation',
                'starting_date' => $reference['starting_date'],
                'ending_date' => $reference['ending_date'],
                'invoice_id' => $invoice->id,
                'file_id' => null,
                'city_id' => $reference['city_id'] ?? null,
                'neighborhood_id' => $reference['neighborhood_id'] ?? null,
                'alfa_module_id' => $reference['alfa_module_id'],
                'temp_state_id' => $reference['temp_state_id'] ?? null,
                'temp_city_id' => $reference['temp_city_id'] ?? null,
                'temp_neighborhood_id' => $reference['temp_neighborhood_id'] ?? null,
            ]);

            // Link invoice to plan
            $invoice->update(['plan_id' => $plan->id]);

            // Send invitation email to client
            Mail::to($plan->user_email)->send(new PlanInvitationMail($plan));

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

        $currentDate = Carbon::now()->format('Y-m-d');
        $startDate = $plan->starting_date;
        $endDate = $plan->ending_date;

        // Check if plan is currently active (within date range)
        $isCurrentlyActive = $plan->active && 
                            $currentDate >= $startDate && 
                            $currentDate <= $endDate;

        // Determine plan status
        $status = 'inactive';
        $statusMessage = '';

        if (!$plan->active) {
            $status = 'pending_activation';
            $statusMessage = 'Plan pendiente de activación. Revisa tu email para completar el registro.';
        } elseif ($currentDate < $startDate) {
            $status = 'scheduled';
            $statusMessage = "Plan programado para activarse el " . Carbon::parse($startDate)->format('d/m/Y');
        } elseif ($currentDate > $endDate) {
            $status = 'expired';
            $statusMessage = "Plan expirado el " . Carbon::parse($endDate)->format('d/m/Y');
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
            'days_remaining' => $isCurrentlyActive ? Carbon::parse($endDate)->diffInDays($currentDate) : null,
        ];
    }
}
