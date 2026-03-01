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
     */
    public function createPlanPaymentPreference(array $data): array
    {
        if (!$data['alfa_module_id']) {
            $data['alfa_module_id'] = 1;
        }

        $serverPrice = $this->getPlanPrice($data['alfa_module_id']);
        $dates = $this->calculatePlanDates($data['alfa_module_id']);

        Log::info('[Plan] Creating preference', [
            'user_email' => $data['user_email'],
            'alfa_module_id' => $data['alfa_module_id'],
            'price' => $serverPrice,
            'city_id' => $data['destination']['id'],
            'starting_at' => $dates['starting_at'],
            'ending_at' => $dates['ending_at'],
        ]);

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
            Log::error('[Plan] MercadoPago returned null preference', [
                'user_email' => $data['user_email'],
                'price' => $serverPrice,
                'alfa_module_id' => $data['alfa_module_id'],
            ]);
            throw new \Exception('Failed to create MercadoPago preference');
        }

        Log::info('[Plan] Preference created', [
            'preference_id' => $preference->id,
            'user_email' => $data['user_email'],
        ]);

        return [
            'payment_url' => $preference->init_point ?? $preference->sandbox_init_point,
            'preference_id' => $preference->id
        ];
    }

    /**
     * Process MercadoPago plan payment callback
     */
    public function processPlanPayment(string $paymentId): Plan
    {
        Log::info('[Plan] Callback received', ['payment_id' => $paymentId]);

        $payment = $this->mercadoPago->getPayment($paymentId);

        if (!$payment) {
            Log::error('[Plan] Payment not found in MercadoPago', ['payment_id' => $paymentId]);
            throw new \Exception('Payment not approved');
        }

        if ($payment->status !== 'approved') {
            Log::warning('[Plan] Payment not approved', [
                'payment_id' => $paymentId,
                'status' => $payment->status,
                'status_detail' => $payment->status_detail ?? null,
            ]);
            throw new \Exception('Payment not approved');
        }

        $reference = json_decode($payment->external_reference, true);

        if (!$reference || !isset($reference['plan_type'])) {
            Log::error('[Plan] Invalid or missing external_reference', [
                'payment_id' => $paymentId,
                'external_reference_raw' => $payment->external_reference,
            ]);
            throw new \Exception('Invalid payment reference');
        }

        Log::info('[Plan] Payment approved, processing', [
            'payment_id' => $paymentId,
            'user_email' => $reference['user_email'] ?? null,
            'total_price' => $reference['total_price'] ?? null,
            'alfa_module_id' => $reference['alfa_module_id'] ?? null,
            'city_id' => $reference['city_id'] ?? null,
            'payment_method' => $payment->payment_method_id ?? null,
        ]);

        DB::beginTransaction();
        try {
            $user = User::where('email', $reference['user_email'])->first();
            $buyerPersonId = $user ? $user->person_id : null;

            if (!$buyerPersonId) {
                Log::warning('[Plan] Buyer user not found — invoice buyer_person_id will be null', [
                    'user_email' => $reference['user_email'],
                ]);
            }

            $invoice = Invoice::create([
                'total_price' => $reference['total_price'],
                'invoice_id' => 'PLN-' . Str::upper(Str::random(8)),
                'buyer_person_id' => $buyerPersonId,
                'seller_person_id' => 1,
                'invoice_type' => 'direct_plan_purchase',
            ]);

            Log::info('[Plan] Invoice created', ['invoice_id' => $invoice->id, 'invoice_code' => $invoice->invoice_id]);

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

            $plan = Plan::create([
                'user_email' => $reference['user_email'],
                'token' => Str::random(64),
                'active' => true,
                'acquisition_method' => 'purchase',
                'starting_at' => $reference['starting_at'] ?? null,
                'ending_at' => $reference['ending_at'] ?? null,
                'invoice_id' => $invoice->id,
                'file_id' => null,
                'city_id' => $reference['city_id'],
                'alfa_module_id' => $reference['alfa_module_id'],
            ]);

            $invoice->update(['plan_id' => $plan->id]);

            Log::info('[Plan] Plan created', [
                'plan_id' => $plan->id,
                'user_email' => $plan->user_email,
                'active' => $plan->active,
                'starting_at' => $plan->starting_at,
                'ending_at' => $plan->ending_at,
            ]);

            Mail::to($plan->user_email)->send(new PlanPurchaseConfirmationMail($plan));

            Log::info('[Plan] Confirmation email sent', ['user_email' => $plan->user_email]);

            $this->revenueService->distributeRevenue($invoice);

            DB::commit();

            Log::info('[Plan] Payment processed successfully', [
                'plan_id' => $plan->id,
                'invoice_id' => $invoice->id,
                'payment_id' => $paymentId,
            ]);

            return $plan->load(['city', 'invoice']);

        } catch (\Exception $e) {
            DB::rollBack();
            Log::error('[Plan] Failed to process payment — transaction rolled back', [
                'payment_id' => $paymentId,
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
