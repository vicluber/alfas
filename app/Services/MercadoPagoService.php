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

    public function getPayment($id)
    {
        try {
            return $this->payments->get((int) $id);
        } catch (MPApiException | MPClientException $e) {
            Log::error('MercadoPago get payment error', ['exception' => $e]);
            return null;
        }
    }
}
