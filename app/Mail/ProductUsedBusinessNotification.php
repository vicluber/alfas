<?php

namespace App\Mail;

use App\Models\Purchase;
use App\Models\Product;
use App\Models\User;
use Illuminate\Bus\Queueable;
use Illuminate\Mail\Mailable;
use Illuminate\Queue\SerializesModels;

class ProductUsedBusinessNotification extends Mailable
{
    use Queueable, SerializesModels;

    public Purchase $purchase;
    public Product $product;
    public User $buyer;
    public string $businessName;
    public string $referenceCode;

    public function __construct(Purchase $purchase, Product $product, User $buyer, string $businessName, string $referenceCode)
    {
        $this->purchase = $purchase;
        $this->product = $product;
        $this->buyer = $buyer;
        $this->businessName = $businessName;
        $this->referenceCode = $referenceCode;
    }

    public function build()
    {
        return $this->subject('Compra reclamada correctamente - Alfas')
            ->markdown('emails.product_used_business');
    }
}
