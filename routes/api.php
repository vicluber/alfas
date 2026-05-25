<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\AuthController;
use App\Http\Controllers\AgreementController;
use App\Http\Controllers\PersonController;
use App\Http\Controllers\BusinessController;
use App\Http\Controllers\AgencyController;
use App\Http\Controllers\ProductController;
use App\Http\Controllers\InvoiceController;
use App\Http\Controllers\PlanController;
use App\Http\Controllers\CityController;
use App\Http\Controllers\NeighborhoodController;
use App\Http\Controllers\StateController;
use App\Http\Controllers\UserController;
use App\Http\Controllers\PurchaseController;
use App\Http\Controllers\InvitationController;
use App\Http\Controllers\MarketProductController;
use App\Http\Controllers\AlfaModuleController;
use App\Http\Controllers\AlfaZoneController;
use App\Http\Controllers\RevenueDistributionRuleController;
use App\Http\Controllers\RevenueDistributionController;
use App\Http\Controllers\ModuleAssignmentController;
use App\Http\Controllers\CreditController;
use App\Http\Controllers\CategoryController;
use App\Http\Controllers\BusinessProofController;
use App\Http\Controllers\BusinessMercadoPagoController;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Password;
use Illuminate\Support\Str;
use App\Models\User;
use App\Http\Controllers\FileUploadController;

/*
|--------------------------------------------------------------------------
| API Routes
|--------------------------------------------------------------------------
| This file defines all the API routes for your application. These routes
| are grouped under the "api" middleware group and are used to handle
| various functionalities like authentication, user management, etc.
*/

Route::post('/register', [AuthController::class, 'register'])->middleware('throttle:5,1');
Route::post('/login', [AuthController::class, 'login'])->middleware('throttle:10,1');
Route::post('/logout', [AuthController::class, 'logout'])->middleware('auth:sanctum');

// Mobile-specific authentication (stateless token-only, no session/CSRF)
Route::post('/mobile/login', [AuthController::class, 'tokenLogin'])->middleware('throttle:10,1');
Route::post('/mobile/logout', [AuthController::class, 'tokenLogout'])->middleware('auth:sanctum');

Route::get('/email/verify/{id}/{hash}', [UserController::class, 'verifyEmail'])->middleware(['signed'])->name('verification.verify');
Route::post('/email/verification/resend', [UserController::class, 'resendVerificationEmail']);
Route::post('/forgot-password', [UserController::class, 'forgotPassword']);
Route::post('/reset-password', [UserController::class, 'resetPassword']);
Route::get('/session-check', [AuthController::class, 'checkSession']);
Route::get('states', [StateController::class, 'index']);
Route::get('cities', [CityController::class, 'index']);
Route::get('neighborhoods', [NeighborhoodController::class, 'index']);
Route::get('neighborhoods/city/{cityId}', [NeighborhoodController::class, 'getByCity']);
Route::get('businesses/locations', [BusinessController::class, 'getBusinessLocations']);

// Authenticated user routes (all roles except client and external_user)
Route::middleware('auth:sanctum', 'verified')->group(function () {
    Route::put('/user/mp-alias', [PersonController::class, 'updateMpAlias']);
});

// Admin-only routes (requires 'admin' role)
Route::middleware('auth:sanctum', 'verified', 'role:admin')
    ->prefix('admin')
    ->group(function () {
    Route::apiResource('people', PersonController::class);
    Route::get('/credits/all-people', [CreditController::class, 'getAllPeopleCredits']);
    Route::get('/credits/withdrawal-request/{personId}', [CreditController::class, 'getWithdrawalRequestDetails']);
    Route::get('/people/{personId}/credits', [CreditController::class, 'getPersonCredits']);
    Route::post('/people/{personId}/credits/transfer', [CreditController::class, 'adminTransferRevenue']);
    Route::post('/credits/mark-transferred/{personId}', [CreditController::class, 'markWithdrawalAsTransferred']);
    Route::apiResource('products', ProductController::class);
    Route::apiResource('businesses', BusinessController::class);
    Route::apiResource('agencies', AgencyController::class);
    Route::apiResource('plans', PlanController::class);
    Route::apiResource('invoices', InvoiceController::class);
    Route::apiResource('purchases', PurchaseController::class)->except(['store']);
    Route::get('/cities/state/{stateId}', [CityController::class, 'getByState']);
    Route::apiResource('users', UserController::class);
    Route::apiResource('agreements', AgreementController::class);
    Route::apiResource('neighborhoods', NeighborhoodController::class);
    Route::apiResource('alfa-modules', AlfaModuleController::class);
    Route::apiResource('alfa-zones', AlfaZoneController::class)->except(['show']);
    Route::apiResource('revenue-distribution-rules', RevenueDistributionRuleController::class);
    Route::get('/revenue-distributions', [RevenueDistributionController::class, 'index']);
    Route::apiResource('categories', CategoryController::class);
    Route::get('/revenue-distribution-rules-options', [RevenueDistributionRuleController::class, 'getOptions']);
    // COMMENTED OUT: Feature may not be needed anymore
    // Route::get('/module-assignments', [ModuleAssignmentController::class, 'index']);
    // Route::post('/module-assignments', [ModuleAssignmentController::class, 'store']);
    // Route::delete('/module-assignments/{id}', [ModuleAssignmentController::class, 'destroy']);
    Route::post('/invitations', [InvitationController::class, 'send']);
    Route::post('/invitations/external-user', [InvitationController::class, 'sendExternalUser']);
    Route::get('/download-business-proof/{file}', [BusinessProofController::class, 'adminDownload'])->name('admin.download-business-proof');
});

// Agency user routes (requires 'agency_user' role)
Route::middleware('auth:sanctum', 'verified', 'role:agency_user')
    ->prefix('agency')
    ->group(function () {
    Route::post('/createSale', [AgencyController::class, 'createSale']);
    Route::get('/invoices', [InvoiceController::class, 'index']);
    Route::get('/agreements/{agency}', [AgreementController::class, 'getByAgency']);
    Route::get('/sale/{saleID}', [InvoiceController::class, 'getSale']);

    Route::get('/cities/state/{stateId}', [CityController::class, 'getByState']);
    // File upload route
    Route::post('/upload', [FileUploadController::class, 'upload']);
    Route::post('/createAgreement', [AgencyController::class, 'createAgreement']);
    
    // Credit management routes
    Route::get('/credits', [CreditController::class, 'index']);
    Route::get('/credits/history', [CreditController::class, 'withdrawalHistory']);
    Route::post('/credits/cash-out', [CreditController::class, 'cashOut']);
    Route::post('/credits/preview-cash-out', [CreditController::class, 'previewCashOut']);
    Route::get('/credits/can-cash-out', [CreditController::class, 'canCashOut']);
    Route::post('/credits/request-withdrawal', [CreditController::class, 'requestWithdrawal']);

    // Revenue distributions for this agency user
    Route::get('/revenue-distributions', [RevenueDistributionController::class, 'indexForAgency']);
});

Route::middleware('auth:sanctum', 'verified', 'role:business_user')
    ->prefix('business')
    ->group(function () {
      Route::apiResource('products', ProductController::class);
      Route::post('/logo', [BusinessController::class, 'uploadLogo']);

      // Credit management routes
      Route::get('/credits', [CreditController::class, 'index']);
      Route::get('/credits/history', [CreditController::class, 'withdrawalHistory']);
      Route::post('/credits/cash-out', [CreditController::class, 'cashOut']);
      Route::post('/credits/preview-cash-out', [CreditController::class, 'previewCashOut']);
      Route::get('/credits/can-cash-out', [CreditController::class, 'canCashOut']);
      Route::post('/credits/request-withdrawal', [CreditController::class, 'requestWithdrawal']);

      // MercadoPago OAuth routes
      Route::get('/mercadopago/auth-url', [BusinessMercadoPagoController::class, 'getAuthorizationUrl']);
      Route::get('/mercadopago/status', [BusinessMercadoPagoController::class, 'getStatus']);
      Route::post('/mercadopago/disconnect', [BusinessMercadoPagoController::class, 'disconnect']);
    }
);

Route::middleware('auth:sanctum', 'verified', 'role:host_user')
    ->prefix('host')
    ->group(function () {
    Route::get('/agreements/business/{business}', [AgreementController::class, 'getByBusiness']);
    Route::post('/plans', [PlanController::class, 'startHostPlanPurchase']);
    Route::get('/invoices', [InvoiceController::class, 'indexForHost']);
    Route::get('/revenue-distributions', [RevenueDistributionController::class, 'indexForHost']);

    // Credit management routes
    Route::get('/credits', [CreditController::class, 'index']);
    Route::get('/credits/history', [CreditController::class, 'withdrawalHistory']);
    Route::post('/credits/cash-out', [CreditController::class, 'cashOut']);
    Route::post('/credits/preview-cash-out', [CreditController::class, 'previewCashOut']);
    Route::get('/credits/can-cash-out', [CreditController::class, 'canCashOut']);
    Route::post('/credits/request-withdrawal', [CreditController::class, 'requestWithdrawal']);
});

Route::middleware('auth:sanctum', 'verified', 'role:client')
    ->prefix('client')
    ->group(function () {
    Route::get('/business/{business}/products', [ProductController::class, 'productsForClientBusiness']);
    Route::get('/businesses', [BusinessController::class, 'businessesForClient']);
    Route::get('/purchases/marketplace', [PurchaseController::class, 'myMarketplacePurchases']);
    Route::post('/purchases/mercadopago', [PurchaseController::class, 'startMercadoPago']);
    Route::post('/purchases/use', [PurchaseController::class, 'markAsUsed']);
    Route::post('/market-products', [MarketProductController::class, 'store']);
});

// External user routes (requires 'external_user' role)
Route::middleware('auth:sanctum', 'verified', 'role:external_user')
    ->prefix('external')
    ->group(function () {
    Route::post('/submit-business-proof', [BusinessProofController::class, 'submit']);
});

Route::get('/mercadopago/purchase/callback', [PurchaseController::class, 'mercadoPagoCallback'])->name('mercadopago.purchase.callback');
Route::get('/plans/pricing', [PlanController::class, 'getPlanPricing']);
Route::post('/plans/mercadopago', [PlanController::class, 'startMercadoPagoPlanPurchase']);
Route::post('/plans/check-status', [PlanController::class, 'checkStatus']);
Route::get('/mercadopago/plan/callback', [PlanController::class, 'mercadoPagoPlanCallback'])->name('mercadopago.plan.callback');

// MercadoPago OAuth callback (public route - MercadoPago redirects here after authorization)
Route::get('/oauth/mercadopago/callback', [BusinessMercadoPagoController::class, 'handleCallback'])->name('mercadopago.oauth.callback');

// Public signed route for downloading business proof files from email links
Route::get('/download-business-proof/{file}', [BusinessProofController::class, 'download'])
    ->middleware('signed')
    ->name('download-business-proof');

// Public signed route for inviting client from email link
Route::get('/invite-client-from-email', [BusinessProofController::class, 'inviteClientFromEmail'])
    ->middleware('signed')
    ->name('invite-client-from-email');

// Public marketplace routes
Route::get('/market-products', [MarketProductController::class, 'index']);
Route::get('/market-products/price', [MarketProductController::class, 'getMarketplacePrice']);

Route::get('/plans/invitation-check', [PlanController::class, 'checkInvitation']);
Route::post('/plans/accept', [PlanController::class, 'acceptInvitation'])->middleware('throttle:5,1');
Route::post('/plans/accept-existing', [PlanController::class, 'acceptInvitationExistingUser'])->middleware('throttle:5,1');
Route::post('/invitations/accept', [InvitationController::class, 'accept'])->middleware('throttle:5,1');
Route::get('/agreements/check', [AgreementController::class, 'checkInvitation']);
Route::post('/agreements/accept-existing', [AgreementController::class, 'acceptInvitationExistingUser'])->middleware('throttle:5,1');
Route::post('/agreements/accept', [AgreementController::class, 'acceptInvitation'])->middleware('throttle:5,1');

// Routes available to any authenticated user
Route::middleware('auth:sanctum', 'verified')->group(function () {
    Route::get('/user', [UserController::class, 'me']);
    Route::post('/user/request-account-deletion', [UserController::class, 'requestAccountDeletion']);
    // Shared lookup data
    Route::get('/cities/state/{stateId}', [CityController::class, 'getByState']);
    Route::get('/alfa-modules', [AlfaModuleController::class, 'index']);
    // Categories - read-only access for all authenticated users
    Route::get('/categories', [CategoryController::class, 'index']);
    Route::get('/categories/active', [CategoryController::class, 'active']);
    Route::get('/categories/by-module/{alfaModuleId}', [CategoryController::class, 'byModule']);
    Route::get('/categories/{category}', [CategoryController::class, 'show']);
    // File upload accessible by any authenticated user
    Route::post('/upload', [FileUploadController::class, 'upload']);
});
