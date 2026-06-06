<?php

namespace App\Http\Controllers;

use App\Http\Requests\StoreBusinessRequest;
use App\Http\Requests\UpdateBusinessRequest;
use App\Http\Resources\BusinessResource;
use App\Models\Business;
use Illuminate\Http\Request;
use App\Services\FileService;

class BusinessController extends Controller
{
    protected $fileService;

    public function __construct(FileService $fileService)
    {
        $this->fileService = $fileService;
    }
    public function index()
    {
        return BusinessResource::collection(Business::with(['logo', 'city', 'state', 'people', 'products.categories', 'products.file'])->get());
    }

    public function store(StoreBusinessRequest $request)
    {
        $business = Business::create($request->validated());
        return new BusinessResource($business->load('logo'));
    }

    public function show($id)
    {
        return new BusinessResource(Business::with(['logo', 'city', 'state', 'people'])->findOrFail($id));
    }

    public function update(UpdateBusinessRequest $request, $id)
    {
        $business = Business::findOrFail($id);
        $business->update($request->validated());
        return new BusinessResource($business->load('logo'));
    }

    public function destroy($id)
    {
        $business = Business::findOrFail($id);
        $business->delete();
        return response()->json(['message' => 'Business deleted successfully'], 200);
    }

    public function businessesForClient()
    {
        $user = auth()->user();

        if (! $user->hasRole('client')) {
            return response()->json(['message' => 'Acceso no autorizado.'], 403);
        }

        // Find active plan (not expired) - don't check starting_at to include scheduled plans
        $plan = \App\Models\Plan::where('user_email', $user->email)
            ->where('active', true)
            ->where('ending_at', '>=', now())
            ->first();

        if (! $plan) {
            return response()->json(['message' => 'Plan activo no encontrado.'], 404);
        }

        // Check if plan is scheduled (starting_at is in the future)
        $isScheduled = $plan->starting_at > now();

        // Filter businesses based on plan alfa_module and location (neighborhood-specific or city-wide)
        // Only show businesses with MercadoPago connected and NOT expired
        $businessQuery = Business::where('alfa_module_id', $plan->alfa_module_id)
            ->whereNotNull('mp_access_token')
            ->whereNotNull('mp_user_id')
            ->where(function($query) {
                $query->whereNull('mp_token_expires_at')
                      ->orWhere('mp_token_expires_at', '>', now());
            })
            ->meetingMinimumDiscount()
            ->meetingProductCount();

        if ($plan->neighborhood_id) {
            // Plan is neighborhood-specific, show only businesses in that neighborhood
            $businesses = $businessQuery->where('neighborhood_id', $plan->neighborhood_id)->with('logo')->get();
        } else {
            // Plan is city-wide, show all businesses in the city
            $businesses = $businessQuery->where('city_id', $plan->city_id)->with('logo')->get();
        }

        return response()->json([
            'data' => BusinessResource::collection($businesses),
            'plan_scheduled' => $isScheduled,
            'plan_starts_at' => $isScheduled ? $plan->starting_at->toISOString() : null,
        ]);
    }

    public function uploadLogo(Request $request)
    {
        \DB::beginTransaction();
        try {
            $request->validate([
                'file' => 'required|array'
            ]);

            $business = auth()->user()->person->business;

            if (! $business) {
                return response()->json(['message' => 'Business not found'], 404);
            }

            $file = $this->fileService->createFromFileData($request->input('file'));
            $business->logo_id = $file->id;
            $business->save();

            \DB::commit();

            return new BusinessResource($business->load('logo', 'alfaModule', 'city', 'state', 'neighborhood'));
        } catch (\Exception $e) {
            \DB::rollBack();
            \Log::error('Failed to upload logo: ' . $e->getMessage());
            return response()->json(['message' => 'Failed to upload logo.', 'error' => $e->getMessage()], 500);
        }
    }

    public function getBusinessLocations(Request $request)
    {
        $alfaModuleId = $request->query('alfa_module_id');

        // Base query for businesses
        $businessQuery = Business::query();
        
        if ($alfaModuleId) {
            $businessQuery->where('alfa_module_id', $alfaModuleId);
        }

        // Get states that have cities with businesses
        $states = $businessQuery->clone()
            ->whereNotNull('city_id')
            ->join('cities', 'businesses.city_id', '=', 'cities.id')
            ->join('states', 'cities.state_id', '=', 'states.id')
            ->select('states.id', 'states.name')
            ->distinct()
            ->orderBy('states.name')
            ->get()
            ->map(function ($state) {
                return [
                    'id' => $state->id,
                    'name' => $state->name
                ];
            });

        // Get cities that have businesses
        $cities = $businessQuery->clone()
            ->whereNotNull('city_id')
            ->with('city')
            ->get()
            ->pluck('city')
            ->filter()
            ->unique('id')
            ->values()
            ->map(function ($city) {
                return [
                    'id' => $city->id,
                    'name' => $city->name,
                    'state_id' => $city->state_id,
                    'postal_code' => $city->postal_code ?? 0
                ];
            });

        // Get neighborhoods that have businesses, only for cities with real neighborhoods
        // Cities that have real (non-generic) neighborhoods seeded.
        // Add new city IDs here when expanding neighborhood support to more cities.
        $capitalCityIds = [
            2755,  // C.A.B.A
            21415, // Córdoba Capital
            12452, // Santa Fe Capital
            16549, // Rosario
            16501, // Mar del Plata
        ];
        $neighborhoods = $businessQuery->clone()
            ->whereNotNull('neighborhood_id')
            ->whereIn('city_id', $capitalCityIds)
            ->with('neighborhood')
            ->get()
            ->pluck('neighborhood')
            ->filter()
            ->unique('id')
            ->values()
            ->map(function ($neighborhood) {
                return [
                    'id' => $neighborhood->id,
                    'name' => $neighborhood->name,
                    'city_id' => $neighborhood->city_id
                ];
            });

        return response()->json([
            'states' => $states,
            'cities' => $cities,
            'neighborhoods' => $neighborhoods
        ]);
    }
}
