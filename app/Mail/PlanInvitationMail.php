<?php

namespace App\Mail;

use App\Models\Plan;
use Illuminate\Bus\Queueable;
use Illuminate\Mail\Mailable;
use Illuminate\Queue\SerializesModels;

class PlanInvitationMail extends Mailable
{
    use Queueable, SerializesModels;

    public $plan;
    public $url;

    public function __construct(Plan $plan)
    {
        $this->plan = $plan;
        $this->url = config('app.frontend_url') . '/plan-invitation?token=' . $plan->token . '&email=' . urlencode($plan->user_email);
    }

    public function build()
    {
        return $this->subject('Invitación al Plan')
                    ->markdown('emails.plan_invitation', [
                        'url' => $this->url,
                    ]);
    }
}
