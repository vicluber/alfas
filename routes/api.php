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
use Illuminate\Foundation\Auth\EmailVerificationRequest;
use Illuminate\Support\Facades\Hash;
use App\Models\User;

/*
|--------------------------------------------------------------------------
| API Routes
|--------------------------------------------------------------------------
|
| Here is where you can register API routes for your application. These
| routes are loaded by the RouteServiceProvider and all of them will
| be assigned to the "api" middleware group. Make something great!
|
*/

Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']);

Route::get('/email/verify/{id}/{hash}', function ($id, $hash, Request $request) {
    $user = User::findOrFail($id);

    if (! hash_equals((string) $hash, sha1($user->getEmailForVerification()))) {
        return response()->json(['message' => 'Invalid verification link'], 403);
    }

    if ($user->hasVerifiedEmail()) {
        return redirect(config('app.frontend_url') . '/email-confirmation');
    }

    $user->markEmailAsVerified();

    return redirect(config('app.frontend_url') . '/email-confirmation?name=' . urlencode($user->username));
})->middleware(['signed'])->name('verification.verify');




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

Route::middleware('auth:sanctum', 'verified', 'role:agency_user')->group(function () {
    Route::post('/agency/createSale', [AgencyController::class, 'createSale']);
    Route::get('/invoices/agency/{agency}', [\App\Http\Controllers\InvoiceController::class, 'getByAgency']);
    Route::apiResource('cities', CityController::class);
});

Route::middleware('auth:sanctum', 'verified')->group(function () {
    Route::post('/logout', [AuthController::class, 'logout']);
    Route::get('/user', [UserController::class, 'me']);
});