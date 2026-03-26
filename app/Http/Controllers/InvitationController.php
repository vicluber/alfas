<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Str;
use Illuminate\Support\Facades\DB;
use App\Models\Invitation;
use App\Models\Person;
use App\Models\User;
use App\Models\Agency;
use App\Models\Business;
use App\Mail\UserInvitationMail;
use App\Mail\ExternalUserInvitationMail;
use App\Http\Requests\StoreExternalUserInvitationRequest;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\Rules\Password as PasswordRule;

class InvitationController extends Controller
{
    public function send(Request $request)
    {
        $data = $request->validate([
            'email' => 'required|email',
            'role' => 'required|in:agency_user,business_user,external_user',
            'alfa_module_id' => 'required|exists:alfa_modules,id',
            'pays_plan' => 'nullable|boolean',
        ]);

        $invitation = Invitation::create([
            'email' => $data['email'],
            'role' => $data['role'],
            'token' => Str::random(64),
            'used' => false,
            'alfa_module_id' => $data['alfa_module_id'],
            'pays_plan' => $data['pays_plan'] ?? null,
        ]);

        Mail::to($invitation->email)->send(new UserInvitationMail($invitation));

        return response()->json(['message' => 'Invitation sent']);
    }

    public function sendExternalUser(StoreExternalUserInvitationRequest $request)
    {
        $data = $request->validated();

        $invitation = Invitation::create([
            'email' => $data['email'],
            'role' => 'external_user',
            'token' => Str::random(64),
            'used' => false,
            'alfa_module_id' => $data['alfa_module_id'],
        ]);

        Mail::to($invitation->email)->send(new ExternalUserInvitationMail($invitation));

        return response()->json([
            'message' => 'External user invitation sent successfully',
            'invitation_id' => $invitation->id
        ]);
    }

    public function accept(Request $request)
    {
        $data = $request->validate([
            'token' => 'required',
            'email' => 'required|email',
            'first_name' => 'required|string',
            'last_name' => 'required|string',
            'mp_alias' => 'nullable|string',
            'password' => ['required', 'confirmed', PasswordRule::min(8)->mixedCase()->numbers()->symbols()],
            'tax_number' => 'nullable|string',
            'city_id' => 'nullable|integer',
            'state_id' => 'nullable|integer',
            'neighborhood_id' => 'nullable|integer',
            'agency_name' => 'sometimes|string',
            'agency_email' => 'sometimes|email',
            'business_name' => 'sometimes|string',
            'alfa_module_id' => 'sometimes|integer',
            'terms' => 'accepted',
        ]);

        $invitation = Invitation::where('token', $data['token'])
            ->where('email', $data['email'])
            ->first();

        if (!$invitation) {
            return response()->json([
                'message' => 'Invalid invitation token or email',
                'error' => 'La invitación no es válida o el email no coincide.',
                'error_type' => 'invalid_invitation'
            ], 422);
        }

        if ($invitation->used) {
            return response()->json([
                'message' => 'Invitation already used',
                'error' => 'Esta invitación ya ha sido utilizada. Si necesitas ayuda, contacta al administrador.',
                'error_type' => 'invitation_used'
            ], 422);
        }

        // Token expiry: default 7 days since issuance
        $expiresAt = $invitation->created_at->addDays(config('auth.invitation_token_ttl_days', 7));
        if (now()->greaterThan($expiresAt)) {
            return response()->json([
                'message' => 'Invitation expired',
                'error' => 'La invitación ha expirado. Solicita una nueva invitación.',
                'error_type' => 'invitation_expired'
            ], 422);
        }

        if ($invitation->role === 'agency_user') {
            $request->validate([
                'agency_name' => 'required|string',
                'agency_email' => 'required|email',
            ]);
        }

        if ($invitation->role === 'business_user') {
            $request->validate([
                'business_name' => 'required|string',
            ]);
        }

        if ($invitation->role === 'external_user') {
            // External users don't need additional validation
            // They will use the first_name and last_name from invitation
        }

        \DB::beginTransaction();
        try {
            $person = Person::create([
                'first_name' => $data['first_name'],
                'last_name' => $data['last_name'],
                'mp_alias' => $data['mp_alias'] ?? null,
                'city_id' => $data['city_id'] ?? null,
                'state_id' => $data['state_id'] ?? null,
                'neighborhood_id' => $data['neighborhood_id'] ?? null,
            ]);

            if ($invitation->role === 'agency_user') {
                $agency = Agency::create([
                    'name' => $data['agency_name'],
                    'city_id' => $data['city_id'] ?? null,
                    'state_id' => $data['state_id'] ?? null,
                    'neighborhood_id' => $data['neighborhood_id'] ?? null,
                    'company_email' => $data['agency_email'],
                    'tax_number' => $data['tax_number'] ?? null,
                    'owner_id' => $person->id,
                    'alfa_module_id' => $invitation->alfa_module_id,
                ]);
                $person->agency_id = $agency->id;
                $person->save();
            }

            if ($invitation->role === 'business_user') {
                $business = Business::create([
                    'name' => $data['business_name'],
                    'address' => $data['business_address'] ?? null,
                    'company_email' => $data['company_email'] ?? null,
                    'city_id' => $data['city_id'] ?? null,
                    'state_id' => $data['state_id'] ?? null,
                    'neighborhood_id' => $data['neighborhood_id'] ?? null,
                    'tax_number' => $data['tax_number'] ?? null,
                    'alfa_module_id' => $invitation->alfa_module_id,
                ]);
                $person->business_id = $business->id;
                $person->save();
            }

            if ($invitation->role === 'external_user') {
                // External users don't need agency or business entities
                // They just need person and user records
            }


            $user = User::create([
                'person_id' => $person->id,
                'username' => $data['email'],
                'email' => $data['email'],
                'password' => Hash::make($data['password']),
                'role' => $invitation->role,
                'alfa_module_id' => $invitation->alfa_module_id,
                'pays_plan' => $invitation->pays_plan,
            ]);

            $user->sendEmailVerificationNotification();

            $invitation->used = true;
            $invitation->save();

            \DB::commit();

            return response()->json(['message' => 'User registered']);
        } catch (\Illuminate\Database\QueryException $e) {
            \DB::rollBack();
            // Check if it's a duplicate email error
            if ($e->getCode() == 23000 && str_contains($e->getMessage(), 'users_email_unique')) {
                return response()->json([
                    'message' => 'Email already registered', 
                    'error' => 'The email address is already registered in the system. Please use a different email address or contact support if you believe this is an error.',
                    'error_type' => 'duplicate_email'
                ], 422);
            }
            return response()->json(['message' => 'Failed', 'error' => $e->getMessage()], 500);
        } catch (\Exception $e) {
            \DB::rollBack();
            return response()->json(['message' => 'Failed', 'error' => $e->getMessage()], 500);
        }
    }
}
