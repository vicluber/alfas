<?php

namespace App\Mail;

use App\Models\Invoice;
use App\Models\Product;
use App\Models\Purchase;
use Illuminate\Bus\Queueable;
use Illuminate\Mail\Mailable;
use Illuminate\Queue\SerializesModels;

class PurchaseClientConfirmation extends Mailable
{
    use Queueable, SerializesModels;

    public Purchase $purchase;
    public Product $product;
    public Invoice $invoice;
    public string $businessName;
    public string $referenceCode;
    public ?string $businessAddress;

    public function __construct(Purchase $purchase, Product $product, Invoice $invoice, string $businessName, string $referenceCode, ?string $businessAddress = null)
    {
        $this->purchase = $purchase;
        $this->product = $product;
        $this->invoice = $invoice;
        $this->businessName = $businessName;
        $this->referenceCode = $referenceCode;
        $this->businessAddress = $businessAddress;
    }

    public function build()
    {
        return $this->subject('Confirmación de compra - Alfas')
            ->markdown('emails.purchase_client_confirmation');
    }
}
