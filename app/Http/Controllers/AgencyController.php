<?php

namespace App\Http\Controllers;

use App\Http\Requests\StoreAgencyRequest;
use App\Http\Requests\UpdateAgencyRequest;
use App\Http\Resources\AgencyResource;
use App\Models\Agency;
use App\Repositories\AgencyRepository;
use Illuminate\Http\Request;
use App\Mail\AlfasPlanNotification;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Str;

class AgencyController extends Controller
{
    protected $repository;
    protected $personRepository;
    protected $userRepository;
    protected $invoicesRepository;
    protected $planRepository;
    protected $agreementRepository;

    public function __construct(
        AgencyRepository $repository,
        \App\Repositories\PersonRepository $personRepository,
        \App\Repositories\UserRepository $userRepository,
        \App\Repositories\InvoicesRepository $invoicesRepository,
        \App\Repositories\PlanRepository $planRepository,
        \App\Repositories\AgreementRepository $agreementRepository
    ) {
        $this->repository = $repository;
        $this->personRepository = $personRepository;
        $this->userRepository = $userRepository;
        $this->invoicesRepository = $invoicesRepository;
        $this->planRepository = $planRepository;
        $this->agreementRepository = $agreementRepository;
    }

    public function index()
    {
        return AgencyResource::collection($this->repository->all());
    }

    public function store(StoreAgencyRequest $request)
    {
        $agency = $this->repository->create($request->validated());
        return new AgencyResource($agency);
    }

    public function show($id)
    {
        $agency = $this->repository->find($id);
        return new AgencyResource($agency);
    }

    public function update(UpdateAgencyRequest $request, Agency $agency)
    {
        $agency = $this->repository->update($agency, $request->validated());
        return new AgencyResource($agency);
    }

    public function destroy(Agency $agency)
    {
        $this->repository->delete($agency);
        return response()->json(['message' => 'Agency deleted successfully']);
    }

    public function createSale(Request $request)
    {
        \DB::beginTransaction();

        try {
            // Create the person
            $person = $this->personRepository->create([
                'first_name' => $request->input('firstName'),
                'last_name' => $request->input('lastName'),
                'address' => $request->input('address'),
                'postal_code' => $request->input('postalCode'),
                'tax_number' => $request->input('taxNumber'),
            ]);

            // Create the user
            $user = $this->userRepository->create([
                'email' => $request->input('email'),
                'username' => $request->input('firstName') . $request->input('lastName'),
                'role' => 'external_user',
                'password' => bcrypt('default_password'),
                'person_id' => $person->id,
                'is_new' => 1,
            ]);

            // Create the invoice
            $invoice = $this->invoicesRepository->create([
                'total_price' => $request->input('price'),
                'invoice_id' => $request->input('invoiceNumber'),
                'person_id' => $person->id,
                'agency_id' => auth()->user()->person->agency_id,
            ]);

            // Handle the file data
            if ($request->has('file')) {
                $fileData = $request->input('file');
                $file = new \App\Models\File([
                    'file_name' => $fileData['original_file_name'], // Save the original file name
                    'mime_type' => $fileData['mime_type'], // Save the MIME type
                    'file_path' => $fileData['stored_file_name'], // Save the stored file path
                ]);
                $invoice->file()->save($file); // Associate the file with the invoice
            }

            // Create the plan
            $startDate = \Carbon\Carbon::parse($request->input('startDate'))->format('Y-m-d');
            $endDate = \Carbon\Carbon::parse($request->input('finishDate'))->format('Y-m-d');

            $plan = $this->planRepository->create([
                'user_id' => $user->id,
                'email' => $request->input('email'),
                'token' => Str::random(64),
                'starting_date' => $startDate,
                'ending_date' => $endDate,
                'invoice_id' => $invoice->id,
                'city_id' => $request->input('destiny.id'),
            ]);

            \DB::commit();

            return response()->json([
                'sale_id' => $invoice->id,
                'message' => 'Sale created successfully.',
                'person' => $person,
                'user' => $user,
                'invoice' => $invoice,
                'plan' => $plan,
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
                'message' => 'Failed to create sale.',
                'error' => $e->getMessage(),
            ], 500);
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
                'location' => $request->input('location'),
                'city_id' => $request->input('city_id'),
                'role' => 'host', // Fixed role for accommodation agreements
            ]);

            // Create the person responsible for the business
            $person = $this->personRepository->create([
                'first_name' => $request->input('firstName'),
                'last_name' => $request->input('lastName'),
                'address' => $request->input('address'),
                'postal_code' => $request->input('postalCode'),
                'tax_number' => $request->input('taxNumber'),
                'business_id' => $business->id, // Associate with the business
            ]);

            // Create user account for the person
            $user = $this->userRepository->create([
                'email' => $request->input('email'),
                'username' => $request->input('firstName') . $request->input('lastName'),
                'role' => 'host_user',
                'password' => bcrypt('default_password'),
                'person_id' => $person->id,
                'is_new' => 1,
            ]);
            
            // Create the agreement between agency and business
            $agreement = $this->agreementRepository->create([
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
