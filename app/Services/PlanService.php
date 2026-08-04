<?php

namespace App\Services;

use App\Models\Plan;
use App\Models\Person;
use App\Models\User;
use App\Models\Agreement;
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
        $module = AlfaModule::find($alfaModuleId);
        if (!$module) {
            throw new \Exception("AlfaModule {$alfaModuleId} not found");
        }

        if (!$module->plan_duration) {
            throw new \Exception("AlfaModule {$alfaModuleId} has no plan_duration configured");
        }

        $startAt = $startDateStr ? Carbon::parse($startDateStr) : Carbon::now();
        $endAt = $startAt->copy()->addDays($module->plan_duration);

        return [
            'starting_at' => $startAt->format('Y-m-d H:i:s'),
            'ending_at' => $endAt->format('Y-m-d H:i:s'),
            'duration_days' => $module->plan_duration
        ];
    }

    /**
     * Get server-side plan price from AlfaModule
     */
    public function getPlanPrice(int $alfaModuleId): float
    {
        $module = AlfaModule::find($alfaModuleId);
        if (!$module) {
            throw new \Exception("AlfaModule {$alfaModuleId} not found");
        }

        if (!$module->client_price) {
            throw new \Exception("AlfaModule {$alfaModuleId} has no client_price configured");
        }

        return (float) $module->client_price;
    }

    /**
     * Get plan pricing information for frontend display
     */
    public function getPlanPricingData(): array
    {
        $modules = AlfaModule::all(['id', 'name', 'client_price', 'plan_duration']);

        return ['modules' => $modules];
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
    public function activatePlanForExistingUser(array $data): array
    {
        $plan = Plan::where('token', $data['token'])
            ->where('user_email', $data['email'])
            ->where('active', false)
            ->firstOrFail();

        $planExpiresAt = $plan->created_at->addDays(config('auth.plan_invitation_token_ttl_days', 30));
        if (now()->greaterThan($planExpiresAt)) {
            throw new \Exception('Plan invitation token has expired');
        }

        $user = User::where('email', $data['email'])->whereNotNull('email_verified_at')->first();
        if (!$user) {
            throw new \Exception('No verified user found for this email');
        }

        $plan->active = true;
        $plan->save();

        return ['success' => true, 'message' => 'Plan activated'];
    }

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
     * Create MercadoPago preference for a CLIENT purchasing their own plan.
     * Client pays client_price. Plan activates immediately after payment.
     */
    public function createClientPlanPreference(array $data): array
    {
        if (!$data['alfa_module_id']) {
            throw new \Exception('alfa_module_id is required');
        }

        $module = AlfaModule::find($data['alfa_module_id']);
        if (!$module) {
            throw new \Exception("AlfaModule {$data['alfa_module_id']} not found");
        }
        if (!$module->client_price) {
            throw new \Exception("AlfaModule {$data['alfa_module_id']} has no client_price configured");
        }

        $dates = $this->calculatePlanDates($data['alfa_module_id'], $data['starting_at'] ?? null);

        Log::info('[Plan:Client] Creating preference', [
            'user_email' => $data['user_email'],
            'alfa_module_id' => $data['alfa_module_id'],
            'price' => $module->client_price,
            'city_id' => $data['destination']['id'],
            'neighborhood_id' => $data['destination']['neighborhood_id'] ?? null,
            'starting_at' => $dates['starting_at'],
            'ending_at' => $dates['ending_at'],
        ]);

        $preference = $this->mercadoPago->createPreference([
            'plan_type'      => 'external_purchase',
            'user_email'     => $data['user_email'],
            'total_price'    => (float) $module->client_price,
            'alfa_module_id' => $data['alfa_module_id'],
            'city_id'        => $data['destination']['id'],
            'neighborhood_id' => $data['destination']['neighborhood_id'] ?? null,
            'starting_at'    => $dates['starting_at'],
            'ending_at'      => $dates['ending_at'],
        ], (object) [
            'name' => "Plan de ahorro infinito - {$data['destination']['name']}",
        ]);

        if (!$preference) {
            Log::error('[Plan:Client] MercadoPago returned null preference', [
                'user_email' => $data['user_email'],
                'alfa_module_id' => $data['alfa_module_id'],
            ]);
            throw new \Exception('Failed to create MercadoPago preference');
        }

        Log::info('[Plan:Client] Preference created', [
            'preference_id' => $preference->id,
            'user_email' => $data['user_email'],
        ]);

        return [
            'payment_url'   => $preference->init_point ?? $preference->sandbox_init_point,
            'preference_id' => $preference->id,
        ];
    }

    /**
     * Create MercadoPago preference for an AGENT purchasing a plan for a client.
     * Agent pays agent_price. Plan is inactive until client registers via invitation email.
     */
    public function createAgentPlanPreference(array $data, int $agencyPersonId): array
    {
        if (!$data['alfa_module_id']) {
            throw new \Exception('alfa_module_id is required');
        }

        $module = AlfaModule::find($data['alfa_module_id']);
        if (!$module) {
            throw new \Exception("AlfaModule {$data['alfa_module_id']} not found");
        }
        if (!$module->agent_price) {
            throw new \Exception("AlfaModule {$data['alfa_module_id']} has no agent_price configured");
        }

        $dates = $this->calculatePlanDates($data['alfa_module_id'], $data['starting_at'] ?? null);

        Log::info('[Plan:Agent] Creating preference', [
            'agency_person_id' => $agencyPersonId,
            'user_email'       => $data['user_email'],
            'alfa_module_id'   => $data['alfa_module_id'],
            'price'            => $module->agent_price,
            'city_id'          => $data['destination']['id'],
            'neighborhood_id'  => $data['destination']['neighborhood_id'] ?? null,
            'starting_at'      => $dates['starting_at'],
            'ending_at'        => $dates['ending_at'],
        ]);

        $preference = $this->mercadoPago->createPreference([
            'plan_type'        => 'agency_sale',
            'user_email'       => $data['user_email'],
            'agency_person_id' => $agencyPersonId,
            'total_price'      => (float) $module->agent_price,
            'alfa_module_id'   => $data['alfa_module_id'],
            'city_id'          => $data['destination']['id'],
            'neighborhood_id'  => $data['destination']['neighborhood_id'] ?? null,
            'starting_at'      => $dates['starting_at'],
            'ending_at'        => $dates['ending_at'],
        ], (object) [
            'name' => "Plan de ahorro infinito - {$data['destination']['name']}",
        ]);

        if (!$preference) {
            Log::error('[Plan:Agent] MercadoPago returned null preference', [
                'agency_person_id' => $agencyPersonId,
                'user_email'       => $data['user_email'],
                'alfa_module_id'   => $data['alfa_module_id'],
            ]);
            throw new \Exception('Failed to create MercadoPago preference for agent plan');
        }

        Log::info('[Plan:Agent] Preference created', [
            'preference_id' => $preference->id,
            'user_email'    => $data['user_email'],
        ]);

        return [
            'payment_url'   => $preference->init_point ?? $preference->sandbox_init_point,
            'preference_id' => $preference->id,
        ];
    }

    /**
     * Entry point for the MercadoPago callback.
     * Verifies the payment, then routes to the correct processor based on plan_type.
     */
    public function processPlanPayment(string $paymentId): Plan
    {
        Log::info('[Plan] Callback received', ['payment_id' => $paymentId]);

        $payment = $this->mercadoPago->getPayment($paymentId);

        if (!$payment) {
            Log::error('[Plan] Payment not found in MercadoPago', ['payment_id' => $paymentId]);
            throw new \Exception('Payment not found');
        }

        if ($payment->status !== 'approved') {
            Log::warning('[Plan] Payment not approved', [
                'payment_id'    => $paymentId,
                'status'        => $payment->status,
                'status_detail' => $payment->status_detail ?? null,
            ]);
            throw new \Exception('Payment not approved');
        }

        $reference = json_decode($payment->external_reference, true);

        if (!$reference || !isset($reference['plan_type'])) {
            Log::error('[Plan] Invalid or missing external_reference', [
                'payment_id'             => $paymentId,
                'external_reference_raw' => $payment->external_reference,
            ]);
            throw new \Exception('Invalid payment reference');
        }

        Log::info('[Plan] Payment approved — routing to processor', [
            'payment_id'    => $paymentId,
            'plan_type'     => $reference['plan_type'],
            'user_email'    => $reference['user_email'] ?? null,
            'total_price'   => $reference['total_price'] ?? null,
            'payment_method' => $payment->payment_method_id ?? null,
        ]);

        if ($reference['plan_type'] === 'agency_sale') {
            return $this->processAgentPayment($payment, $reference);
        }

        if ($reference['plan_type'] === 'host_sale') {
            return $this->processHostPayment($payment, $reference);
        }

        return $this->processClientPayment($payment, $reference);
    }

    /**
     * Process a CLIENT plan payment.
     * Buyer = client. Plan activates immediately. Sends purchase confirmation email.
     */
    private function processClientPayment(object $payment, array $reference): Plan
    {
        Log::info('[Plan:Client] Processing payment', [
            'payment_id'  => $payment->id,
            'user_email'  => $reference['user_email'],
            'total_price' => $reference['total_price'],
        ]);

        DB::beginTransaction();
        try {
            $user = User::where('email', $reference['user_email'])->first();
            $buyerPersonId = $user?->person_id;

            if (!$buyerPersonId) {
                Log::warning('[Plan:Client] Buyer user not found — buyer_person_id will be null', [
                    'user_email' => $reference['user_email'],
                ]);
            }

            $invoice = Invoice::create([
                'total_price'      => $reference['total_price'],
                'invoice_id'       => 'PLN-' . Str::upper(Str::random(8)),
                'buyer_person_id'  => $buyerPersonId,
                'seller_person_id' => 1,
                'invoice_type'     => 'direct_plan_purchase',
            ]);

            Log::info('[Plan:Client] Invoice created', ['invoice_id' => $invoice->id, 'code' => $invoice->invoice_id]);

            MercadoPagoInvoice::create([
                'invoice_id'       => $invoice->id,
                'payment_id'       => $payment->id,
                'status'           => $payment->status,
                'status_detail'    => $payment->status_detail ?? null,
                'payment_type_id'  => $payment->payment_type_id ?? null,
                'payment_method_id' => $payment->payment_method_id ?? null,
                'preference_id'    => $payment->order->id ?? null,
                'external_reference' => $payment->external_reference ?? null,
            ]);

            $plan = Plan::create([
                'user_email'         => $reference['user_email'],
                'token'              => Str::random(64),
                'active'             => true,
                'acquisition_method' => 'purchase',
                'starting_at'        => $reference['starting_at'],
                'ending_at'          => $reference['ending_at'],
                'invoice_id'         => $invoice->id,
                'city_id'            => $reference['city_id'],
                'neighborhood_id'    => $reference['neighborhood_id'] ?? null,
                'alfa_module_id'     => $reference['alfa_module_id'],
            ]);

            $invoice->update([
                'plan_id'        => $plan->id,
                'status'         => 'paid',
                'payment_status' => 'completed',
                'paid_at'        => now(),
                'total_paid'     => $payment->transaction_amount,
            ]);

            Log::info('[Plan:Client] Plan created — active immediately', [
                'plan_id'     => $plan->id,
                'user_email'  => $plan->user_email,
                'starting_at' => $plan->starting_at,
                'ending_at'   => $plan->ending_at,
            ]);

            Mail::to($plan->user_email)->send(new PlanPurchaseConfirmationMail($plan));

            Log::info('[Plan:Client] Confirmation email sent', ['user_email' => $plan->user_email]);

            $this->revenueService->distributeRevenue($invoice);

            DB::commit();

            Log::info('[Plan:Client] Payment processed successfully', [
                'plan_id'    => $plan->id,
                'invoice_id' => $invoice->id,
                'payment_id' => $payment->id,
            ]);

            return $plan->load(['city', 'invoice']);

        } catch (\Exception $e) {
            DB::rollBack();
            Log::error('[Plan:Client] Failed — transaction rolled back', [
                'payment_id' => $payment->id,
                'error'      => $e->getMessage(),
                'trace'      => $e->getTraceAsString(),
            ]);
            throw $e;
        }
    }

    /**
     * Process an AGENT plan payment.
     * Buyer = agency. Plan is inactive until client registers via invitation email.
     */
    private function processAgentPayment(object $payment, array $reference): Plan
    {
        $agencyPersonId = $reference['agency_person_id'] ?? null;

        if (!$agencyPersonId) {
            Log::error('[Plan:Agent] agency_person_id missing from reference', [
                'payment_id' => $payment->id,
                'reference'  => $reference,
            ]);
            throw new \Exception('agency_person_id missing from payment reference');
        }

        Log::info('[Plan:Agent] Processing payment', [
            'payment_id'       => $payment->id,
            'agency_person_id' => $agencyPersonId,
            'user_email'       => $reference['user_email'],
            'total_price'      => $reference['total_price'],
        ]);

        $agencyId = Person::find($agencyPersonId)?->agency_id;

        DB::beginTransaction();
        try {
            $invoice = Invoice::create([
                'total_price'      => $reference['total_price'],
                'invoice_id'       => 'AGT-' . Str::upper(Str::random(8)),
                'buyer_person_id'  => $agencyPersonId,
                'seller_person_id' => (int) config('app.platform_person_id', 1),
                'agency_id'        => $agencyId,
                'invoice_type'     => 'agency_plan_sale',
            ]);

            Log::info('[Plan:Agent] Invoice created', ['invoice_id' => $invoice->id, 'code' => $invoice->invoice_id]);

            MercadoPagoInvoice::create([
                'invoice_id'        => $invoice->id,
                'payment_id'        => $payment->id,
                'status'            => $payment->status,
                'status_detail'     => $payment->status_detail ?? null,
                'payment_type_id'   => $payment->payment_type_id ?? null,
                'payment_method_id' => $payment->payment_method_id ?? null,
                'preference_id'     => $payment->order->id ?? null,
                'external_reference' => $payment->external_reference ?? null,
            ]);

            $plan = Plan::create([
                'user_email'         => $reference['user_email'],
                'token'              => Str::random(64),
                'active'             => false,
                'acquisition_method' => 'invitation',
                'starting_at'        => $reference['starting_at'],
                'ending_at'          => $reference['ending_at'],
                'invoice_id'         => $invoice->id,
                'city_id'            => $reference['city_id'],
                'neighborhood_id'    => $reference['neighborhood_id'] ?? null,
                'alfa_module_id'     => $reference['alfa_module_id'],
            ]);

            $invoice->update([
                'plan_id'        => $plan->id,
                'status'         => 'paid',
                'payment_status' => 'completed',
                'paid_at'        => now(),
                'total_paid'     => $payment->transaction_amount,
            ]);

            Log::info('[Plan:Agent] Plan created — inactive, awaiting client registration', [
                'plan_id'          => $plan->id,
                'user_email'       => $plan->user_email,
                'agency_person_id' => $agencyPersonId,
                'starting_at'      => $plan->starting_at,
                'ending_at'        => $plan->ending_at,
            ]);

            Mail::to($plan->user_email)->send(new PlanInvitationMail($plan));

            Log::info('[Plan:Agent] Invitation email sent', ['user_email' => $plan->user_email]);

            $this->revenueService->distributeRevenue($invoice);

            DB::commit();

            Log::info('[Plan:Agent] Payment processed successfully', [
                'plan_id'    => $plan->id,
                'invoice_id' => $invoice->id,
                'payment_id' => $payment->id,
            ]);

            return $plan->load(['city', 'invoice']);

        } catch (\Exception $e) {
            DB::rollBack();
            Log::error('[Plan:Agent] Failed — transaction rolled back', [
                'payment_id' => $payment->id,
                'error'      => $e->getMessage(),
                'trace'      => $e->getTraceAsString(),
            ]);
            throw $e;
        }
    }

    /**
     * Create MercadoPago preference for a HOST purchasing a plan for a guest.
     * Host pays agent_price. Plan is inactive until guest registers via invitation email.
     */
    public function createHostPlanPreference(array $data, int $hostPersonId): array
    {
        if (!$data['alfa_module_id']) {
            throw new \Exception('alfa_module_id is required');
        }

        $module = AlfaModule::find($data['alfa_module_id']);
        if (!$module) {
            throw new \Exception("AlfaModule {$data['alfa_module_id']} not found");
        }
        if (!$module->agent_price) {
            throw new \Exception("AlfaModule {$data['alfa_module_id']} has no agent_price configured");
        }

        $dates = $this->calculatePlanDates($data['alfa_module_id'], $data['starting_at'] ?? null);

        Log::info('[Plan:Host] Creating preference', [
            'host_person_id' => $hostPersonId,
            'user_email'     => $data['user_email'],
            'alfa_module_id' => $data['alfa_module_id'],
            'price'          => $module->agent_price,
            'city_id'        => $data['city_id'],
            'neighborhood_id' => $data['neighborhood_id'] ?? null,
            'starting_at'    => $dates['starting_at'],
            'ending_at'      => $dates['ending_at'],
        ]);

        $preference = $this->mercadoPago->createPreference([
            'plan_type'      => 'host_sale',
            'user_email'     => $data['user_email'],
            'host_person_id' => $hostPersonId,
            'total_price'    => (float) $module->agent_price,
            'alfa_module_id' => $data['alfa_module_id'],
            'city_id'        => $data['city_id'],
            'neighborhood_id' => $data['neighborhood_id'] ?? null,
            'starting_at'    => $dates['starting_at'],
            'ending_at'      => $dates['ending_at'],
        ], (object) [
            'name' => "Plan de ahorro infinito - Invitación Host",
        ]);

        if (!$preference) {
            Log::error('[Plan:Host] MercadoPago returned null preference', [
                'host_person_id' => $hostPersonId,
                'user_email'     => $data['user_email'],
                'alfa_module_id' => $data['alfa_module_id'],
            ]);
            throw new \Exception('Failed to create MercadoPago preference for host plan');
        }

        Log::info('[Plan:Host] Preference created', [
            'preference_id' => $preference->id,
            'user_email'    => $data['user_email'],
        ]);

        return [
            'payment_url'   => $preference->init_point ?? $preference->sandbox_init_point,
            'preference_id' => $preference->id,
        ];
    }

    /**
     * Process a HOST plan payment.
     * Buyer = host. Plan is inactive until guest registers via invitation email.
     */
    private function processHostPayment(object $payment, array $reference): Plan
    {
        $hostPersonId = $reference['host_person_id'] ?? null;

        if (!$hostPersonId) {
            Log::error('[Plan:Host] host_person_id missing from reference', [
                'payment_id' => $payment->id,
                'reference'  => $reference,
            ]);
            throw new \Exception('host_person_id missing from payment reference');
        }

        Log::info('[Plan:Host] Processing payment', [
            'payment_id'     => $payment->id,
            'host_person_id' => $hostPersonId,
            'user_email'     => $reference['user_email'],
            'total_price'    => $reference['total_price'],
        ]);

        $hostPerson = Person::find($hostPersonId);
        $agencyId = null;
        if ($hostPerson?->business_id) {
            $agreement = Agreement::where('business_id', $hostPerson->business_id)->first();
            $agencyId = $agreement?->agency_id;
        }

        DB::beginTransaction();
        try {
            $invoice = Invoice::create([
                'total_price'      => $reference['total_price'],
                'invoice_id'       => 'HST-' . Str::upper(Str::random(8)),
                'buyer_person_id'  => $hostPersonId,
                'seller_person_id' => $hostPersonId,
                'agency_id'        => $agencyId,
                'invoice_type'     => 'host_plan_sale',
            ]);

            Log::info('[Plan:Host] Invoice created', ['invoice_id' => $invoice->id, 'code' => $invoice->invoice_id]);

            MercadoPagoInvoice::create([
                'invoice_id'         => $invoice->id,
                'payment_id'         => $payment->id,
                'status'             => $payment->status,
                'status_detail'      => $payment->status_detail ?? null,
                'payment_type_id'    => $payment->payment_type_id ?? null,
                'payment_method_id'  => $payment->payment_method_id ?? null,
                'preference_id'      => $payment->order->id ?? null,
                'external_reference' => $payment->external_reference ?? null,
            ]);

            $plan = Plan::create([
                'user_email'         => $reference['user_email'],
                'token'              => Str::random(64),
                'active'             => false,
                'acquisition_method' => 'invitation',
                'starting_at'        => $reference['starting_at'],
                'ending_at'          => $reference['ending_at'],
                'invoice_id'         => $invoice->id,
                'city_id'            => $reference['city_id'],
                'neighborhood_id'    => $reference['neighborhood_id'] ?? null,
                'alfa_module_id'     => $reference['alfa_module_id'],
            ]);

            $invoice->update([
                'plan_id'        => $plan->id,
                'status'         => 'paid',
                'payment_status' => 'completed',
                'paid_at'        => now(),
                'total_paid'     => $payment->transaction_amount,
            ]);

            Log::info('[Plan:Host] Plan created — inactive, awaiting guest registration', [
                'plan_id'        => $plan->id,
                'user_email'     => $plan->user_email,
                'host_person_id' => $hostPersonId,
                'starting_at'    => $plan->starting_at,
                'ending_at'      => $plan->ending_at,
            ]);

            Mail::to($plan->user_email)->send(new PlanInvitationMail($plan));

            Log::info('[Plan:Host] Invitation email sent', ['user_email' => $plan->user_email]);

            $this->revenueService->distributeRevenue($invoice);

            DB::commit();

            Log::info('[Plan:Host] Payment processed successfully', [
                'plan_id'    => $plan->id,
                'invoice_id' => $invoice->id,
                'payment_id' => $payment->id,
            ]);

            return $plan->load(['city', 'invoice']);

        } catch (\Exception $e) {
            DB::rollBack();
            Log::error('[Plan:Host] Failed — transaction rolled back', [
                'payment_id' => $payment->id,
                'error'      => $e->getMessage(),
                'trace'      => $e->getTraceAsString(),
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
