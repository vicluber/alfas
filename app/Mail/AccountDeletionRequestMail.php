<?php

namespace App\Mail;

use Illuminate\Bus\Queueable;
use Illuminate\Mail\Mailable;
use Illuminate\Mail\Mailables\Content;
use Illuminate\Mail\Mailables\Envelope;
use Illuminate\Queue\SerializesModels;

class AccountDeletionRequestMail extends Mailable
{
    use Queueable, SerializesModels;

    public array $emailData;

    public function __construct(array $emailData)
    {
        $this->emailData = $emailData;
    }

    public function envelope(): Envelope
    {
        return new Envelope(
            subject: 'Solicitud de Eliminación de Cuenta - ' . ($this->emailData['user_name'] ?? 'Usuario'),
        );
    }

    public function content(): Content
    {
        return new Content(
            markdown: 'emails.account_deletion_request',
            with: ['emailData' => $this->emailData],
        );
    }

    public function attachments(): array
    {
        return [];
    }
}
