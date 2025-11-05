@component('mail::message')
# Invitación como Usuario Externo

¡Hola!

Has sido invitado a formar parte de Alfas como **Usuario Externo**. Como usuario externo, tu función será ayudarnos a expandir nuestra comunidad enviándonos documentos e información para invitar a otros usuarios a la plataforma.

**Tu módulo asignado:** {{ $invitation->alfaModule->name ?? 'Módulo no especificado' }}

Como usuario externo podrás:
- Enviar documentos y solicitudes para que invitemos usuarios con planes
- Colaborar en el crecimiento de la plataforma Alfas
- Ser parte de nuestro equipo de expansión

@component('mail::button', ['url' => $url])
Completar Registro
@endcomponent

Si no solicitaste esta invitación, puedes ignorar este correo.

¡Esperamos trabajar contigo!

Gracias,<br>
{{ config('app.name') }}
@endcomponent