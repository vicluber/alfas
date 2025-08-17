@component('mail::message')
# Invitación a Convenio de Alojamiento

Ha sido invitado a participar en un convenio de alojamiento con nuestra agencia.

Para aceptar el convenio y crear su cuenta, haga clic en el siguiente enlace:

@component('mail::button', ['url' => $url])
Aceptar Convenio
@endcomponent

Este enlace le permitirá:
- Crear su cuenta de usuario
- Registrar su alojamiento/negocio
- Aceptar el convenio con la agencia

Si no solicitó esta invitación, puede ignorar este correo.

Gracias,<br>
{{ config('app.name') }}
@endcomponent