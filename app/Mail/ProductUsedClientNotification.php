<?php

namespace App\Mail;

use App\Models\Purchase;
use App\Models\Product;
use Illuminate\Bus\Queueable;
use Illuminate\Mail\Mailable;
use Illuminate\Queue\SerializesModels;

class ProductUsedClientNotification extends Mailable
{
    use Queueable, SerializesModels;

    public Purchase $purchase;
    public Product $product;
    public string $businessName;

    public function __construct(Purchase $purchase, Product $product, string $businessName)
    {
        $this->purchase = $purchase;
        $this->product = $product;
        $this->businessName = $businessName;
    }

    public function build()
    {
        return $this->subject('¡Disfruta tu compra! - Alfas')
            ->markdown('emails.product_used_client');
    }
}
