<?php

namespace App\Mail;

use App\Models\Plan;
use Illuminate\Bus\Queueable;
use Illuminate\Mail\Mailable;
use Illuminate\Queue\SerializesModels;

class PlanStartedMail extends Mailable
{
    use Queueable, SerializesModels;

    public $plan;

    public function __construct(Plan $plan)
    {
        $this->plan = $plan;
    }

    public function build()
    {
        return $this->subject('¡Tu Plan de ahorro infinito ya está activo!')
                    ->markdown('emails.plan_started');
    }
}
