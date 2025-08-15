<?php

namespace App\Mail;

use Illuminate\Bus\Queueable;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Mail\Mailable;
use Illuminate\Mail\Mailables\Content;
use Illuminate\Mail\Mailables\Envelope;
use Illuminate\Queue\SerializesModels;

use App\Models\Invitation;

class UserInvitationMail extends Mailable
{
    use Queueable, SerializesModels;

    public $invitation;
    public $url;

    public function __construct(Invitation $invitation, $businessId = null)
    {
        $this->invitation = $invitation;
        $path = match ($invitation->role) {
            'agency_user' => '/register-agency',
            'business_user' => '/register-business',
            default => '/register-invited',
        };
        
        $url = config('app.url') . $path . '?token=' . $invitation->token . '&email=' . urlencode($invitation->email);
        
        // Add business_id for host_user invitations
        if ($invitation->role === 'host_user' && $businessId) {
            $url .= '&business_id=' . $businessId;
        }
        
        $this->url = $url;
    }

    /**
     * Get the message envelope.
     */
    public function envelope(): Envelope
    {
        return new Envelope(
            subject: 'Invitación de Registro',
        );
    }

    /**
     * Get the message content definition.
     */
    public function content(): Content
    {
        return new Content(
            markdown: 'emails.user_invitation',
            with: [
                'url' => $this->url,
            ],
        );
    }

    /**
     * Get the attachments for the message.
     *
     * @return array<int, \Illuminate\Mail\Mailables\Attachment>
     */
    public function attachments(): array
    {
        return [];
    }
}
