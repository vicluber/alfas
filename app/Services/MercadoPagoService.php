<?php

namespace App\Services;

use MercadoPago\Client\Preference\PreferenceClient;
use MercadoPago\Client\Payment\PaymentClient;
use MercadoPago\Exceptions\MPApiException;
use MercadoPago\Exceptions\MPClientException;
use MercadoPago\MercadoPagoConfig;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Str;

class MercadoPagoService
{
    protected PreferenceClient $client;
    protected PaymentClient $payments;

    public function __construct()
    {
        $accessToken = config('services.mercadopago.access_token');
        if (!$accessToken && !$this->shouldBypassPayments()) {
            throw new \RuntimeException('MercadoPago access token not configured');
        }
        if ($accessToken) {
            MercadoPagoConfig::setAccessToken($accessToken);
            $this->client = new PreferenceClient();
            $this->payments = new PaymentClient();
        } else {
            $this->client = new PreferenceClient();
            $this->payments = new PaymentClient();
        }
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
        if ($this->shouldBypassPayments()) {
            return $this->createBypassPreference($data);
        }

        // DEBUG: Log input parameters
        Log::info('DEBUG: MercadoPagoService::createPreference called', [
            'product_name' => $product->name,
            'quantity' => $data['quantity'] ?? 1,
            'total_price' => $data['total_price'] ?? null,
            'has_seller_token' => $sellerAccessToken ? true : false,
            'marketplace_fee' => $marketplaceFee,
        ]);

        // If seller token provided, use marketplace mode
        if ($sellerAccessToken) {
            Log::info('DEBUG: Using seller access token (marketplace mode)');
            MercadoPagoConfig::setAccessToken($sellerAccessToken);
            $this->client = new PreferenceClient();
        }
        // Determine callback route based on data type
        $callbackRoute = isset($data['plan_type']) ?
            route('mercadopago.plan.callback', absolute: true) :
            route('mercadopago.purchase.callback', absolute: true);

        if (!empty($data['business_id']) && !isset($data['plan_type'])) {
            $separator = str_contains($callbackRoute, '?') ? '&' : '?';
            $callbackRoute .= $separator . http_build_query([
                'business_id' => $data['business_id'],
            ]);
        }

        Log::info('DEBUG: Callback route', ['callback_route' => $callbackRoute]);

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

        // Add marketplace fee if provided (marketplace split payment)
        if ($marketplaceFee !== null && $marketplaceFee > 0) {
            $request['marketplace_fee'] = (float) $marketplaceFee;
            Log::info('DEBUG: Adding marketplace_fee to request', ['fee' => $marketplaceFee]);
        }

        // DEBUG: Log complete request payload
        Log::info('DEBUG: MercadoPago preference request payload', [
            'request' => $request,
        ]);

        try {
            $preference = $this->client->create($request);
            Log::info('DEBUG: MercadoPago preference created', [
                'preference_id' => $preference->id ?? null,
                'init_point' => $preference->init_point ?? null,
                'sandbox_init_point' => $preference->sandbox_init_point ?? null,
                'processing_modes' => $preference->processing_modes ?? null,
                'collector_id' => $preference->collector_id ?? null,
                'marketplace' => $preference->marketplace ?? null,
                'operation_type' => $preference->operation_type ?? null,
                'full_response' => (array) $preference,
            ]);
            return $preference;
        } catch (MPApiException $e) {
            Log::error('DEBUG: MercadoPago API Exception', [
                'message' => $e->getMessage(),
                'status_code' => $e->getStatusCode(),
                'api_response' => $e->getApiResponse(),
                'trace' => $e->getTraceAsString(),
            ]);
            return null;
        } catch (MPClientException $e) {
            Log::error('DEBUG: MercadoPago Client Exception', [
                'message' => $e->getMessage(),
                'trace' => $e->getTraceAsString(),
            ]);
            return null;
        } catch (\Exception $e) {
            Log::error('DEBUG: Generic Exception in createPreference', [
                'message' => $e->getMessage(),
                'class' => get_class($e),
                'trace' => $e->getTraceAsString(),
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

        if ($this->shouldBypassPayments() && $this->isBypassPaymentId($id)) {
            $cachedPayment = cache()->get($this->bypassCacheKey((string) $id));

            if (!$cachedPayment) {
                return null;
            }

            return (object) [
                'id' => (string) $id,
                'status' => 'approved',
                'status_detail' => 'dev_bypass',
                'payment_type_id' => 'dev_bypass',
                'payment_method_id' => 'dev_bypass',
                'order' => (object) ['id' => $cachedPayment['preference_id'] ?? null],
                'external_reference' => $cachedPayment['external_reference'] ?? null,
            ];
        }

        try {
            return $this->payments->get((int) $id);
        } catch (MPApiException | MPClientException $e) {
            Log::error('MercadoPago get payment error', ['exception' => $e]);
            return null;
        }
    }

    /**
     * Validate if an OAuth access token is still valid by making a live API call to MercadoLibre
     *
     * @param string $accessToken The OAuth access token to validate
     * @return bool True if token is valid, false if invalid/expired/revoked
     */
    public function validateAccessToken(string $accessToken): bool
    {
        // Skip live validation in local environment (allows testing with fake tokens)
        if (app()->environment('local')) {
            return true;
        }

        try {
            // Make a lightweight API call to MercadoLibre's /users/me endpoint
            // MercadoPago uses MercadoLibre's OAuth system
            $response = \Http::withHeaders([
                'Authorization' => 'Bearer ' . $accessToken,
            ])->timeout(5)->get('https://api.mercadolibre.com/users/me');

            // If status is 200, token is valid
            if ($response->successful()) {
                Log::info('MercadoPago token validation: VALID', [
                    'user_id' => $response->json('id') ?? 'unknown',
                ]);
                return true;
            }

            // Any other status (401, 403, etc.) means token is invalid
            Log::warning('MercadoPago token validation: INVALID', [
                'status' => $response->status(),
                'message' => $response->json('message') ?? $response->body(),
            ]);
            return false;

        } catch (\Exception $e) {
            Log::error('MercadoPago token validation: EXCEPTION', [
                'message' => $e->getMessage(),
            ]);
            return false;
        }
    }

    private function shouldBypassPayments(): bool
    {
        return app()->environment('local') && (bool) config('services.mercadopago.bypass_payments');
    }

    private function createBypassPreference(array $data): object
    {
        $paymentId = 'dev_pay_' . Str::uuid()->toString();
        $preferenceId = 'dev_pref_' . Str::uuid()->toString();

        $callbackRoute = isset($data['plan_type']) ?
            route('mercadopago.plan.callback', absolute: true) :
            route('mercadopago.purchase.callback', absolute: true);

        $paymentUrl = $callbackRoute . '?payment_id=' . $paymentId;

        cache()->put($this->bypassCacheKey($paymentId), [
            'external_reference' => json_encode($data),
            'preference_id' => $preferenceId,
        ], now()->addMinutes(30));

        Log::info('DEBUG: MercadoPago bypass preference created', [
            'payment_id' => $paymentId,
            'preference_id' => $preferenceId,
            'callback' => $callbackRoute,
        ]);

        return (object) [
            'id' => $preferenceId,
            'init_point' => $paymentUrl,
            'sandbox_init_point' => $paymentUrl,
        ];
    }

    private function isBypassPaymentId($id): bool
    {
        return is_string($id) && str_starts_with($id, 'dev_pay_');
    }

    private function bypassCacheKey(string $paymentId): string
    {
        return 'mercadopago.dev_payment.' . $paymentId;
    }
}
