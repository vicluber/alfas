@component('mail::message')
# ¡Tu plan ya está activo!

Hola,

Tu **Plan de ahorro infinito** en {{ $plan->city->name ?? 'tu destino' }} acaba de activarse.

@component('mail::panel')
**Destino:** {{ $plan->city->name ?? 'Plan Global' }}
**Activo hasta:** {{ \Carbon\Carbon::parse($plan->ending_at)->format('d/m/Y H:i') }}
**Estado:** Activo
@endcomponent

## ¿Qué puedes hacer ahora?

- Acceder a descuentos exclusivos en productos locales
- Explorar el marketplace global de ofertas
- Disfrutar beneficios en negocios locales

@component('mail::button', ['url' => config('app.url') . '/client'])
Explorar Negocios
@endcomponent

¡Gracias por elegirnos y disfruta de tu Plan de ahorro infinito!

Saludos,<br>
{{ config('app.name') }}

@component('mail::subcopy')
Si tienes problemas para hacer clic en el botón, copia y pega la siguiente URL en tu navegador: {{ config('app.url') . '/client' }}
@endcomponent
@endcomponent
