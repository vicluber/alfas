<?php

namespace App\Mail;

use App\Models\Invoice;
use App\Models\Product;
use App\Models\Purchase;
use App\Models\User;
use Illuminate\Bus\Queueable;
use Illuminate\Mail\Mailable;
use Illuminate\Queue\SerializesModels;

class PurchaseBusinessNotification extends Mailable
{
    use Queueable, SerializesModels;

    public Purchase $purchase;
    public Product $product;
    public Invoice $invoice;
    public User $buyer;
    public string $businessName;
    public string $referenceCode;

    public function __construct(
        Purchase $purchase,
        Product $product,
        Invoice $invoice,
        User $buyer,
        string $businessName,
        string $referenceCode
    ) {
        $this->purchase = $purchase;
        $this->product = $product;
        $this->invoice = $invoice;
        $this->buyer = $buyer;
        $this->businessName = $businessName;
        $this->referenceCode = $referenceCode;
    }

    public function build()
    {
        return $this->subject('Nueva venta confirmada - Alfas')
            ->markdown('emails.purchase_business_notification');
    }
}
