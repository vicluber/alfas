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
use Illuminate\Http\Request;
use App\Mail\PlanInvitationMail;
use App\Mail\AgreementInvitationMail;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Str;
use App\Http\Resources\InvoiceResource;
use App\Http\Resources\PlanResource;

class AgencyController extends Controller
{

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
        \DB::beginTransaction();

        try {
            $fileId = null;
            if ($request->has('file')) {
                $fileData = $request->input('file');
                $file = \App\Models\File::create([
                    'file_name' => $fileData['original_file_name'],
                    'mime_type' => $fileData['mime_type'],
                    'file_path' => $fileData['stored_file_name'],
                ]);
                $fileId = $file->id;
            }

            // Get agency person as seller and client person as buyer for agency sale
            $agencyPersonId = auth()->user()->person_id;
            $clientUser = User::where('email', $request->input('email'))->first();
            $clientPersonId = $clientUser ? $clientUser->person_id : null;

            $invoice = Invoice::create([
                'total_price' => $request->input('price'),
                'invoice_id' => $request->input('invoiceNumber'),
                'buyer_person_id' => $clientPersonId,
                'seller_person_id' => $agencyPersonId,
                'invoice_type' => 'agency_plan_sale',
            ]);

            // Create the plan invitation
            $startDate = \Carbon\Carbon::parse($request->input('startDate'))->format('Y-m-d');
            $endDate = \Carbon\Carbon::parse($request->input('finishDate'))->format('Y-m-d');
            
            // Get client address data for revenue distribution
            $clientAddress = $request->input('clientAddress', []);
            
            // Get the agent's user module to assign to the plan
            $userModuleId = auth()->user()->alfa_module_id;

            $plan = Plan::create([
                'user_email' => $request->input('email'),
                'token' => Str::random(64),
                'active' => false,
                'starting_date' => $startDate,
                'ending_date' => $endDate,
                'invoice_id' => $invoice->id,
                'file_id' => $fileId,
                'city_id' => $request->input('destination.id'),
                'alfa_module_id' => $userModuleId, // Assign agent's user module
                // Store temporary client address for revenue distribution
                'temp_state_id' => $clientAddress['state_id'] ?? null,
                'temp_city_id' => $clientAddress['city_id'] ?? null,
                'temp_neighborhood_id' => $clientAddress['neighborhood_id'] ?? null,
            ]);

            // Trigger revenue distribution immediately after plan creation
            // This works because we now have the client address stored in the plan
            $revenueService = app(RevenueDistributionService::class);
            $revenueService->distributeRevenue($invoice);

            Mail::to($plan->user_email)->send(new PlanInvitationMail($plan));

            \DB::commit();

            $invoice->load(['plan.city']);
            $plan->load(['city', 'file']);

            return response()->json([
                'sale_id' => $invoice->id,
                'message' => 'Sale created successfully.',
                'invoice' => new InvoiceResource($invoice),
                'plan' => new PlanResource($plan),
            ], 201);
        } catch (\Exception $e) {
            \DB::rollBack();

            return response()->json([
                'message' => 'Failed to create sale.',
                'error' => $e->getMessage(),
            ], 500);
        }
    }

    public function createAgreement(Request $request)
    {
        \DB::beginTransaction();

        try {
            // Get agency_id from the logged-in user
            $agencyId = auth()->user()->person->agency_id;
            
            // Create the agreement with token (no business yet - will be created by host)
            $agreement = Agreement::create([
                'agency_id' => $agencyId,
                'business_id' => null, // Will be set when host accepts
                'start_date' => \Carbon\Carbon::parse($request->input('startDate'))->format('Y-m-d'),
                'end_date' => \Carbon\Carbon::parse($request->input('finishDate'))->format('Y-m-d'),
                'profit' => $request->input('profitable'),
                'token' => Str::random(64),
                'host_email' => $request->input('email'),
                'accepted' => false,
            ]);

            // Send agreement invitation email
            Mail::to($agreement->host_email)->send(new \App\Mail\AgreementInvitationMail($agreement));

            \DB::commit();

            return response()->json([
                'message' => 'Agreement created successfully and invitation sent.',
                'agreement' => $agreement,
            ], 201);
        } catch (\Illuminate\Database\QueryException $e) {
            \DB::rollBack();

            return response()->json([
                'message' => 'Failed to create agreement.',
                'error' => $e->getMessage(),
            ], 500);
        } catch (\Exception $e) {
            \DB::rollBack();

            return response()->json([
                'message' => 'Failed to create agreement.',
                'error' => $e->getMessage(),
            ], 500);
        }
    }
}
