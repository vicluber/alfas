<?php
namespace App\Http\Controllers;

use App\Models\User;
use Illuminate\Http\Request;
use App\Http\Resources\UserResource;
use Illuminate\Support\Str;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Password;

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
            'email' => 'required|email|unique:users',
            'password' => 'required|string|confirmed',
            'role' => 'required|string',
            'person_id' => 'required|exists:people,id',
            'is_new' => 'sometimes|boolean',
        ]);

        $data['password'] = bcrypt($data['password']);
        $data['username'] = $data['email'];

        $user = User::create($data);

        return new UserResource($user->load('person'));
    }

    public function update(Request $request, User $user)
    {
        $data = $request->validate([
            'email' => 'sometimes|email|unique:users,email,' . $user->id,
            'password' => 'sometimes|string|confirmed',
            'role' => 'sometimes|string',
            'person_id' => 'sometimes|exists:people,id',
        ]);

        if (isset($data['password'])) {
            $data['password'] = bcrypt($data['password']);
        }

        if (isset($data['email'])) {
            $data['username'] = $data['email'];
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

    public function verifyEmail($id, $hash, Request $request)
    {
        $user = User::findOrFail($id);

        if (!hash_equals((string) $hash, sha1($user->getEmailForVerification()))) {
            return response()->json(['message' => 'Invalid verification link'], 403);
        }

        if ($user->hasVerifiedEmail()) {
            return redirect(config('app.url') . '/login?verified=1');
        }
        if(!$user->isNew){
            $user->markEmailAsVerified();
            return redirect(config('app.url') . '/login?verified=1');
        }

        $user->markEmailAsVerified();

        // Generate plain token
        $plainToken = Str::random(64);

        // Store hashed token in password_reset_tokens table
        \DB::table('password_reset_tokens')->updateOrInsert(
            ['email' => $user->email],
            [
                'token' => Hash::make($plainToken),
                'created_at' => now(),
            ]
        );

        return redirect(config('app.url') . '/email-confirmation?name=' . urlencode($user->username) . '&token=' . $plainToken . '&email=' . urlencode($user->email));
    }

    public function forgotPassword(Request $request)
    {
        $request->validate(['email' => 'required|email']);

        $status = Password::sendResetLink(
            $request->only('email')
        );

        if ($status === Password::RESET_LINK_SENT) {
            return response()->json(['message' => 'Password reset link sent to your email']);
        }

        $message = match($status) {
            Password::INVALID_USER => 'No user found with that email address',
            Password::THROTTLED => 'Too many password reset attempts. Please wait before trying again',
            default => 'Unable to send password reset link'
        };

        return response()->json(['message' => $message], 400);
    }

    public function resetPassword(Request $request)
    {
        $request->validate([
            'email' => 'required|email',
            'token' => 'required',
            'password' => 'required|confirmed|min:6',
        ]);

        $status = Password::reset(
            $request->only('email', 'password', 'password_confirmation', 'token'),
            function ($user, $password) {
                $user->forceFill([
                    'password' => Hash::make($password),
                ])->save();
            }
        );

        if ($status === Password::PASSWORD_RESET) {
            return response()->json(['message' => 'Password reset successfully']);
        }

        return response()->json(['message' => 'Invalid or expired token'], 403);
    }
}
