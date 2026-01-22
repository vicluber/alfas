<?php

namespace App\Mail;

use App\Models\Business;
use Illuminate\Bus\Queueable;
use Illuminate\Mail\Mailable;
use Illuminate\Queue\SerializesModels;

class MercadoPagoConnectionExpired extends Mailable
{
    use Queueable, SerializesModels;

    public Business $business;
    public string $businessName;

    public function __construct(Business $business, string $businessName)
    {
        $this->business = $business;
        $this->businessName = $businessName;
    }

    public function build()
    {
        return $this->subject('Conexión de MercadoPago expirada - Acción requerida')
            ->markdown('emails.mercadopago_connection_expired');
    }
}
