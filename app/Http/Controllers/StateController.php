<?php

namespace App\Http\Controllers;

use App\Http\Requests\StoreStateRequest;
use App\Http\Requests\UpdateStateRequest;
use App\Http\Resources\StateResource;
use App\Models\State;

class StateController extends Controller
{
    public function index()
    {
        return StateResource::collection(State::all());
    }

    public function store(StoreStateRequest $request)
    {
        $state = State::create($request->validated());
        return new StateResource($state);
    }

    public function show($id)
    {
        $state = State::findOrFail($id);
        return new StateResource($state);
    }

    public function update(UpdateStateRequest $request, $id)
    {
        $state = State::findOrFail($id);
        $state->update($request->validated());
        return new StateResource($state);
    }

    public function destroy($id)
    {
        $state = State::findOrFail($id);
        $state->delete();
        return response()->json(['message' => 'State deleted']);
    }
}
