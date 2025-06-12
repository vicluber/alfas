@component('mail::message')
# Invitación al Plan

Has sido invitado a un plan. Para aceptar la invitación y completar tus datos, haz clic en el siguiente enlace:

@component('mail::button', ['url' => $url])
Aceptar Invitación
@endcomponent

Si no solicitaste esta invitación, puedes ignorar este correo.

Gracias,
{{ config('app.name') }}
@endcomponent
