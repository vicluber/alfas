<?php

namespace App\Http\Controllers;

use App\Http\Requests\StoreAgencyRequest;
use App\Http\Requests\UpdateAgencyRequest;
use App\Http\Resources\AgencyResource;
use App\Models\Agency;
use App\Models\Agreement;
use App\Models\Business;
use App\Models\File;
use App\Models\Invoice;
use App\Models\Person;
use App\Models\Plan;
use App\Models\User;
use App\Services\RevenueDistributionService;
use App\Services\PlanService;
use App\Services\AgreementService;
use Illuminate\Http\Request;
use App\Mail\PlanInvitationMail;
use App\Mail\AgreementInvitationMail;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Str;
use App\Http\Resources\InvoiceResource;
use App\Http\Resources\PlanResource;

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
            $saleData = [
                'email' => $request->input('email'),
                'startDate' => $request->input('startDate'),
                'destination' => $request->input('destination', []),
                'clientAddress' => $request->input('clientAddress', []),
            ];

            if (empty($saleData['email'])) {
                return response()->json(['message' => 'El email del cliente es requerido.'], 422);
            }

            $agencyPersonId = auth()->user()->person_id;

            $result = $this->planService->createPlanPaymentPreference($saleData, $agencyPersonId);

            // Free plan: no payment_url, plan created directly
            if (isset($result['success']) && !isset($result['payment_url'])) {
                return response()->json([
                    'success' => true,
                    'message' => 'Invitación de plan enviada correctamente.',
                    'plan_id' => $result['plan_id'] ?? null,
                ], 201);
            }

            return response()->json([
                'message' => 'Preferencia de pago creada correctamente.',
                'payment_url' => $result['payment_url'] ?? null,
                'preference_id' => $result['preference_id'] ?? null,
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
