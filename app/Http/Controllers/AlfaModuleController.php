<?php

namespace App\Http\Controllers;

use App\Http\Controllers\Controller;
use App\Http\Requests\StoreAlfaModuleRequest;
use App\Http\Requests\UpdateAlfaModuleRequest;
use App\Http\Resources\AlfaModuleResource;
use App\Models\AlfaModule;

class AlfaModuleController extends Controller
{
    public function index()
    {
        $alfaModules = AlfaModule::all();
        return AlfaModuleResource::collection($alfaModules);
    }

    public function store(StoreAlfaModuleRequest $request)
    {
        $alfaModule = AlfaModule::create($request->validated());
        return new AlfaModuleResource($alfaModule);
    }

    public function show($id)
    {
        $alfaModule = AlfaModule::findOrFail($id);
        return new AlfaModuleResource($alfaModule);
    }

    public function update(UpdateAlfaModuleRequest $request, $id)
    {
        $alfaModule = AlfaModule::findOrFail($id);
        $alfaModule->update($request->validated());
        return new AlfaModuleResource($alfaModule);
    }

    public function destroy($id)
    {
        $alfaModule = AlfaModule::findOrFail($id);
        $alfaModule->delete();
        return response()->json(['message' => 'AlfaModule deleted']);
    }
}
