@component('mail::message')
# ¡Tu transferencia ha sido realizada!

Hola {{ $emailData['user_name'] }},

Te informamos que la transferencia de tu crédito disponible ha sido procesada exitosamente.

## Detalles de la transferencia

- **Monto transferido:** ${{ number_format($emailData['amount'], 2) }}
- **Número de comprobante:** {{ $emailData['transfer_reference'] }}
- **Fecha:** {{ $emailData['transfer_date'] }}

Guardá este número de comprobante para cualquier consulta futura.

Si tenés alguna duda, no dudes en contactarnos.

Gracias,<br>
{{ config('app.name') }}
@endcomponent
