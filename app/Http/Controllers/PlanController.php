<?php

namespace App\Http\Controllers;

use App\Http\Controllers\Controller;
use App\Models\Person;
use App\Models\Plan;
use App\Models\User;
use App\Http\Requests\StorePlanRequest;
use App\Http\Requests\UpdatePlanRequest;
use App\Http\Resources\PlanResource;
use App\Services\PlanService;
use Illuminate\Http\Request;
use Illuminate\Validation\Rules\Password as PasswordRule;
use Illuminate\Support\Facades\Log;

class PlanController extends Controller
{
    protected PlanService $planService;

    /**
     * REFACTORED: Moved complex business logic to PlanService
     * Previous implementation was 376+ lines of mixed HTTP/business logic
     * Now controller focuses on HTTP concerns only
     */
    public function __construct(PlanService $planService)
    {
        $this->planService = $planService;
    }

    /**
     * Get plan pricing information for frontend display
     */
    public function getPlanPricing()
    {
        $pricingData = $this->planService->getPlanPricingData();
        return response()->json($pricingData);
    }

    public function index()
    {
        return PlanResource::collection(Plan::all());
    }

    public function startHostPlanPurchase(Request $request)
    {
        $request->validate([
            'user_email'  => 'required|email',
            'starting_at' => 'required|date',
        ]);

        try {
            $hostPerson = Person::with('business')->find(auth()->user()->person_id);

            if (!$hostPerson) {
                throw new \Exception('Host person record not found');
            }
            if (!$hostPerson->business) {
                throw new \Exception('Host has no associated business');
            }
            if (!$hostPerson->business->alfa_module_id) {
                throw new \Exception('Host business has no alfa_module_id configured');
            }
            if (!$hostPerson->business->city_id) {
                throw new \Exception('Host business has no city configured');
            }

            $data = [
                'user_email'     => $request->user_email,
                'starting_at'    => $request->starting_at,
                'alfa_module_id' => $hostPerson->business->alfa_module_id,
                'city_id'        => $hostPerson->business->city_id,
                'neighborhood_id' => $hostPerson->business->neighborhood_id,
            ];

            $result = $this->planService->createHostPlanPreference($data, $hostPerson->id);

            return response()->json([
                'message'        => 'Preferencia de pago creada correctamente.',
                'payment_url'    => $result['payment_url'],
                'preference_id'  => $result['preference_id'],
            ], 201);

        } catch (\Exception $e) {
            return response()->json([
                'message' => 'Failed to create host plan preference.',
                'error'   => $e->getMessage(),
            ], 500);
        }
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

    public function checkInvitation(Request $request)
    {
        $request->validate([
            'token' => 'required|string',
            'email' => 'required|email',
        ]);

        $plan = Plan::where('token', $request->token)
            ->where('user_email', $request->email)
            ->where('active', false)
            ->first();

        if (!$plan) {
            return response()->json(['valid' => false, 'user_exists' => false]);
        }

        $userExists = User::where('email', $request->email)
            ->whereNotNull('email_verified_at')
            ->exists();

        return response()->json(['valid' => true, 'user_exists' => $userExists]);
    }

    public function acceptInvitationExistingUser(Request $request)
    {
        $request->validate([
            'token' => 'required|string',
            'email' => 'required|email',
        ]);

        try {
            $result = $this->planService->activatePlanForExistingUser($request->only('token', 'email'));
            return response()->json(['message' => $result['message']]);
        } catch (\Exception $e) {
            if (str_contains($e->getMessage(), 'expired')) {
                return response()->json(['message' => 'Invitation expired', 'error' => $e->getMessage()], 422);
            }
            return response()->json(['message' => 'Failed to accept invitation', 'error' => $e->getMessage()], 500);
        }
    }

    public function acceptInvitation(Request $request)
    {
        $data = $request->validate([
            'token' => 'required|string',
            'email' => 'required|email',
            'first_name' => 'required|string',
            'last_name' => 'required|string',
            'password' => ['required', 'confirmed', PasswordRule::min(8)->mixedCase()->numbers()->symbols()],
            'state_id' => 'nullable|exists:states,id',
            'city_id' => 'nullable|exists:cities,id',
            'neighborhood_id' => 'nullable|exists:neighborhoods,id',
        ]);

        try {
            $result = $this->planService->acceptPlanInvitation($data);
            return response()->json(['message' => $result['message']]);
        } catch (\Exception $e) {
            if (str_contains($e->getMessage(), 'expired')) {
                return response()->json([
                    'message' => 'Invitation expired',
                    'error' => $e->getMessage(),
                ], 422);
            }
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
            'alfa_module_id' => 'nullable|integer|exists:alfa_modules,id',
            'destination' => 'required|array',
            'destination.id' => 'required|integer|exists:cities,id',
            'destination.name' => 'required|string',
            'destination.neighborhood_id' => 'nullable|integer|exists:neighborhoods,id',
            'starting_at' => 'nullable|date|after_or_equal:today',
        ]);

        try {
            $preferenceData = $this->planService->createClientPlanPreference($data);
            return response()->json($preferenceData);
        } catch (\Exception $e) {
            return response()->json([
                'error' => $e->getMessage()
            ], 500);
        }
    }

    public function mercadoPagoPlanCallback(Request $request)
    {
        Log::info('MercadoPago plan callback received', [
            'query' => $request->query(),
            'full_url' => $request->fullUrl(),
            'expects_json' => $request->expectsJson(),
        ]);

        $paymentId = $request->query('payment_id');
        $status = $request->query('status');

        // MercadoPago sends the string "null" for pending/failure redirects where no payment was created
        $paymentIdMissing = !$paymentId || $paymentId === 'null';
        $paymentNotApproved = $status && $status !== 'approved' && $status !== 'null';

        if ($paymentIdMissing || $paymentNotApproved) {
            Log::warning('MercadoPago plan callback: no valid payment_id or payment not approved', [
                'payment_id' => $paymentId,
                'status' => $status,
                'query' => $request->query(),
            ]);
            if (!$request->expectsJson()) {
                return redirect('/plan-purchase-failure');
            }
            return response()->json(['message' => 'Payment not completed'], 422);
        }

        try {
            $plan = $this->planService->processPlanPayment($paymentId);

            if (!$request->expectsJson()) {
                return redirect('/plan-purchase-success');
            }

            return response()->json([
                'message' => 'Plan purchase successful and invitation sent',
                'plan' => new PlanResource($plan),
            ]);

        } catch (\Exception $e) {
            Log::error('MercadoPago plan callback: processPlanPayment failed', [
                'payment_id' => $paymentId,
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString(),
            ]);
            if (!$request->expectsJson()) {
                return redirect('/plan-purchase-failure');
            }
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

        $statusData = $this->planService->checkPlanStatus($data['email']);
        
        // If plan exists, wrap it in a resource
        if ($statusData['has_plan'] && isset($statusData['plan'])) {
            $statusData['plan'] = new PlanResource($statusData['plan']);
        }
        
        return response()->json($statusData);
    }
}
