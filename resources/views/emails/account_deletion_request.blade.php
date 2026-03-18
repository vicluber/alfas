@component('mail::message')
# Solicitud de Eliminación de Cuenta

Un usuario ha solicitado la eliminación de su cuenta.

## Datos del Usuario

- **ID:** {{ $emailData['user_id'] }}
- **Nombre:** {{ $emailData['user_name'] ?? 'No especificado' }}
- **Email:** {{ $emailData['user_email'] }}
- **Rol:** {{ $emailData['user_role'] }}
- **Fecha de solicitud:** {{ $emailData['request_date'] }}

## Acción Requerida

Por favor, procesa la eliminación de los datos de este usuario dentro de los próximos 30 días y notificá al usuario cuando se complete.

---

*Este email fue generado automáticamente por el sistema de Alfas.*

Saludos,<br>
{{ config('app.name') }}
@endcomponent
