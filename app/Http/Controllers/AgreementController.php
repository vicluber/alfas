<?php

namespace App\Http\Controllers;

use App\Models\Agreement;
use App\Models\Business;
use App\Models\Person;
use App\Models\User;
use App\Http\Resources\AgreementResource;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\Rules\Password as PasswordRule;

class AgreementController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        //
    }

    /**
     * Store a newly created resource in storage.
     */
    public function store(Request $request)
    {
        //
    }

    /**
     * Display the specified resource.
     */
    public function show(string $id)
    {
        //
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, string $id)
    {
        //
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(string $id)
    {
        //
    }

    public function getByAgency($agencyId)
    {
        $agreements = Agreement::where('agency_id', $agencyId)
            ->with(['business.people.user', 'agency'])
            ->get();

        Log::info('[Agreement::getByAgency]', [
            'agency_id' => $agencyId,
            'count'     => $agreements->count(),
            'ids'       => $agreements->pluck('id'),
        ]);

        return AgreementResource::collection($agreements);
    }

    public function getByBusiness($businessId)
    {
        $agreements = Agreement::where('business_id', $businessId)
            ->with(['business', 'agency'])
            ->get();

        return AgreementResource::collection($agreements);
    }

    public function checkInvitation(Request $request)
    {
        $request->validate([
            'token' => 'required|string',
            'email' => 'required|email',
        ]);

        $agreement = Agreement::where('token', $request->token)
            ->where('host_email', $request->email)
            ->where('accepted', false)
            ->first();

        if (!$agreement) {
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

        DB::beginTransaction();
        try {
            $agreement = Agreement::where('token', $request->token)
                ->where('host_email', $request->email)
                ->where('accepted', false)
                ->first();

            if (!$agreement) {
                return response()->json(['error' => 'Invalid token or agreement already accepted.', 'error_type' => 'invalid_token'], 422);
            }

            $expiresAt = $agreement->created_at->addDays(config('auth.agreement_token_ttl_days', 7));
            if (now()->greaterThan($expiresAt)) {
                return response()->json(['error' => 'Agreement invitation expired.', 'error_type' => 'agreement_expired'], 422);
            }

            $user = User::where('email', $request->email)
                ->whereNotNull('email_verified_at')
                ->first();

            if (!$user) {
                throw new \Exception('No verified user found for this email');
            }

            $businessId = $user->person->business_id;
            if (!$businessId) {
                throw new \Exception("User {$user->id} has no business linked");
            }

            $agreement->update([
                'business_id' => $businessId,
                'accepted' => true,
            ]);

            DB::commit();

            return response()->json(['message' => 'Agreement accepted successfully']);

        } catch (\Exception $e) {
            DB::rollBack();
            return response()->json(['error' => 'Failed to accept agreement: ' . $e->getMessage(), 'error_type' => 'server_error'], 500);
        }
    }

    public function acceptInvitation(Request $request)
    {
        $request->validate([
            'token' => 'required|string',
            'email' => 'required|email',
            'password' => ['required', 'confirmed', PasswordRule::min(8)->mixedCase()->numbers()->symbols()],
            'first_name' => 'required|string|max:255',
            'last_name' => 'required|string|max:255',
            'city_id' => 'required|integer|exists:cities,id',
            'state_id' => 'required|integer|exists:states,id',
            'business_name' => 'required|string|max:255',
            'tax_number' => 'required|string|max:255',
            'mp_alias' => 'nullable|string|max:255',
            'terms' => 'accepted',
        ]);

        DB::beginTransaction();
        try {
            // Find agreement by token
            $agreement = Agreement::where('token', $request->token)
                ->where('host_email', $request->email)
                ->where('accepted', false)
                ->first();

            if (!$agreement) {
                return response()->json([
                    'error' => 'Invalid token or agreement already accepted.',
                    'error_type' => 'invalid_token'
                ], 422);
            }

            $expiresAt = $agreement->created_at->addDays(config('auth.agreement_token_ttl_days', 7));
            if (now()->greaterThan($expiresAt)) {
                return response()->json([
                    'error' => 'Agreement invitation expired.',
                    'error_type' => 'agreement_expired'
                ], 422);
            }

            // Check if email already exists
            if (User::where('email', $request->email)->exists()) {
                return response()->json([
                    'error' => 'Email already registered in the system.',
                    'error_type' => 'duplicate_email'
                ], 422);
            }

            // Inherit alfa_module from the agency that sent the invitation
            $agency = $agreement->agency;
            if (!$agency->alfa_module_id) {
                throw new \Exception("Agency {$agency->id} has no alfa_module_id configured");
            }

            // Create business
            $business = Business::create([
                'name' => $request->business_name,
                'address' => $request->business_address ?? null,
                'company_email' => $request->company_email ?? null,
                'city_id' => $request->city_id,
                'state_id' => $request->state_id,
                'neighborhood_id' => $request->neighborhood_id,
                'tax_number' => $request->tax_number,
                'alfa_module_id' => $agency->alfa_module_id,
            ]);

            // Create person
            $person = Person::create([
                'first_name' => $request->first_name,
                'last_name' => $request->last_name,
                'city_id' => $request->city_id,
                'state_id' => $request->state_id,
                'neighborhood_id' => $request->neighborhood_id,
                'business_id' => $business->id,
                'mp_alias' => $request->mp_alias,
            ]);

            // Create user
            $user = User::create([
                'person_id' => $person->id,
                'username' => $request->email,
                'email' => $request->email,
                'password' => Hash::make($request->password),
                'role' => 'host_user',
                'is_new' => 0,
            ]);

            // Send email verification
            $user->sendEmailVerificationNotification();

            // Update agreement
            $agreement->update([
                'business_id' => $business->id,
                'accepted' => true,
            ]);

            DB::commit();

            return response()->json([
                'message' => 'Agreement accepted successfully',
                'agreement' => new AgreementResource($agreement->load(['business', 'agency'])),
                'business' => $business,
                'user' => $user,
            ], 201);

        } catch (\Exception $e) {
            DB::rollBack();
            return response()->json([
                'error' => 'Failed to accept agreement: ' . $e->getMessage(),
                'error_type' => 'server_error'
            ], 500);
        }
    }
}
