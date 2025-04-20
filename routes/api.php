<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\AuthController;
use App\Http\Controllers\PersonController;
use App\Http\Controllers\BusinessController;
use App\Http\Controllers\AgencyController;
use App\Http\Controllers\ProductController;
use App\Http\Controllers\InvoiceController;
use App\Http\Controllers\PlanController;
use App\Http\Controllers\CityController;
use App\Http\Controllers\UserController;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Password;
use Illuminate\Support\Str;
use App\Models\User;

/*
|--------------------------------------------------------------------------
| API Routes
|--------------------------------------------------------------------------
| This file defines all the API routes for your application. These routes
| are grouped under the "api" middleware group and are used to handle
| various functionalities like authentication, user management, etc.
*/

// Authentication routes
Route::post('/register', [AuthController::class, 'register']); // Handles user registration
Route::post('/login', [AuthController::class, 'login']);       // Handles user login

// Email verification route
Route::get('/email/verify/{id}/{hash}', function ($id, $hash, Request $request) {
    $user = User::findOrFail($id);

    if (!hash_equals((string) $hash, sha1($user->getEmailForVerification()))) {
        return response()->json(['message' => 'Invalid verification link'], 403);
    }

    if ($user->hasVerifiedEmail()) {
        return redirect(config('app.frontend_url') . '/email-confirmation');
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

    \Log::info('Stored Password Reset Token', ['token' => $plainToken, 'email' => $user->email]);

    return redirect(config('app.frontend_url') . '/email-confirmation?name=' . urlencode($user->username) . '&token=' . $plainToken . '&email=' . urlencode($user->email));
})->middleware(['signed'])->name('verification.verify');

// Password reset route
Route::post('/reset-password', function (Request $request) {
    \Log::info('Reset Password Request', $request->all());

    $request->validate([
        'email' => 'required|email',
        'token' => 'required',
        'password' => 'required|confirmed|min:6',
    ]);

    $status = Password::reset(
        $request->only('email', 'password', 'password_confirmation', 'token'),
        function ($user, $password) {
            \Log::info('User Found for Password Reset', ['user' => $user->email]);
            $user->forceFill([
                'password' => Hash::make($password),
            ])->save();
        }
    );

    \Log::info('Password Reset Status', ['status' => $status]);

    if ($status === Password::PASSWORD_RESET) {
        return response()->json(['message' => 'Password reset successfully']);
    }

    \Log::error('Password Reset Failed', ['status' => $status]);
    return response()->json(['message' => 'Invalid or expired token'], 403);
});

// Admin-only routes (requires 'admin' role)
Route::middleware('auth:sanctum', 'verified', 'role:admin')->group(function () {
    Route::apiResource('people', PersonController::class);
    Route::apiResource('products', ProductController::class);
    Route::apiResource('businesses', BusinessController::class);
    Route::apiResource('agencies', AgencyController::class);
    Route::apiResource('plans', PlanController::class);
    Route::apiResource('invoices', InvoiceController::class);
    Route::apiResource('purchases', PurchaseController::class);
    Route::apiResource('cities', CityController::class);
    Route::apiResource('users', UserController::class);
});

// Agency user routes (requires 'agency_user' role)
Route::middleware('auth:sanctum', 'verified', 'role:agency_user')->group(function () {
    Route::post('/agency/createSale', [AgencyController::class, 'createSale']);
    Route::get('/invoices/agency/{agency}', [InvoiceController::class, 'getByAgency']);
});

// General authenticated user routes
Route::middleware('auth:sanctum', 'verified')->group(function () {
    Route::post('/logout', [AuthController::class, 'logout']);
    Route::get('/user', [UserController::class, 'me']);
});
