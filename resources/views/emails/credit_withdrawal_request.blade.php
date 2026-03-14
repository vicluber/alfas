@component('mail::message')
# Solicitud de Retiro de Crédito

Un usuario ha solicitado retirar su crédito disponible.

## Datos del Usuario

- **ID:** {{ $emailData['user_id'] }}
- **Nombre:** {{ $emailData['user_name'] ?? 'No especificado' }}
- **Email:** {{ $emailData['user_email'] }}
- **Rol:** {{ $emailData['user_role'] }}

## Datos Personales

- **CUIT/CUIL:** {{ $emailData['tax_id'] ?? 'No especificado' }}
- **CBU/CVU:** {{ $emailData['cbu_cvu'] ?? 'No especificado' }}
- **Alias MP:** {{ $emailData['mp_alias'] ?? 'No especificado' }}
- **Provincia:** {{ $emailData['state'] ?? 'No especificado' }}
- **Ciudad:** {{ $emailData['city'] ?? 'No especificado' }}
- **Barrio:** {{ $emailData['neighborhood'] ?? 'No especificado' }}

## Información de Crédito

- **Crédito a retirar:** ${{ number_format($emailData['available_credit'], 2) }}
- **Fecha de solicitud:** {{ $emailData['request_date'] }}

## Acción Requerida

Por favor, procesa manualmente el retiro de crédito para este usuario.

---

*Este email fue generado automáticamente por el sistema de créditos de Alfas.*

Saludos,<br>
{{ config('app.name') }}
@endcomponent
