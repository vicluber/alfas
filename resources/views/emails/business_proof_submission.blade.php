@component('mail::message')
# Nueva Recomendación de Cliente Recibida

Un usuario externo ha enviado una recomendación de cliente que podría recibir un plan gratuito.

## Detalles de la Solicitud

**Usuario Externo:**
- **Nombre:** {{ $emailData['external_user']->person->first_name ?? 'No especificado' }} {{ $emailData['external_user']->person->last_name ?? '' }}
- **Email:** {{ $emailData['external_user']->email }}
- **Módulo Alfa:** {{ $emailData['external_user']->alfaModule->name ?? 'No especificado' }}

**Cliente Recomendado:**
- **Email:** {{ $emailData['client_email'] }}

**Documento Comprobante:**
- **Archivo:** {{ $emailData['file']->file_name }}
- **Tipo:** {{ $emailData['file']->mime_type }}
- **Fecha de envío:** {{ now()->format('d/m/Y H:i') }}

## Acción Requerida

Revisa el documento adjunto y procede a asignar un plan gratuito al cliente si consideras que es un candidato valioso.

**El plan será para el módulo:** {{ $emailData['external_user']->alfaModule->name ?? 'No especificado' }}

@component('mail::button', ['url' => $emailData['download_url']])
Descargar Comprobante
@endcomponent

@component('mail::button', ['url' => $emailData['invite_client_url'], 'color' => 'success'])
Invitar Cliente a Plan Gratuito
@endcomponent

## Próximos Pasos

1. **Revisar** el documento comprobante
2. **Evaluar** si el cliente es candidato para plan gratuito
3. **Asignar** un plan gratuito al cliente si cumple los criterios
4. **Opcional:** Proporcionar feedback al usuario externo sobre el estado de su recomendación

---

*Este email fue generado automáticamente por el sistema de usuarios externos de Alfas.*

Saludos,<br>
{{ config('app.name') }}
@endcomponent