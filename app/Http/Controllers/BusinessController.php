<?php

namespace App\Http\Controllers;

use App\Http\Requests\StoreBusinessRequest;
use App\Http\Requests\UpdateBusinessRequest;
use App\Http\Resources\BusinessResource;
use App\Repositories\BusinessRepository;
use Illuminate\Http\Request;

class BusinessController extends Controller
{
    protected $businessRepo;

    public function __construct(BusinessRepository $businessRepo)
    {
        $this->businessRepo = $businessRepo;
    }

    public function index()
    {
        return BusinessResource::collection($this->businessRepo->getAll());
    }

    public function store(StoreBusinessRequest $request)
    {
        $business = $this->businessRepo->create($request->validated());
        return new BusinessResource($business);
    }

    public function show($id)
    {
        return new BusinessResource($this->businessRepo->find($id));
    }

    public function update(UpdateBusinessRequest $request, $id)
    {
        $business = $this->businessRepo->update($id, $request->validated());
        return new BusinessResource($business);
    }

    public function destroy($id)
    {
        $this->businessRepo->delete($id);
        return response()->json(['message' => 'Business deleted successfully'], 200);
    }
}
