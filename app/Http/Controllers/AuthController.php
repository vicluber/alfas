<?php

namespace App\Http\Controllers;

use App\Http\Requests\StoreUserRequest;
use App\Models\Person;
use App\Models\Plan;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Hash;

class AuthController extends Controller
{
    public function register(StoreUserRequest $request)
    {
        \DB::beginTransaction();
        try {
            // Check if there's a plan with this email that has temporary address data
            $planWithAddress = Plan::where('user_email', strtolower($request->email))
                ->whereNotNull('temp_city_id')
                ->first();

            // Use address from plan if available, otherwise from request
            $cityId = $planWithAddress ? $planWithAddress->temp_city_id : $request->city_id;
            $stateId = $planWithAddress ? $planWithAddress->temp_state_id : $request->state_id;
            $neighborhoodId = $planWithAddress ? $planWithAddress->temp_neighborhood_id : $request->neighborhood_id;

            $person = Person::create([
                'first_name' => $request->first_name,
                'last_name' => $request->last_name,
                'city_id' => $cityId,
                'state_id' => $stateId,
                'neighborhood_id' => $neighborhoodId,
            ]);

            $user = User::create([
                'person_id' => $person->id,
                'username' => $request->email,
                'email' => $request->email,
                'password' => Hash::make($request->password),
                'role' => 'client',
            ]);

            $user->sendEmailVerificationNotification();

            // If we used address data from a plan, update related records
            if ($planWithAddress) {
                // Update invoice to link the buyer_person_id
                $invoice = $planWithAddress->invoice;
                if ($invoice && !$invoice->buyer_person_id) {
                    $invoice->update(['buyer_person_id' => $person->id]);
                }

                // Clear temporary address fields from plan as they're now in the person record
                $planWithAddress->update([
                    'temp_state_id' => null,
                    'temp_city_id' => null,
                    'temp_neighborhood_id' => null,
                ]);
            }

            $token = $user->createToken('auth_token')->plainTextToken;

            \DB::commit();

            return response()->json([
                'message' => 'Usuario registrado exitosamente!',
                'token' => $token,
                'user' => $user,
            ], 201);
        } catch (\Exception $e) {
            \DB::rollBack();

            return response()->json([
                'message' => 'Error en el registro. Por favor, intenta de nuevo.',
                'error' => $e->getMessage(),
            ], 500);
        }
    }

    public function login(Request $request)
    {
        $request->validate([
            'email' => 'required|string|email',
            'password' => 'required|string',
        ]);

        $user = User::where('email', $request->email)->first();

        if (! $user) {
            return response()->json(['message' => 'Credenciales inválidas'], 401);
        }

        if (! $user->hasVerifiedEmail()) {
            return response()->json(['message' => 'Por favor verifica tu email.'], 403);
        }

        if (! Auth::attempt($request->only('email', 'password'))) {
            return response()->json(['message' => 'Credenciales inválidas'], 401);
        }

        $user->update(['is_new' => false]);
        $token = $user->createToken('auth_token')->plainTextToken;
        $role = $user->role;

        return response()->json([
            'token' => $token,
            'user' => $user->load('person.city', 'person.state', 'person.business.logo', 'person.business.alfaModule', 'person.business.city', 'person.business.state', 'person.business.neighborhood', 'person.agency.city', 'person.agency.state', 'person.agency.neighborhood'),
            'role' => $role,
        ]);
    }

    public function logout(Request $request)
    {
        $request->user()->tokens()->delete();
        Auth::guard('web')->logout();
        $request->session()->invalidate();
        $request->session()->regenerateToken();

        return response()->json(['message' => 'Sesión cerrada exitosamente']);
    }

    // ESTE LOGIN EXISTE SOLO PARA RECORDAR QUE ASI SE HACE EL LOGIN EN SAFE/CLOSED ENVIROMENTS (LIKE SMARTPHONES)
    // login() es para browsers porque usa Auth::attempt que envia XCSRF y cookie session pero no funciona en smartphones/API.
    // tokenLogin usa createToken() y envía el token para ser guardado de forma segura.
    public function tokenLogin(Request $request)
    {
        $request->validate([
            'email' => 'required|string|email',
            'password' => 'required|string',
        ]);

        $user = User::where('email', $request->email)->first();

        if (! $user) {
            return response()->json(['message' => 'Credenciales inválidas'], 401);
        }

        if (! $user->hasVerifiedEmail()) {
            return response()->json(['message' => 'Por favor verifica tu email.'], 403);
        }

        if (! Auth::attempt($request->only('email', 'password'))) {
            return response()->json(['message' => 'Credenciales inválidas'], 401);
        }

        $user->update(['is_new' => false]);
        $token = $user->createToken('auth_token')->plainTextToken;
        $role = $user->role;

        return response()->json([
            'token' => $token,
            'user' => $user->load('person.city', 'person.state', 'person.business.logo', 'person.business.alfaModule', 'person.business.city', 'person.business.state', 'person.business.neighborhood', 'person.agency.city', 'person.agency.state', 'person.agency.neighborhood'),
            'role' => $role,
        ]);
    }

    public function tokenLogout(Request $request)
    {
        $request->user()->currentAccessToken()->delete();

        return response()->json(['message' => 'Token revocado']);
    }

    public function checkSession()
    {
        if (Auth::check()) {
            return response()->json([
                'authenticated' => true,
                'data' => Auth::user()->load('person.city', 'person.state', 'person.business.logo', 'person.business.alfaModule', 'person.business.city', 'person.business.state', 'person.business.neighborhood', 'person.agency.city', 'person.agency.state', 'person.agency.neighborhood'),
            ], 200);
        }

        return response()->json([
            'authenticated' => false,
        ], 200);
    }
}
