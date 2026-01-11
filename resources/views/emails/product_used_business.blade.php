@component('mail::message')
# Compra reclamada correctamente

Hola {{ $businessName }},

¡Buenas noticias! Un cliente ha reclamado su compra en tu negocio.

**Producto:** {{ $product->name ?? 'Producto' }}
**Código de referencia:** {{ $referenceCode }}
**Cliente:** {{ $buyer->person->first_name ?? $buyer->username }} ({{ $buyer->email }})

## ¿Qué hacer ahora?

Por favor, procede a entregar el producto/servicio al cliente.

El cliente ya ha confirmado su presencia tocando el botón "Usar" en su app, por lo que puedes proceder con confianza a realizar la entrega.

¡Gracias por ser parte de Alfas!

Saludos,
{{ config('app.name') }}
@endcomponent
