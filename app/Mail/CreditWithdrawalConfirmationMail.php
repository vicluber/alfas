<?php

namespace App\Mail;

use Illuminate\Bus\Queueable;
use Illuminate\Mail\Mailable;
use Illuminate\Mail\Mailables\Content;
use Illuminate\Mail\Mailables\Envelope;
use Illuminate\Queue\SerializesModels;

class CreditWithdrawalConfirmationMail extends Mailable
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
            subject: 'Solicitud de Retiro de Crédito Recibida',
        );
    }

    public function content(): Content
    {
        return new Content(
            markdown: 'emails.credit_withdrawal_confirmation',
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
