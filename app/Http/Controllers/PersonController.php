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
        return PersonResource::collection(Person::all());
    }

    public function store(StorePersonRequest $request)
    {
        $person = Person::create($request->validated());
        return new PersonResource($person);
    }

    public function show($id)
    {
        return new PersonResource(Person::findOrFail($id));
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