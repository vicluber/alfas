<?php

namespace App\Mail;

use App\Models\Agreement;
use Illuminate\Bus\Queueable;
use Illuminate\Mail\Mailable;
use Illuminate\Queue\SerializesModels;

class AgreementInvitationMail extends Mailable
{
    use Queueable, SerializesModels;

    public $agreement;
    public $url;

    public function __construct(Agreement $agreement)
    {
        $this->agreement = $agreement;
        $this->url = config('app.url') . '/agreement-invitation?token=' . $agreement->token . '&email=' . urlencode($agreement->host_email);
    }

    public function build()
    {
        return $this->subject('Invitación a Convenio de Alojamiento')
                    ->markdown('emails.agreement_invitation', [
                        'url' => $this->url,
                        'agreement' => $this->agreement
                    ]);
    }
}
