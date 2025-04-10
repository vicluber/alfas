<?php

namespace App\Http\Controllers;

use App\Http\Requests\StoreAgencyRequest;
use App\Http\Requests\UpdateAgencyRequest;
use App\Http\Resources\AgencyResource;
use App\Models\Agency;
use App\Repositories\AgencyRepository;

class AgencyController extends Controller
{
    protected $repository;

    public function __construct(AgencyRepository $repository)
    {
        $this->repository = $repository;
    }

    public function index()
    {
        return AgencyResource::collection($this->repository->all());
    }

    public function store(StoreAgencyRequest $request)
    {
        $agency = $this->repository->create($request->validated());
        return new AgencyResource($agency);
    }

    public function show($id)
    {
        $agency = $this->repository->find($id);
        return new AgencyResource($agency);
    }

    public function update(UpdateAgencyRequest $request, Agency $agency)
    {
        $agency = $this->repository->update($agency, $request->validated());
        return new AgencyResource($agency);
    }

    public function destroy(Agency $agency)
    {
        $this->repository->delete($agency);
        return response()->json(['message' => 'Agency deleted successfully']);
    }

    public function createPlanSale()
    {
        return response()->json(['message' => 'Alphas Plan sale created successfully']);
    }
}
