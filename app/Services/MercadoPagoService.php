<?php

namespace App\Services;

use MercadoPago\Client\Preference\PreferenceClient;
use MercadoPago\Exceptions\MPApiException;
use MercadoPago\Exceptions\MPClientException;
use MercadoPago\MercadoPagoConfig;
use Illuminate\Support\Facades\Log;

class MercadoPagoService
{
    protected PreferenceClient $client;

    public function __construct()
    {
        $accessToken = config('services.mercadopago.access_token');
        if (!$accessToken) {
            throw new \RuntimeException('MercadoPago access token not configured');
        }
        MercadoPagoConfig::setAccessToken($accessToken);
        $this->client = new PreferenceClient();
    }

    public function createPreference($purchase, $product)
    {
        $request = [
            'items' => [
                [
                    'title' => $product->name,
                    'quantity' => $purchase->quantity,
                    'unit_price' => (float) $purchase->total_price,
                ],
            ],
            'external_reference' => (string) $purchase->id,
        ];

        try {
            return $this->client->create($request);
        } catch (MPApiException | MPClientException $e) {
            Log::error('MercadoPago preference error', ['exception' => $e]);
            return null;
        }
    }
}
