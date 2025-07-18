<?php

namespace App\Mail;

use App\Models\BusinessInvitation;
use Illuminate\Bus\Queueable;
use Illuminate\Mail\Mailable;
use Illuminate\Queue\SerializesModels;

class BusinessInvitationMail extends Mailable
{
    use Queueable, SerializesModels;

    public $invitation;
    public $url;

    public function __construct(BusinessInvitation $invitation)
    {
        $this->invitation = $invitation;
        $this->url = config('app.url') . '/register?invitation_token=' . $invitation->token;
    }

    public function build()
    {
        return $this->subject('Invitación para crear un Negocio en Alfas')
                    ->markdown('emails.business_invitation');
    }
}