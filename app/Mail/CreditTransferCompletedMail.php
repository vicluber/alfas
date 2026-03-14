<?php

namespace App\Mail;

use Illuminate\Bus\Queueable;
use Illuminate\Mail\Mailable;
use Illuminate\Mail\Mailables\Content;
use Illuminate\Mail\Mailables\Envelope;
use Illuminate\Queue\SerializesModels;

class CreditTransferCompletedMail extends Mailable
{
    use Queueable, SerializesModels;

    public $emailData;

    public function __construct(array $emailData)
    {
        $this->emailData = $emailData;
    }

    public function envelope(): Envelope
    {
        return new Envelope(
            subject: 'Tu transferencia de crédito ha sido realizada',
        );
    }

    public function content(): Content
    {
        return new Content(
            markdown: 'emails.credit_transfer_completed',
            with: [
                'emailData' => $this->emailData,
            ],
        );
    }

    public function attachments(): array
    {
        return [];
    }
}
