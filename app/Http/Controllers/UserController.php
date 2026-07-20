<?php
namespace App\Http\Controllers;

use App\Models\User;
use Illuminate\Http\Request;
use App\Http\Resources\UserResource;
use Illuminate\Support\Str;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Facades\Password;
use Illuminate\Validation\Rules\Password as PasswordRule;
use App\Mail\AccountDeletionRequestMail;

class UserController extends Controller
{
    public function index()
    {
        return UserResource::collection(User::with('person.city', 'person.state')->get());
    }

    public function show(User $user)
    {
        return new UserResource($user->load('person.city', 'person.state'));
    }

    public function store(Request $request)
    {
        $data = $request->validate([
            'email' => 'required|email|unique:users',
            'password' => ['required', 'confirmed', PasswordRule::min(8)->mixedCase()->numbers()->symbols()],
            'role' => 'required|string|in:admin,agency_user,host_user,business_user,client,external_user',
            'person_id' => 'required|exists:people,id',
            'is_new' => 'sometimes|boolean',
        ]);

        $data['password'] = Hash::make($data['password']);
        $data['username'] = $data['email'];

        $user = User::create($data);

        return new UserResource($user->load('person.city', 'person.state'));
    }

    public function update(Request $request, User $user)
    {
        $data = $request->validate([
            'email' => 'sometimes|email|unique:users,email,' . $user->id,
            'password' => ['sometimes', 'confirmed', PasswordRule::min(8)->mixedCase()->numbers()->symbols()],
            'role' => 'sometimes|string|in:admin,agency_user,host_user,business_user,client,external_user',
            'person_id' => 'sometimes|exists:people,id',
        ]);

        if (isset($data['password'])) {
            $data['password'] = Hash::make($data['password']);
        }

        if (isset($data['email'])) {
            $data['username'] = $data['email'];
        }

        $user->update($data);

        return new UserResource($user->load('person.city', 'person.state'));
    }

    public function destroy(User $user)
    {
        $user->delete();

        return response()->noContent();
    }

    public function me(Request $request)
    {
        return new UserResource($request->user()->load('person.city', 'person.state'));
    }

    public function verifyEmail($id, $hash, Request $request)
    {
        $user = User::findOrFail($id);

        if (!hash_equals((string) $hash, sha1($user->getEmailForVerification()))) {
            return response()->json(['message' => 'Enlace de verificación inválido'], 403);
        }

        if ($user->hasVerifiedEmail()) {
            return redirect(config('app.url') . '/login?verified=1');
        }
        if(!$user->is_new){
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
            return response()->json(['message' => 'Enlace de restablecimiento de contraseña enviado a tu email']);
        }

        $message = match($status) {
            Password::INVALID_USER => 'No se encontró usuario con esa dirección de email',
            Password::THROTTLED => 'Demasiados intentos de restablecimiento de contraseña. Por favor espera antes de intentar de nuevo',
            default => 'No se pudo enviar el enlace de restablecimiento de contraseña'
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
            return response()->json(['message' => 'Contraseña restablecida exitosamente']);
        }

        return response()->json(['message' => 'Token inválido o expirado'], 403);
    }

    public function requestAccountDeletion(Request $request)
    {
        $request->validate([
            'password' => 'required|string',
        ]);

        $user = auth()->user();

        if (!Hash::check($request->password, $user->password)) {
            return response()->json(['message' => 'La contraseña es incorrecta.'], 422);
        }

        $person = $user->person;

        Mail::to(config('mail.admin_address'))->send(new AccountDeletionRequestMail([
            'user_id'      => $user->id,
            'user_name'    => $person ? trim("{$person->first_name} {$person->last_name}") : 'No especificado',
            'user_email'   => $user->email,
            'user_role'    => $user->role,
            'request_date' => now()->format('d/m/Y H:i'),
        ]));

        return response()->json([
            'message' => 'Tu solicitud fue recibida. Tus datos serán eliminados dentro de los próximos 30 días y te notificaremos cuando se complete.',
        ]);
    }

    public function resendVerificationEmail(Request $request)
    {
        $request->validate([
            'email' => 'required|email|exists:users,email'
        ]);

        $user = User::where('email', $request->email)->first();

        if ($user->hasVerifiedEmail()) {
            return response()->json(['message' => 'El email ya está verificado'], 400);
        }

        $user->sendEmailVerificationNotification();

        return response()->json(['message' => 'Email de verificación reenviado exitosamente']);
    }
}
