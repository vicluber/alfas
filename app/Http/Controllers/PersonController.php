<?php

namespace App\Http\Controllers;

use App\Http\Requests\StorePersonRequest;
use App\Http\Requests\UpdatePersonRequest;
use App\Http\Resources\PersonResource;
use App\Repositories\PersonRepository;
use Illuminate\Http\Request;

class PersonController extends Controller
{
    protected $personRepo;

    public function __construct(PersonRepository $personRepo)
    {
        $this->personRepo = $personRepo;
    }

    public function index()
    {
        return PersonResource::collection($this->personRepo->getAll());
    }

    public function store(StorePersonRequest $request)
    {
        $person = $this->personRepo->create($request->validated());
        return new PersonResource($person);
    }

    public function show($id)
    {
        return new PersonResource($this->personRepo->find($id));
    }

    public function update(UpdatePersonRequest $request, $id)
    {
        $person = $this->personRepo->update($id, $request->validated());
        return new PersonResource($person);
    }

    public function destroy($id)
    {
        $this->personRepo->delete($id);
        return response()->json(['message' => 'Person deleted successfully'], 200);
    }
}