<?php

namespace App\Http\Controllers;

use App\Models\AlfaZone;
use App\Models\Neighborhood;
use Illuminate\Http\Request;

class AlfaZoneController extends Controller
{
    public function index()
    {
        $zones = AlfaZone::with('city')
            ->withCount('neighborhoods')
            ->where(function ($q) {
                $q->whereHas('neighborhoods', fn($n) => $n->where('name', '!=', 'General'))
                  ->orWhereDoesntHave('neighborhoods');
            })
            ->orderBy('city_id')
            ->orderBy('name')
            ->get();

        return response()->json(['data' => $zones]);
    }

    public function store(Request $request)
    {
        $data = $request->validate([
            'name'               => ['required', 'string', 'max:255'],
            'city_id'            => ['required', 'exists:cities,id'],
            'neighborhood_ids'   => ['required', 'array', 'min:1'],
            'neighborhood_ids.*' => ['exists:neighborhoods,id'],
        ]);

        $zone = AlfaZone::create([
            'name'    => $data['name'],
            'city_id' => $data['city_id'],
        ]);

        Neighborhood::whereIn('id', $data['neighborhood_ids'])
            ->update(['alfa_zone_id' => $zone->id]);

        return response()->json(['data' => $zone->load('city')->loadCount('neighborhoods')], 201);
    }

    public function update(Request $request, AlfaZone $alfaZone)
    {
        $data = $request->validate([
            'name'               => ['required', 'string', 'max:255'],
            'neighborhood_ids'   => ['required', 'array'],
            'neighborhood_ids.*' => ['exists:neighborhoods,id'],
        ]);

        $alfaZone->update(['name' => $data['name']]);

        // Unassign neighborhoods removed from this zone
        Neighborhood::where('alfa_zone_id', $alfaZone->id)
            ->whereNotIn('id', $data['neighborhood_ids'])
            ->update(['alfa_zone_id' => null]);

        // Assign new neighborhoods
        Neighborhood::whereIn('id', $data['neighborhood_ids'])
            ->update(['alfa_zone_id' => $alfaZone->id]);

        return response()->json(['data' => $alfaZone->load('city')->loadCount('neighborhoods')]);
    }

    public function destroy(AlfaZone $alfaZone)
    {
        $alfaZone->neighborhoods()->update(['alfa_zone_id' => null]);
        $alfaZone->delete();

        return response()->json(['message' => 'Zona eliminada correctamente']);
    }
}
