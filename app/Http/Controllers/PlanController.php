<?php

namespace App\Http\Controllers;

use App\Http\Controllers\Controller;
use App\Models\Plan;
use App\Http\Requests\StorePlanRequest;
use App\Http\Requests\UpdatePlanRequest;
use App\Http\Resources\PlanResource;
use Illuminate\Support\Str;
use Carbon\Carbon;

class PlanController extends Controller
{
    public function index()
    {
        return PlanResource::collection(Plan::all());
    }

    public function store(StorePlanRequest $request)
    {
        $data = $request->validated();
        $data['starting_date'] = Carbon::parse($data['starting_date'])->format('Y-m-d');
        $data['ending_date'] = Carbon::parse($data['ending_date'])->format('Y-m-d');
        $data['token'] = Str::random(64);
        $data['active'] = $data['active'] ?? false;
        $plan = Plan::create($data);
        return new PlanResource($plan);
    }

    public function show(Plan $plan)
    {
        return new PlanResource($plan);
    }

    public function update(UpdatePlanRequest $request, Plan $plan)
    {
        $plan->update($request->validated());
        return new PlanResource($plan);
    }

    public function destroy(Plan $plan)
    {
        $plan->delete();
        return response()->noContent();
    }
}
