<?php
namespace App\Http\Controllers;

use App\Models\User;
use Illuminate\Http\Request;
use App\Http\Resources\UserResource;

class UserController extends Controller
{
    public function index()
    {
        return UserResource::collection(User::with('person')->get());
    }

    public function show(User $user)
    {
        return new UserResource($user->load('person'));
    }

    public function store(Request $request)
    {
        $data = $request->validate([
            'username' => 'required|string',
            'email' => 'required|email|unique:users',
            'password' => 'required|string|confirmed',
            'role' => 'required|string',
            'person_id' => 'required|exists:people,id',
        ]);

        $data['password'] = bcrypt($data['password']);

        $user = User::create($data);

        return new UserResource($user->load('person'));
    }

    public function update(Request $request, User $user)
    {
        $data = $request->validate([
            'username' => 'sometimes|string',
            'email' => 'sometimes|email|unique:users,email,' . $user->id,
            'password' => 'sometimes|string|confirmed',
            'role' => 'sometimes|string',
            'person_id' => 'sometimes|exists:people,id',
        ]);

        if (isset($data['password'])) {
            $data['password'] = bcrypt($data['password']);
        }

        $user->update($data);

        return new UserResource($user->load('person'));
    }

    public function destroy(User $user)
    {
        $user->delete();

        return response()->noContent();
    }

    public function me(Request $request)
    {
        return new UserResource($request->user()->load('person'));
    }
}
