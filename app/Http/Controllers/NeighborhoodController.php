<?php

namespace App\Http\Controllers;

use App\Models\Neighborhood;
use App\Http\Resources\NeighborhoodResource;
use App\Http\Requests\StoreNeighborhoodRequest;
use App\Http\Requests\UpdateNeighborhoodRequest;
use Illuminate\Http\Request;

class NeighborhoodController extends Controller
{
    /**
     * Display a listing of the neighborhoods.
     */
    public function index()
    {
        $neighborhoods = Neighborhood::with('city')->get();
        return NeighborhoodResource::collection($neighborhoods);
    }

    /**
     * Store a newly created neighborhood in storage.
     */
    public function store(StoreNeighborhoodRequest $request)
    {
        $neighborhood = Neighborhood::create($request->validated());
        $neighborhood->load('city');
        
        return new NeighborhoodResource($neighborhood);
    }

    /**
     * Display the specified neighborhood.
     */
    public function show(Neighborhood $neighborhood)
    {
        $neighborhood->load('city');
        return new NeighborhoodResource($neighborhood);
    }

    /**
     * Update the specified neighborhood in storage.
     */
    public function update(UpdateNeighborhoodRequest $request, Neighborhood $neighborhood)
    {
        $neighborhood->update($request->validated());
        $neighborhood->load('city');
        
        return new NeighborhoodResource($neighborhood);
    }

    /**
     * Remove the specified neighborhood from storage.
     */
    public function destroy(Neighborhood $neighborhood)
    {
        $neighborhood->delete();
        return response()->json(['message' => 'Neighborhood deleted successfully']);
    }

    /**
     * Get neighborhoods by city ID.
     */
    public function getByCity($cityId)
    {
        $neighborhoods = Neighborhood::where('city_id', $cityId)->get();
        return NeighborhoodResource::collection($neighborhoods);
    }
}