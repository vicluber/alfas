<?php

namespace App\Http\Controllers;

use App\Http\Controllers\Controller;
use App\Http\Requests\StoreCityRequest;
use App\Http\Requests\UpdateCityRequest;
use App\Http\Resources\CityResource;
use App\Repositories\CityRepository;

class CityController extends Controller
{
    protected $cityRepository;

    public function __construct(CityRepository $cityRepository)
    {
        $this->cityRepository = $cityRepository;
    }

    public function index()
    {
        $cities = $this->cityRepository->all();
        return CityResource::collection($cities);
    }

    public function store(StoreCityRequest $request)
    {
        $city = $this->cityRepository->create($request->validated());
        return new CityResource($city);
    }

    public function show($id)
    {
        $city = $this->cityRepository->find($id);
        return new CityResource($city);
    }

    public function update(UpdateCityRequest $request, $id)
    {
        $city = $this->cityRepository->find($id);
        $this->cityRepository->update($city, $request->validated());
        return new CityResource($city);
    }

    public function destroy($id)
    {
        $city = $this->cityRepository->find($id);
        $this->cityRepository->delete($city);
        return response()->json(['message' => 'City deleted']);
    }

    public function getByState($stateId)
    {
        $cities = $this->cityRepository->getByState($stateId);
        return CityResource::collection($cities);
    }
}
