@component('mail::message')
# ¡Compra Exitosa! 🎉

Hola,

Tu pago ha sido procesado exitosamente y tu **Plan de ahorro infinito** ya está activo.

## Detalles de tu plan

@component('mail::panel')
**Destino:** {{ $plan->city->name ?? 'Plan Global' }}  
**Fecha de inicio:** {{ \Carbon\Carbon::parse($plan->starting_at)->format('d/m/Y H:i') }}  
**Fecha de fin:** {{ \Carbon\Carbon::parse($plan->ending_at)->format('d/m/Y H:i') }}  
**Estado:** Activo ✅  
**Precio pagado:** ${{ $plan->invoice->total_price ?? 'N/A' }}
@endcomponent

## ¿Qué puedes hacer ahora?

✨ **Acceder a descuentos exclusivos** en productos locales  
🌍 **Explorar el marketplace global** de ofertas  
💰 **Revender descuentos** no utilizados  
🎯 **Disfrutar beneficios** en múltiples destinos

@component('mail::button', ['url' => config('app.url') . '/external/user-settings'])
Ver Estado del Plan
@endcomponent

## Importante

- Tu plan estará activo desde el {{ \Carbon\Carbon::parse($plan->starting_at)->format('d/m/Y H:i') }} hasta el {{ \Carbon\Carbon::parse($plan->ending_at)->format('d/m/Y H:i') }}
- Puedes consultar el estado de tu plan en cualquier momento desde tu perfil
- Si tienes alguna pregunta, no dudes en contactarnos

¡Gracias por elegirnos y disfruta de tu Plan de ahorro infinito!

Saludos,<br>
{{ config('app.name') }}

@component('mail::subcopy')
Si tienes problemas para hacer clic en el botón "Ver Estado del Plan", copia y pega la siguiente URL en tu navegador: {{ config('app.url') . '/external/user-settings' }}
@endcomponent
@endcomponent
