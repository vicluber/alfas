@component('mail::message')
# Solicitud de Retiro de Crédito

Un usuario ha solicitado retirar su crédito disponible.

## Detalles del Usuario

**Información del Usuario:**
- **ID de Usuario:** {{ $emailData['user_id'] }}
- **Nombre:** {{ $emailData['user_name'] ?? 'No especificado' }}
- **Email:** {{ $emailData['user_email'] }}
- **Rol:** {{ $emailData['user_role'] }}

**Información de Crédito:**
- **Crédito Disponible:** ${{ number_format($emailData['available_credit'], 2) }}
- **Fecha de Solicitud:** {{ $emailData['request_date'] }}

## Acción Requerida

Por favor, procesa manualmente el retiro de crédito para este usuario. Contacta al usuario para coordinar el método de transferencia.

---

*Este email fue generado automáticamente por el sistema de créditos de Alfas.*

Saludos,<br>
{{ config('app.name') }}
@endcomponent
