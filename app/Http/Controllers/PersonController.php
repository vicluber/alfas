<?php

namespace App\Http\Controllers;

use App\Http\Requests\StorePersonRequest;
use App\Http\Requests\UpdatePersonRequest;
use App\Http\Resources\PersonResource;
use App\Models\Person;

class PersonController extends Controller
{
    public function index()
    {
        $people = Person::with([
            'user.plans.city',
            'user.plans.alfaModule',
            'city',
            'state',
            'business.city',
            'business.state',
            'business.neighborhood',
            'business.alfaModule',
            'agency.city',
            'agency.state',
            'agency.neighborhood',
            'agency.alfaModule',
        ])->get();
        return PersonResource::collection($people);
    }

    public function store(StorePersonRequest $request)
    {
        $person = Person::create($request->validated());
        return new PersonResource($person);
    }

    public function show($id)
    {
        $person = Person::with([
            'user.plans.city',
            'user.plans.alfaModule',
            'city',
            'state',
            'business.city',
            'business.state',
            'business.neighborhood',
            'business.alfaModule',
            'agency.city',
            'agency.state',
            'agency.neighborhood',
            'agency.alfaModule',
        ])->findOrFail($id);
        return new PersonResource($person);
    }

    public function update(UpdatePersonRequest $request, $id)
    {
        $person = Person::findOrFail($id);
        $person->update($request->validated());
        return new PersonResource($person);
    }

    public function destroy($id)
    {
        $person = Person::findOrFail($id);
        $person->delete();
        return response()->json(['message' => 'Person deleted successfully'], 200);
    }

    public function updateMpAlias(\Illuminate\Http\Request $request)
    {
        $user = $request->user();

        // Check if user role is allowed to have mp_alias
        if (in_array($user->role, ['client', 'external_user'])) {
            return response()->json([
                'message' => 'MercadoPago alias is not available for this user role.'
            ], 403);
        }

        $validated = $request->validate([
            'mp_alias' => 'nullable|string|max:255',
        ]);

        $person = Person::findOrFail($user->person_id);
        $person->update(['mp_alias' => $validated['mp_alias']]);

        return new PersonResource($person);
    }
}
