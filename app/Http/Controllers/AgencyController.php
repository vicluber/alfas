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

class AgencyController extends Controller
{
    protected $repository;
    protected $personRepository;
    protected $userRepository;
    protected $invoicesRepository;
    protected $planRepository;

    public function __construct(
        AgencyRepository $repository,
        \App\Repositories\PersonRepository $personRepository,
        \App\Repositories\UserRepository $userRepository,
        \App\Repositories\InvoicesRepository $invoicesRepository,
        \App\Repositories\PlanRepository $planRepository
    ) {
        $this->repository = $repository;
        $this->personRepository = $personRepository;
        $this->userRepository = $userRepository;
        $this->invoicesRepository = $invoicesRepository;
        $this->planRepository = $planRepository;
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
                'starting_date' => $startDate,
                'ending_date' => $endDate,
                'invoice_id' => $invoice->id,
            ]);

            \DB::commit();

            return response()->json([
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
}
