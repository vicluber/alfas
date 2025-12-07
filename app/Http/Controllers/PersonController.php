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
            'city',
            'state',
            'business.city',
            'business.state',
            'business.neighborhood',
            'agency.city',
            'agency.state',
            'agency.neighborhood',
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
            'city',
            'state',
            'business.city',
            'business.state',
            'business.neighborhood',
            'agency.city',
            'agency.state',
            'agency.neighborhood',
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
}
