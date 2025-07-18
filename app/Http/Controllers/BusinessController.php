<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use App\Http\Requests\StoreBusinessRequest;
use App\Http\Requests\UpdateBusinessRequest;
use App\Http\Requests\SendBusinessInvitationRequest;
use App\Http\Resources\BusinessResource;
use App\Models\Business;
use App\Models\BusinessInvitation;
use App\Mail\BusinessInvitationMail;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Str;

class BusinessController extends Controller
{
    public function index()
    {
        return BusinessResource::collection(Business::with('logo')->get());
    }

    public function store(StoreBusinessRequest $request)
    {
        $business = Business::create($request->validated());
        return new BusinessResource($business->load('logo'));
    }

    public function show($id)
    {
        return new BusinessResource(Business::with('logo')->findOrFail($id));
    }

    public function update(UpdateBusinessRequest $request, $id)
    {
        $business = Business::findOrFail($id);
        $business->update($request->validated());
        return new BusinessResource($business->load('logo'));
    }

    public function destroy($id)
    {
        $business = Business::findOrFail($id);
        $business->delete();
        return response()->json(['message' => 'Business deleted successfully'], 200);
    }

    public function businessesForTourist()
    {
        $user = auth()->user();

        if (! $user->hasRole('tourist')) {
            return response()->json(['message' => 'Acceso no autorizado.'], 403);
        }

        $plan = \App\Models\Plan::where('user_email', $user->email)
            ->where('active', true)
            ->whereDate('starting_date', '<=', now())
            ->whereDate('ending_date', '>=', now())
            ->first();

        if (! $plan) {
            return response()->json(['message' => 'Plan activo no encontrado.'], 404);
        }

        $businesses = Business::where('city_id', $plan->city_id)->with('logo')->get();

        return BusinessResource::collection($businesses);
    }

    public function sendBusinessInvitation(SendBusinessInvitationRequest $request)
    {
        $invitation = BusinessInvitation::create([
            'email' => $request->validated()['email'],
            'token' => Str::random(64),
        ]);

        try {
            Mail::to($request->email)->send(new BusinessInvitationMail($invitation));
            return response()->json(['message' => 'Invitación enviada correctamente.']);
        } catch (\Exception $e) {
            // En caso de fallo, eliminamos la invitación para que se pueda reintentar
            $invitation->delete();
            \Log::error('Fallo al enviar mail de invitación de negocio: ' . $e->getMessage());
            return response()->json(['message' => 'No se pudo enviar la invitación.', 'error' => $e->getMessage()], 500);
        }
    }
}
