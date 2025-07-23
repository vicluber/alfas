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

    public function createPreference(array $data, $product)
    {
        $request = [
            'items' => [
                [
                    'title' => $product->name,
                    'quantity' => $data['quantity'],
                    'unit_price' => (float) $data['total_price'],
                ],
            ],
            'external_reference' => json_encode($data),
            'back_urls' => [
                'success' => route('mercadopago.callback', absolute: false),
            ],
            'auto_return' => 'approved',
        ];

        try {
            return $this->client->create($request);
        } catch (MPApiException | MPClientException $e) {
            Log::error('MercadoPago preference error', ['exception' => $e]);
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
