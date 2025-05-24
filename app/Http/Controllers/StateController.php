<?php

namespace App\Http\Controllers;

use App\Http\Requests\StoreStateRequest;
use App\Http\Requests\UpdateStateRequest;
use App\Http\Resources\StateResource;
use App\Repositories\StateRepository;

class StateController extends Controller
{
    protected $stateRepository;

    public function __construct(StateRepository $stateRepository)
    {
        $this->stateRepository = $stateRepository;
    }

    public function index()
    {
        return StateResource::collection($this->stateRepository->all());
    }

    public function store(StoreStateRequest $request)
    {
        $state = $this->stateRepository->create($request->validated());
        return new StateResource($state);
    }

    public function show($id)
    {
        $state = $this->stateRepository->find($id);
        return new StateResource($state);
    }

    public function update(UpdateStateRequest $request, $id)
    {
        $state = $this->stateRepository->find($id);
        $this->stateRepository->update($state, $request->validated());
        return new StateResource($state);
    }

    public function destroy($id)
    {
        $state = $this->stateRepository->find($id);
        $this->stateRepository->delete($state);
        return response()->json(['message' => 'State deleted']);
    }
}
