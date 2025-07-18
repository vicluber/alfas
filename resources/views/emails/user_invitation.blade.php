@component('mail::message')
# Invitación

Has sido invitado a registrarte en la plataforma. Para continuar completa el siguiente formulario:

@component('mail::button', ['url' => $url])
Completar Registro
@endcomponent

Si no solicitaste esta invitación, puedes ignorar este correo.

Gracias,
{{ config('app.name') }}
@endcomponent
