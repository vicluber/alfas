<?php

namespace App\Http\Controllers;

use App\Http\Controllers\Controller;
use App\Models\Plan;
use App\Models\Person;
use App\Models\User;
use App\Http\Requests\StorePlanRequest;
use App\Http\Requests\UpdatePlanRequest;
use App\Http\Resources\PlanResource;
use Illuminate\Support\Str;
use Carbon\Carbon;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Mail;
use App\Mail\PlanInvitationMail;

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

        Mail::to($plan->user_email)->send(new PlanInvitationMail($plan));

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

    public function acceptInvitation(Request $request)
    {
        $data = $request->validate([
            'token' => 'required|string',
            'email' => 'required|email',
            'username' => 'required|string',
            'first_name' => 'required|string',
            'last_name' => 'required|string',
            'password' => 'required|confirmed',
            'address' => 'nullable|string',
            'tax_number' => 'nullable|string',
        ]);

        $plan = Plan::where('token', $data['token'])
            ->where('user_email', $data['email'])
            ->where('active', false)
            ->firstOrFail();

        \DB::beginTransaction();

        try {
            $person = Person::create([
                'first_name' => $data['first_name'],
                'last_name' => $data['last_name'],
                'address' => $data['address'] ?? null,
                'tax_number' => $data['tax_number'] ?? null,
            ]);

            $user = User::create([
                'person_id' => $person->id,
                'username' => $data['username'],
                'email' => $data['email'],
                'password' => $data['password'],
                'role' => 'external_user',
            ]);

            $user->sendEmailVerificationNotification();

            // Mark the plan as active once the user has registered
            $plan->active = true;
            $plan->save();

            \DB::commit();

            return response()->json(['message' => 'Invitation accepted']);
        } catch (\Exception $e) {
            \DB::rollBack();
            return response()->json([
                'message' => 'Failed to accept invitation',
                'error' => $e->getMessage(),
            ], 500);
        }
    }
}
