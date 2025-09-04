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
        return BusinessResource::collection(Business::with(['logo', 'city', 'state', 'people'])->get());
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

    public function businessesForTourist()
    {
        $user = auth()->user();

        if (! $user->hasRole('client')) {
            return response()->json(['message' => 'Acceso no autorizado.'], 403);
        }

        $plan = \App\Models\Plan::where('user_email', $user->email)
            ->where('active', true)
            ->whereDate('starting_date', '<=', now())
            ->whereDate('ending_date', '>=', now())
            ->first();

        if (! $plan) {
            return response()->json(['message' => 'Plan activo no encontrado.'], 404);
        }

        $businesses = Business::where('city_id', $plan->city_id)->with('logo')->get();

        return BusinessResource::collection($businesses);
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

            return new BusinessResource($business->load('logo'));
        } catch (\Exception $e) {
            \DB::rollBack();
            \Log::error('Failed to upload logo: ' . $e->getMessage());
            return response()->json(['message' => 'Failed to upload logo.', 'error' => $e->getMessage()], 500);
        }
    }
}
