<?php

namespace App\Http\Controllers;

use App\Http\Requests\StoreAgencyRequest;
use App\Http\Requests\UpdateAgencyRequest;
use App\Http\Resources\AgencyResource;
use App\Models\Agency;
use App\Models\Invoice;
use App\Models\Person;
use App\Services\PlanService;
use App\Services\AgreementService;
use Illuminate\Http\Request;
use Illuminate\Support\Str;

class AgencyController extends Controller
{
    protected PlanService $planService;
    protected AgreementService $agreementService;

    public function __construct(PlanService $planService, AgreementService $agreementService)
    {
        $this->planService = $planService;
        $this->agreementService = $agreementService;
    }

    public function index()
    {
        return AgencyResource::collection(Agency::with(['city', 'state', 'owner'])->get());
    }

    public function store(StoreAgencyRequest $request)
    {
        $agency = Agency::create($request->validated());
        return new AgencyResource($agency);
    }

    public function show($id)
    {
        return new AgencyResource(Agency::with(['city', 'state', 'owner'])->findOrFail($id));
    }

    public function update(UpdateAgencyRequest $request, Agency $agency)
    {
        $agency->update($request->validated());
        return new AgencyResource($agency);
    }

    public function destroy(Agency $agency)
    {
        $agency->delete();
        return response()->json(['message' => 'Agency deleted successfully']);
    }

    public function createSale(Request $request)
    {
        try {
            $request->validate([
                'email' => 'required|email',
                'starting_at' => 'nullable|date|after_or_equal:today',
            ]);

            $email = $request->input('email');
            $startingAt = $request->input('starting_at');

            $agentPerson = Person::with('agency')->find(auth()->user()->person_id);
            $alfaModuleId = $agentPerson?->agency?->alfa_module_id;
            $agencyPersonId = $agentPerson?->id;

            if (!$alfaModuleId) {
                throw new \Exception('Agent agency has no alfa_module_id configured');
            }

            if (!$agencyPersonId) {
                throw new \Exception('Could not resolve agent person_id');
            }

            $destination = $request->input('destination', []);

            // If the agent has free plan privileges, skip MercadoPago and create the plan directly
            if (auth()->user()->pays_plan === false) {
                $planData = [
                    'user_email'      => $email,
                    'alfa_module_id'  => $alfaModuleId,
                    'city_id'         => $destination['id'] ?? null,
                    'neighborhood_id' => $destination['neighborhood_id'] ?? null,
                    'starting_at'     => $startingAt,
                ];

                $plan = $this->planService->createPlanFromStore($planData);

                // Create a $0 invoice so the plan appears in the agent's "Planes invitados" list
                $invoice = Invoice::create([
                    'total_price'      => 0,
                    'invoice_id'       => 'AGT-FREE-' . Str::upper(Str::random(8)),
                    'buyer_person_id'  => $agencyPersonId,
                    'seller_person_id' => (int) config('app.platform_person_id', 1),
                    'agency_id'        => $agentPerson->agency_id,
                    'invoice_type'     => 'agency_plan_sale',
                    'plan_id'          => $plan->id,
                    'payment_status'   => 'completed',
                    'status'           => 'paid',
                ]);

                $plan->update(['invoice_id' => $invoice->id]);

                return response()->json([
                    'success' => true,
                    'message' => 'Plan enviado exitosamente.',
                ], 201);
            }

            $data = [
                'user_email'     => $email,
                'destination'    => $destination,
                'alfa_module_id' => $alfaModuleId,
                'starting_at'    => $startingAt,
            ];

            $result = $this->planService->createAgentPlanPreference($data, $agencyPersonId);

            return response()->json([
                'message' => 'Preferencia de pago creada correctamente.',
                'payment_url' => $result['payment_url'],
                'preference_id' => $result['preference_id'],
            ], 201);

        } catch (\Exception $e) {
            return response()->json([
                'message' => 'Failed to create sale.',
                'error' => $e->getMessage(),
            ], 500);
        }
    }

    /**
     * Create a new agency agreement
     * 
     * REFACTORED: Moved business logic to AgreementService
     * Previous implementation was 40+ lines of mixed HTTP/business logic
     * Now controller focuses on HTTP concerns only
     */
    public function createAgreement(Request $request)
    {
        try {
            // Extract agreement data from request
            $agreementData = [
                'email' => $request->input('email'),
                'startDate' => $request->input('startDate'),
                'finishDate' => $request->input('finishDate'),
                'profitable' => $request->input('profitable'),
            ];

            // Validate agreement data
            $this->agreementService->validateAgreementData($agreementData);

            // Get agency ID from authenticated user
            $agencyId = auth()->user()->person->agency_id;
            if (!$agencyId) {
                return response()->json([
                    'message' => 'User is not associated with an agency.',
                ], 403);
            }

            // Only tourism agencies can create accommodation agreements
            $agency = auth()->user()->person->agency;
            $tourismModuleId = (int) env('TOURISM_ALFA_MODULE_ID');
            if (!$tourismModuleId) {
                throw new \Exception('TOURISM_ALFA_MODULE_ID is not configured');
            }
            if ($agency->alfa_module_id !== $tourismModuleId) {
                return response()->json([
                    'message' => 'Only tourism agencies can create accommodation agreements.',
                ], 403);
            }

            // Delegate business logic to service
            $agreement = $this->agreementService->createAgreement($agreementData, $agencyId);

            // Format HTTP response
            return response()->json([
                'message' => 'Agreement created successfully and invitation sent.',
                'agreement' => $agreement,
            ], 201);

        } catch (\Exception $e) {
            return response()->json([
                'message' => 'Failed to create agreement.',
                'error' => $e->getMessage(),
            ], 500);
        }
    }
}
