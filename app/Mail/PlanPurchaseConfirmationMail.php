<?php

namespace App\Mail;

use App\Models\Plan;
use Illuminate\Bus\Queueable;
use Illuminate\Mail\Mailable;
use Illuminate\Queue\SerializesModels;

class PlanPurchaseConfirmationMail extends Mailable
{
    use Queueable, SerializesModels;

    public $plan;

    public function __construct(Plan $plan)
    {
        $this->plan = $plan;
    }

    public function build()
    {
        return $this->subject('Confirmación de Compra - Plan de ahorro infinito')
                    ->markdown('emails.plan_purchase_confirmation');
    }
}