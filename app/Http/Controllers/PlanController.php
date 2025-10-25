<?php

namespace App\Http\Controllers;

use App\Http\Controllers\Controller;
use App\Models\Plan;
use App\Models\Person;
use App\Models\User;
use App\Models\Invoice;
use App\Models\MercadoPagoInvoice;
use App\Models\AlfaModule;
use App\Http\Requests\StorePlanRequest;
use App\Http\Requests\UpdatePlanRequest;
use App\Http\Resources\PlanResource;
use App\Services\MercadoPagoService;
use Illuminate\Support\Str;
use Illuminate\Support\Facades\Log;
use Carbon\Carbon;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Mail;
use App\Mail\PlanInvitationMail;
use App\Mail\PlanPurchaseConfirmationMail;

class PlanController extends Controller
{
    protected MercadoPagoService $mercadoPago;

    // SECURITY: Plan pricing now managed via AlfaModule.price database field

    public function __construct(MercadoPagoService $mercadoPago)
    {
        $this->mercadoPago = $mercadoPago;
    }

    /**
     * Get server-side plan price from AlfaModule
     * 
     * @param int|null $alfaModuleId
     * @return float
     */
    private function getPlanPrice(?int $alfaModuleId): float
    {
        // Default to first module if none specified
        if (!$alfaModuleId) {
            $alfaModuleId = 1; // Tourism module as default
        }
        
        $module = AlfaModule::find($alfaModuleId);
        
        if (!$module) {
            // Fallback to first available module or default price
            $module = AlfaModule::first();
            if (!$module) {
                return 29.99; // Hard fallback
            }
        }
        
        return (float) $module->price;
    }

    /**
     * Get plan pricing information for frontend display
     * 
     * @return \Illuminate\Http\JsonResponse
     */
    public function getPlanPricing()
    {
        $modules = AlfaModule::all(['id', 'name', 'price']);
        
        $prices = [];
        $defaultPrice = 29.99; // Fallback
        
        foreach ($modules as $module) {
            $prices[strtolower($module->name)] = (float) $module->price;
            if ($module->id == 1) { // Tourism module as default
                $defaultPrice = (float) $module->price;
            }
        }
        
        return response()->json([
            'modules' => $modules,
            'prices' => $prices,
            'default_price' => $defaultPrice
        ]);
    }

    public function index()
    {
        return PlanResource::collection(Plan::all());
    }

    public function store(StorePlanRequest $request)
    {
        $data = $request->validated();
        $data['starting_date'] = Carbon::parse($data['starting_date'])->format('Y-m-d');
        $data['ending_date'] = Carbon::parse($data['ending_date'])->format('Y-m-d');
        $data['token'] = Str::random(64);
        $data['active'] = $data['active'] ?? false;
        $data['acquisition_method'] = 'invitation'; // Plans created via store() are always invitations from agencies/hosts
        $plan = Plan::create($data);

        Mail::to($plan->user_email)->send(new PlanInvitationMail($plan));

        return new PlanResource($plan);
    }

    public function show(Plan $plan)
    {
        return new PlanResource($plan);
    }

    public function update(UpdatePlanRequest $request, Plan $plan)
    {
        $plan->update($request->validated());
        return new PlanResource($plan);
    }

    public function destroy(Plan $plan)
    {
        $plan->delete();
        return response()->noContent();
    }

    public function acceptInvitation(Request $request)
    {
        $data = $request->validate([
            'token' => 'required|string',
            'email' => 'required|email',
            'first_name' => 'required|string',
            'last_name' => 'required|string',
            'password' => 'required|confirmed',
        ]);

        $plan = Plan::where('token', $data['token'])
            ->where('user_email', $data['email'])
            ->where('active', false)
            ->firstOrFail();

        \DB::beginTransaction();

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
                'password' => $data['password'],
                'role' => 'client',
            ]);

            $user->sendEmailVerificationNotification();

            // Mark the plan as active once the user has registered
            $plan->active = true;
            $plan->save();

            \DB::commit();

            return response()->json(['message' => 'Invitation accepted']);
        } catch (\Exception $e) {
            \DB::rollBack();
            return response()->json([
                'message' => 'Failed to accept invitation',
                'error' => $e->getMessage(),
            ], 500);
        }
    }

    public function startMercadoPagoPlanPurchase(Request $request)
    {
        $data = $request->validate([
            'user_email' => 'required|email',
            // SECURITY: Removed price validation - now calculated server-side
            'alfa_module_id' => 'nullable|integer|exists:alfa_modules,id', // Make it optional for now
            'destination' => 'required|array',
            'destination.id' => 'required|integer|exists:cities,id',
            'destination.name' => 'required|string',
            'startDate' => 'required|date',
            'finishDate' => 'required|date|after:startDate',
        ]);

        // Default to tourism module (ID 1) if not provided
        if (!$data['alfa_module_id']) {
            $data['alfa_module_id'] = 1; // Tourism module as default
        }

        // SECURITY: Calculate price server-side based on module
        $serverPrice = $this->getPlanPrice($data['alfa_module_id']);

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
            'starting_date' => Carbon::parse($data['startDate'])->format('Y-m-d'),
            'ending_date' => Carbon::parse($data['finishDate'])->format('Y-m-d'),
            'plan_type' => 'external_purchase'
        ];

        $preference = $this->mercadoPago->createPreference($mercadoPagoData, $planProduct);

        if (!$preference) {
            return response()->json([
                'error' => 'Failed to create MercadoPago preference'
            ], 500);
        }

        $paymentUrl = $preference?->init_point ?? $preference?->sandbox_init_point;

        return response()->json([
            'payment_url' => $paymentUrl,
            'preference_id' => $preference->id
        ]);
    }

    public function mercadoPagoPlanCallback(Request $request)
    {
        $paymentId = $request->query('payment_id');
        if (!$paymentId) {
            return response()->json(['message' => 'Missing payment id'], 400);
        }

        $payment = $this->mercadoPago->getPayment($paymentId);
        if (!$payment || $payment->status !== 'approved') {
            return response()->json(['message' => 'Payment not approved'], 400);
        }

        $reference = json_decode($payment->external_reference, true);
        
        if (!$reference || !isset($reference['plan_type'])) {
            return response()->json(['message' => 'Invalid reference'], 400);
        }

        \DB::beginTransaction();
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

            // Update user role to tourist if user exists
            // $user = User::where('email', $reference['user_email'])->first();
            // if ($user && $user->role !== 'tourist') {
            //     $user->update(['role' => 'tourist']);
            // }

            // Send purchase confirmation email (plan is already active)
            Mail::to($plan->user_email)->send(new PlanPurchaseConfirmationMail($plan));

            // Trigger revenue distribution
            $revenueService = app(\App\Services\RevenueDistributionService::class);
            $revenueService->distributeRevenue($invoice);

            \DB::commit();

            if (!$request->expectsJson()) {
                return redirect('/plan-purchase-success');
            }

            return response()->json([
                'message' => 'Plan purchase successful and invitation sent',
                'plan' => new PlanResource($plan->load(['city', 'invoice'])),
            ]);

        } catch (\Exception $e) {
            \DB::rollBack();
            return response()->json([
                'message' => 'Failed to create plan',
                'error' => $e->getMessage(),
            ], 500);
        }
    }

    public function checkStatus(Request $request)
    {
        $data = $request->validate([
            'email' => 'required|email',
        ]);

        $plan = Plan::where('user_email', $data['email'])
            ->with(['city', 'invoice'])
            ->orderBy('created_at', 'desc')
            ->first();

        if (!$plan) {
            return response()->json([
                'has_plan' => false,
                'message' => 'No se encontró ningún plan para este email.',
            ]);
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

        return response()->json([
            'has_plan' => true,
            'plan' => new PlanResource($plan),
            'status' => $status,
            'status_message' => $statusMessage,
            'is_currently_active' => $isCurrentlyActive,
            'acquisition_method' => $plan->acquisition_method,
            'days_remaining' => $isCurrentlyActive ? Carbon::parse($endDate)->diffInDays($currentDate) : null,
        ]);
    }
}
