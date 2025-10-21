<?php

// COMMENTED OUT: Feature may not be needed anymore
// This controller handles module assignments but the feature has been commented out

namespace App\Http\Controllers;

use App\Models\AlfaModule;
use App\Models\State;
use App\Models\City;
use App\Models\Neighborhood;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class ModuleAssignmentController extends Controller
{
    public function index()
    {
        // Get all assignments from the modulables table
        $assignments = DB::table('modulables')
            ->join('alfa_modules', 'modulables.alfa_module_id', '=', 'alfa_modules.id')
            ->select([
                'modulables.id',
                'modulables.alfa_module_id',
                'modulables.modulable_type',
                'modulables.modulable_id',
                'alfa_modules.name as alfa_module_name',
                'modulables.created_at'
            ])
            ->get()
            ->map(function ($assignment) {
                // Get the place name based on type
                $placeType = '';
                $placeName = '';
                
                if ($assignment->modulable_type === 'App\\Models\\State') {
                    $place = State::find($assignment->modulable_id);
                    $placeType = 'Estado';
                    $placeName = $place ? $place->name : 'N/A';
                } elseif ($assignment->modulable_type === 'App\\Models\\City') {
                    $place = City::find($assignment->modulable_id);
                    $placeType = 'Ciudad';
                    $placeName = $place ? $place->name : 'N/A';
                } elseif ($assignment->modulable_type === 'App\\Models\\Neighborhood') {
                    $place = Neighborhood::find($assignment->modulable_id);
                    $placeType = 'Barrio';
                    $placeName = $place ? $place->name : 'N/A';
                }
                
                return [
                    'id' => $assignment->id,
                    'alfa_module_id' => $assignment->alfa_module_id,
                    'alfa_module_name' => $assignment->alfa_module_name,
                    'place_type' => $placeType,
                    'place_name' => $placeName,
                    'modulable_type' => $assignment->modulable_type,
                    'modulable_id' => $assignment->modulable_id,
                    'created_at' => $assignment->created_at
                ];
            });

        return response()->json($assignments);
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'alfa_module_id' => 'required|exists:alfa_modules,id',
            'place_type' => 'required|in:state,city,neighborhood',
            'place_id' => 'required|integer'
        ]);

        // Map place types to model classes
        $modelMap = [
            'state' => State::class,
            'city' => City::class,
            'neighborhood' => Neighborhood::class
        ];

        $modelClass = $modelMap[$validated['place_type']];
        
        // Verify the place exists
        $place = $modelClass::find($validated['place_id']);
        if (!$place) {
            return response()->json(['error' => 'Place not found'], 404);
        }

        // Get the AlfaModule and attach the place
        $alfaModule = AlfaModule::findOrFail($validated['alfa_module_id']);
        
        // Use the appropriate relationship method
        $relationshipMethod = match($validated['place_type']) {
            'state' => 'states',
            'city' => 'cities', 
            'neighborhood' => 'neighborhoods'
        };

        // Check if already exists
        if ($alfaModule->{$relationshipMethod}()->where('modulable_id', $validated['place_id'])->exists()) {
            return response()->json(['error' => 'Assignment already exists'], 409);
        }

        // Create the assignment
        $alfaModule->{$relationshipMethod}()->attach($validated['place_id']);

        return response()->json(['message' => 'Assignment created successfully'], 201);
    }

    public function destroy($id)
    {
        $deleted = DB::table('modulables')->where('id', $id)->delete();
        
        if ($deleted) {
            return response()->json(['message' => 'Assignment deleted successfully']);
        }
        
        return response()->json(['error' => 'Assignment not found'], 404);
    }
}
