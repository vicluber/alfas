@component('mail::message')
# ¡Hola!

Has sido invitado a crear un perfil de negocio en Alfas.

Por favor, haz clic en el siguiente botón para completar tu registro y configurar tu negocio.

@component('mail::button', ['url' => $url])
Aceptar Invitación
@endcomponent

Gracias,<br>
{{ config('app.name') }}
@endcomponent