<?php

namespace App\Http\Controllers;

use App\Http\Controllers\Controller;
use App\Http\Requests\StoreCityRequest;
use App\Http\Requests\UpdateCityRequest;
use App\Http\Resources\CityResource;
use App\Models\City;

class CityController extends Controller
{
    public function index()
    {
        $cities = City::all();
        return CityResource::collection($cities);
    }

    public function store(StoreCityRequest $request)
    {
        $city = City::create($request->validated());
        return new CityResource($city);
    }

    public function show($id)
    {
        $city = City::findOrFail($id);
        return new CityResource($city);
    }

    public function update(UpdateCityRequest $request, $id)
    {
        $city = City::findOrFail($id);
        $city->update($request->validated());
        return new CityResource($city);
    }

    public function destroy($id)
    {
        $city = City::findOrFail($id);
        $city->delete();
        return response()->json(['message' => 'City deleted']);
    }

    public function getByState($stateId)
    {
        $cities = City::where('state_id', $stateId)->get();
        return CityResource::collection($cities);
    }
}
