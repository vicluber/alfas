<?php

namespace App\Services;

use MercadoPago\Client\Preference\PreferenceClient;
use MercadoPago\Client\Payment\PaymentClient;
use MercadoPago\Exceptions\MPApiException;
use MercadoPago\Exceptions\MPClientException;
use MercadoPago\MercadoPagoConfig;
use Illuminate\Support\Facades\Log;

class MercadoPagoService
{
    protected PreferenceClient $client;
    protected PaymentClient $payments;

    public function __construct()
    {
        $accessToken = config('services.mercadopago.access_token');
        if (!$accessToken) {
            throw new \RuntimeException('MercadoPago access token not configured');
        }
        MercadoPagoConfig::setAccessToken($accessToken);
        $this->client = new PreferenceClient();
        $this->payments = new PaymentClient();
    }

    /**
     * Create a payment preference
     *
     * @param array $data Payment data
     * @param mixed $product Product object
     * @param string|null $sellerAccessToken Optional seller's access token (for marketplace split)
     * @param float|null $marketplaceFee Optional platform commission (for marketplace)
     * @return object|null Preference object or null on error
     */
    public function createPreference(array $data, $product, ?string $sellerAccessToken = null, ?float $marketplaceFee = null)
    {
        if ($sellerAccessToken) {
            MercadoPagoConfig::setAccessToken($sellerAccessToken);
            $this->client = new PreferenceClient();
        }

        $callbackRoute = isset($data['plan_type']) ?
            route('mercadopago.plan.callback', absolute: true) :
            route('mercadopago.purchase.callback', absolute: true);

        if (!empty($data['business_id']) && !isset($data['plan_type'])) {
            $separator = str_contains($callbackRoute, '?') ? '&' : '?';
            $callbackRoute .= $separator . http_build_query([
                'business_id' => $data['business_id'],
            ]);
        }

        $request = [
            'items' => [
                [
                    'title' => $product->name,
                    'quantity' => $data['quantity'] ?? 1,
                    'unit_price' => (float) $data['total_price'],
                ],
            ],
            'external_reference' => json_encode($data),
            'back_urls' => [
                'success' => $callbackRoute,
                'failure' => $callbackRoute,
                'pending' => $callbackRoute,
            ],
            'auto_return' => 'approved',
        ];

        if ($marketplaceFee !== null && $marketplaceFee > 0) {
            $request['marketplace_fee'] = (float) $marketplaceFee;
        }

        Log::info('[MP] Creating preference', [
            'product' => $product->name,
            'price' => $data['total_price'],
            'plan_type' => $data['plan_type'] ?? null,
            'user_email' => $data['user_email'] ?? null,
            'marketplace_mode' => $sellerAccessToken ? true : false,
            'marketplace_fee' => $marketplaceFee,
            'callback_route' => $callbackRoute,
        ]);

        try {
            $preference = $this->client->create($request);

            Log::info('[MP] Preference created', [
                'preference_id' => $preference->id ?? null,
                'init_point' => $preference->init_point ?? null,
                'sandbox_init_point' => $preference->sandbox_init_point ?? null,
            ]);

            return $preference;
        } catch (MPApiException $e) {
            Log::error('[MP] API error creating preference', [
                'status_code' => $e->getStatusCode(),
                'message' => $e->getMessage(),
                'api_response' => $e->getApiResponse(),
            ]);
            return null;
        } catch (MPClientException $e) {
            Log::error('[MP] Client error creating preference', [
                'message' => $e->getMessage(),
            ]);
            return null;
        } catch (\Exception $e) {
            Log::error('[MP] Unexpected error creating preference', [
                'class' => get_class($e),
                'message' => $e->getMessage(),
            ]);
            return null;
        }
    }

    public function getPayment($id, ?string $accessToken = null)
    {
        if ($accessToken) {
            MercadoPagoConfig::setAccessToken($accessToken);
            $this->payments = new PaymentClient();
        }

        try {
            $payment = $this->payments->get((int) $id);

            Log::info('[MP] Payment fetched', [
                'payment_id' => $id,
                'status' => $payment->status ?? null,
                'status_detail' => $payment->status_detail ?? null,
                'payment_method' => $payment->payment_method_id ?? null,
                'amount' => $payment->transaction_amount ?? null,
            ]);

            return $payment;
        } catch (MPApiException $e) {
            Log::error('[MP] API error fetching payment', [
                'payment_id' => $id,
                'status_code' => $e->getStatusCode(),
                'message' => $e->getMessage(),
            ]);
            return null;
        } catch (MPClientException $e) {
            Log::error('[MP] Client error fetching payment', [
                'payment_id' => $id,
                'message' => $e->getMessage(),
            ]);
            return null;
        }
    }

    /**
     * Validate if an OAuth access token is still valid by making a live API call to MercadoLibre
     *
     * @param string $accessToken The OAuth access token to validate
     * @return bool True if token is valid, false if invalid/expired/revoked
     */
    /**
     * Validate a MercadoPago access token against the live API.
     *
     * Returns true (valid), false (definitively invalid — 401/403), or null (couldn't verify
     * due to network error, timeout, or unexpected MP API error). Callers must NOT clear
     * credentials on null — only on false.
     */
    public function validateAccessToken(string $accessToken): ?bool
    {
        try {
            $response = \Http::withHeaders([
                'Authorization' => 'Bearer ' . $accessToken,
            ])->timeout(5)->get('https://api.mercadolibre.com/users/me');

            if ($response->successful()) {
                Log::info('[MP] Token validation: valid', [
                    'user_id' => $response->json('id') ?? 'unknown',
                ]);
                return true;
            }

            if (in_array($response->status(), [401, 403])) {
                Log::warning('[MP] Token validation: definitively invalid', [
                    'status' => $response->status(),
                    'message' => $response->json('message') ?? $response->body(),
                ]);
                return false;
            }

            // Unexpected status (5xx, rate limit, etc.) — don't treat as invalid
            Log::warning('[MP] Token validation: inconclusive', [
                'status' => $response->status(),
                'message' => $response->json('message') ?? $response->body(),
            ]);
            return null;

        } catch (\Exception $e) {
            Log::error('[MP] Token validation: exception (network/timeout)', [
                'message' => $e->getMessage(),
            ]);
            return null;
        }
    }
}
