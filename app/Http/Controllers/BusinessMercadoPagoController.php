<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;
use App\Models\Business;
use App\Services\MercadoPagoService;

class BusinessMercadoPagoController extends Controller
{
    protected MercadoPagoService $mercadoPago;

    public function __construct(MercadoPagoService $mercadoPago)
    {
        $this->mercadoPago = $mercadoPago;
    }

    /**
     * Generate MercadoPago OAuth authorization URL
     */
    public function getAuthorizationUrl(Request $request)
    {
        try {
            $user = $request->user();
            $business = $user->person->business;

            if (!$business) {
                return response()->json([
                    'error' => 'No business found for this user'
                ], 404);
            }

            // Generate PKCE code_verifier and code_challenge
            $codeVerifier = bin2hex(random_bytes(32));
            $codeChallenge = rtrim(strtr(base64_encode(hash('sha256', $codeVerifier, true)), '+/', '-_'), '=');
            $state = bin2hex(random_bytes(16));

            // Store in cache instead of session — the callback arrives with a MercadoPago
            // Referer, so Sanctum never starts a session for it.
            Cache::put("mp_oauth_{$state}", [
                'business_id' => $business->id,
                'code_verifier' => $codeVerifier,
            ], now()->addMinutes(15));

            $appId = config('services.mercadopago.app_id');
            $redirectUri = route('mercadopago.oauth.callback');

            $authUrl = "https://auth.mercadopago.com.ar/authorization?" . http_build_query([
                'client_id' => $appId,
                'response_type' => 'code',
                'platform_id' => 'mp',
                'redirect_uri' => $redirectUri,
                'state' => $state,
                'code_challenge' => $codeChallenge,
                'code_challenge_method' => 'S256',
            ]);

            return response()->json([
                'auth_url' => $authUrl
            ]);
        } catch (\Exception $e) {
            Log::error('Error generating MercadoPago auth URL: ' . $e->getMessage());
            return response()->json([
                'error' => 'Failed to generate authorization URL'
            ], 500);
        }
    }

    /**
     * Handle OAuth callback from MercadoPago
     */
    public function handleCallback(Request $request)
    {
        $code = $request->input('code');
        $error = $request->input('error');

        // Check if user cancelled
        if ($error || !$code) {
            Log::warning('MercadoPago OAuth cancelled or failed', ['error' => $error]);
            return redirect('/business?mp_error=cancelled');
        }

        try {
            // Retrieve state stored in cache during auth URL generation
            $state = $request->input('state');
            if (!$state) {
                Log::error('No state parameter in MercadoPago OAuth callback');
                return redirect('/business?mp_error=session_expired');
            }

            $oauthData = Cache::get("mp_oauth_{$state}");
            if (!$oauthData) {
                Log::error('OAuth state not found in cache (expired or missing)', ['state' => $state]);
                return redirect('/business?mp_error=session_expired');
            }

            $codeVerifier = $oauthData['code_verifier'];
            $businessId = $oauthData['business_id'];
            Cache::forget("mp_oauth_{$state}");

            // Exchange code for access token with PKCE
            $response = Http::asForm()->post('https://api.mercadopago.com/oauth/token', [
                'client_id' => config('services.mercadopago.app_id'),
                'client_secret' => config('services.mercadopago.app_secret'),
                'grant_type' => 'authorization_code',
                'code' => $code,
                'redirect_uri' => route('mercadopago.oauth.callback'),
                'code_verifier' => $codeVerifier,
            ]);

            if (!$response->successful()) {
                Log::error('MercadoPago OAuth token exchange failed', [
                    'status' => $response->status(),
                    'body' => $response->body()
                ]);
                return redirect('/business?mp_error=token_exchange_failed');
            }

            $data = $response->json();

            $business = Business::find($businessId);
            if (!$business) {
                Log::error('Business not found during OAuth callback', ['business_id' => $businessId]);
                return redirect('/business?mp_error=business_not_found');
            }

            // Calculate token expiration (MercadoPago tokens expire in 180 days)
            $expiresAt = now()->addSeconds($data['expires_in'] ?? 15552000);

            // Save OAuth credentials to business
            $business->update([
                'mp_access_token' => $data['access_token'],
                'mp_refresh_token' => $data['refresh_token'],
                'mp_user_id' => $data['user_id'],
                'mp_public_key' => $data['public_key'] ?? null,
                'mp_token_expires_at' => $expiresAt,
            ]);

            Log::info('MercadoPago OAuth successful', [
                'business_id' => $business->id,
                'mp_user_id' => $data['user_id']
            ]);

            return redirect('/business?mp_connected=success');

        } catch (\Exception $e) {
            Log::error('Error processing MercadoPago OAuth callback: ' . $e->getMessage(), [
                'trace' => $e->getTraceAsString()
            ]);
            return redirect('/business?mp_error=processing_failed');
        }
    }

    /**
     * Disconnect MercadoPago account
     */
    public function disconnect(Request $request)
    {
        try {
            $user = $request->user();
            $business = $user->person->business;

            if (!$business) {
                return response()->json([
                    'error' => 'No business found for this user'
                ], 404);
            }

            // Clear OAuth credentials
            $business->update([
                'mp_access_token' => null,
                'mp_refresh_token' => null,
                'mp_user_id' => null,
                'mp_public_key' => null,
                'mp_token_expires_at' => null,
            ]);

            Log::info('MercadoPago disconnected', ['business_id' => $business->id]);

            return response()->json([
                'message' => 'MercadoPago disconnected successfully'
            ]);

        } catch (\Exception $e) {
            Log::error('Error disconnecting MercadoPago: ' . $e->getMessage());
            return response()->json([
                'error' => 'Failed to disconnect MercadoPago'
            ], 500);
        }
    }

    /**
     * Get current MercadoPago connection status
     * Automatically refreshes token if it expires in less than 20 days
     */
    public function getStatus(Request $request)
    {
        try {
            $user = $request->user();
            $business = $user->person->business;

            if (!$business) {
                return response()->json([
                    'error' => 'No business found for this user'
                ], 404);
            }

            // Auto-refresh token if expires in less than 20 days
            if ($business->mp_token_expires_at &&
                $business->mp_refresh_token &&
                now()->addDays(20)->isAfter($business->mp_token_expires_at)) {

                Log::info('Auto-refreshing MercadoPago token (expires soon)', [
                    'business_id' => $business->id,
                    'current_expires_at' => $business->mp_token_expires_at->toDateTimeString()
                ]);

                $refreshed = self::refreshAccessToken($business);

                if ($refreshed) {
                    // Reload business to get updated token data
                    $business->refresh();
                }
            }

            // Check if business has credentials in DB
            $hasCredentials = !empty($business->mp_access_token) && !empty($business->mp_user_id);

            // LIVE VALIDATION: verify token against MercadoPago API.
            // null means the check was inconclusive (network error, timeout, MP 5xx) —
            // in that case we keep credentials and assume still connected.
            // Only false (HTTP 401/403) means the token is definitively invalid.
            $isConnected = false;
            if ($hasCredentials) {
                $validationResult = $this->mercadoPago->validateAccessToken($business->mp_access_token);

                if ($validationResult === true) {
                    $isConnected = true;
                } elseif ($validationResult === false) {
                    Log::warning('MercadoPago token definitively invalid — clearing credentials', [
                        'business_id' => $business->id,
                        'business_name' => $business->name,
                    ]);

                    $business->update([
                        'mp_access_token' => null,
                        'mp_refresh_token' => null,
                        'mp_user_id' => null,
                        'mp_token_expires_at' => null,
                    ]);

                    try {
                        $businessContact = $business->people()
                            ->whereHas('user')
                            ->with('user')
                            ->first();

                        if ($businessContact && $businessContact->user) {
                            \Mail::to($businessContact->user->email)->send(
                                new \App\Mail\MercadoPagoConnectionExpired($business, $business->name)
                            );
                            Log::info('MercadoPago expiration email sent on login', [
                                'business_id' => $business->id,
                                'email' => $businessContact->user->email,
                            ]);
                        }
                    } catch (\Exception $e) {
                        Log::error('Failed to send MercadoPago expiration email on login', [
                            'business_id' => $business->id,
                            'error' => $e->getMessage(),
                        ]);
                    }
                } else {
                    // null — couldn't verify, assume still connected
                    $isConnected = true;
                    Log::warning('MercadoPago token validation inconclusive — keeping credentials', [
                        'business_id' => $business->id,
                    ]);
                }
            }

            return response()->json([
                'connected' => $isConnected,
                'mp_user_id' => $isConnected ? $business->mp_user_id : null,
                'expires_at' => $isConnected ? $business->mp_token_expires_at : null,
            ]);

        } catch (\Exception $e) {
            Log::error('Error getting MercadoPago status: ' . $e->getMessage());
            return response()->json([
                'error' => 'Failed to get MercadoPago status'
            ], 500);
        }
    }

    /**
     * Refresh expired or expiring MercadoPago access token
     * Uses refresh_token to obtain new access_token from MercadoPago
     *
     * @param Business $business Business model to refresh token for
     * @return bool True if refresh successful, false otherwise
     */
    public static function refreshAccessToken(Business $business): bool
    {
        try {
            // Check if business has refresh token
            if (!$business->mp_refresh_token) {
                Log::warning('Cannot refresh MercadoPago token: no refresh_token found', [
                    'business_id' => $business->id
                ]);
                return false;
            }

            // Exchange refresh_token for new access_token
            $response = Http::asForm()->post('https://api.mercadopago.com/oauth/token', [
                'client_id' => config('services.mercadopago.app_id'),
                'client_secret' => config('services.mercadopago.app_secret'),
                'grant_type' => 'refresh_token',
                'refresh_token' => $business->mp_refresh_token,
            ]);

            if (!$response->successful()) {
                Log::error('MercadoPago token refresh failed', [
                    'business_id' => $business->id,
                    'status' => $response->status(),
                    'body' => $response->body()
                ]);
                return false;
            }

            $data = $response->json();

            // Calculate new token expiration
            $expiresAt = now()->addSeconds($data['expires_in'] ?? 15552000); // Default: 180 days

            // Update business with new credentials
            $business->update([
                'mp_access_token' => $data['access_token'],
                'mp_refresh_token' => $data['refresh_token'], // MercadoPago may provide new refresh_token
                'mp_token_expires_at' => $expiresAt,
            ]);

            Log::info('MercadoPago token refreshed successfully', [
                'business_id' => $business->id,
                'new_expires_at' => $expiresAt->toDateTimeString()
            ]);

            return true;

        } catch (\Exception $e) {
            Log::error('Error refreshing MercadoPago token: ' . $e->getMessage(), [
                'business_id' => $business->id,
                'trace' => $e->getTraceAsString()
            ]);
            return false;
        }
    }
}
