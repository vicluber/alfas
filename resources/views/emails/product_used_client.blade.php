@component('mail::message')
# ¡Disfruta tu compra!

Hola {{ $purchase->user->person->first_name ?? $purchase->user->username }},

Has activado exitosamente tu producto en **{{ $businessName }}**.

**Producto:** {{ $product->name ?? 'Producto' }}
**Negocio:** {{ $businessName }}

El personal del negocio ya ha sido notificado y procederá a entregarte tu producto/servicio.

¡Esperamos que disfrutes mucho tu compra!

Si tienes algún problema, no dudes en contactarnos.

Gracias por usar Alfas,
{{ config('app.name') }}
@endcomponent
