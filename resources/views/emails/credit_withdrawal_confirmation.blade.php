@component('mail::message')
# Solicitud de Retiro Recibida

Hola {{ $emailData['user_name'] }},

Hemos recibido tu solicitud de retiro de crédito. Nuestro equipo la revisará y procesará a la brevedad.

## Resumen de tu solicitud

- **Monto solicitado:** ${{ number_format($emailData['available_credit'], 2) }}
- **Fecha de solicitud:** {{ $emailData['request_date'] }}

Una vez procesado, recibirás la transferencia en el CBU/CVU o alias de MercadoPago que tenés registrado en tu cuenta.

Si tenés alguna consulta, no dudes en contactarnos.

Gracias,<br>
{{ config('app.name') }}
@endcomponent
