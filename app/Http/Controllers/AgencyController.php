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
use Illuminate\Http\Request;
use App\Mail\PlanInvitationMail;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Str;
use App\Http\Resources\InvoiceResource;
use App\Http\Resources\PlanResource;

class AgencyController extends Controller
{

    public function index()
    {
        return AgencyResource::collection(Agency::all());
    }

    public function store(StoreAgencyRequest $request)
    {
        $agency = Agency::create($request->validated());
        return new AgencyResource($agency);
    }

    public function show($id)
    {
        $agency = Agency::findOrFail($id);
        return new AgencyResource($agency);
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

            $invoice = Invoice::create([
                'total_price' => $request->input('price'),
                'invoice_id' => $request->input('invoiceNumber'),
            ]);

            // Create the plan invitation
            $startDate = \Carbon\Carbon::parse($request->input('startDate'))->format('Y-m-d');
            $endDate = \Carbon\Carbon::parse($request->input('finishDate'))->format('Y-m-d');

            $plan = Plan::create([
                'user_email' => $request->input('email'),
                'token' => Str::random(64),
                'active' => false,
                'starting_date' => $startDate,
                'ending_date' => $endDate,
                'invoice_id' => $invoice->id,
                'file_id' => $fileId,
                'city_id' => $request->input('destination.id'),
            ]);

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
            
            // First create the business with role 'host'
            $business = \App\Models\Business::create([
                'name' => $request->input('name'),
                'address' => $request->input('address'),
                'postal_code' => $request->input('business_postal_code'),
                'city_id' => $request->input('city_id'),
                'state_id' => $request->input('state_id'),
                'role' => 'host', // Fixed role for accommodation agreements
                'tax_number' => $request->input('taxNumber'),
            ]);

            // Create the person responsible for the business
            $person = Person::create([
                'first_name' => $request->input('firstName'),
                'last_name' => $request->input('lastName'),
                'address' => $request->input('address'),
                'postal_code' => $request->input('postalCode'),
                'business_id' => $business->id, // Associate with the business
            ]);

            // Create user account for the person
            $user = User::create([
                'email' => $request->input('email'),
                'username' => $request->input('email'),
                'role' => 'host_user',
                'password' => bcrypt('default_password'),
                'person_id' => $person->id,
                'is_new' => 1,
            ]);
            
            // Create the agreement between agency and business
            $agreement = Agreement::create([
                'agency_id' => $agencyId,
                'business_id' => $business->id,
                'start_date' => \Carbon\Carbon::parse($request->input('startDate'))->format('Y-m-d'),
                'end_date' => \Carbon\Carbon::parse($request->input('finishDate'))->format('Y-m-d'),
                'profit' => $request->input('profitable'),
            ]);

            \DB::commit();

            return response()->json([
                'message' => 'Agreement created successfully.',
                'business' => $business,
                'person' => $person,
                'user' => $user,
                'agreement' => $agreement,
            ], 201);
        } catch (\Illuminate\Database\QueryException $e) {
            \DB::rollBack();

            // Check if the error is a duplicate entry for the email
            if ($e->getCode() === '23000' && str_contains($e->getMessage(), 'users_email_unique')) {
                return response()->json([
                    'message' => 'The email already exists in the database.',
                ], 422);
            }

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
