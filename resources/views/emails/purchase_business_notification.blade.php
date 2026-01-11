@component('mail::message')
# Nueva compra confirmada

Hola {{ $businessName }},

¡Felicitaciones! Se confirmó una compra de uno de tus productos.

**Producto:** {{ $product->name ?? 'Producto' }}
**Total pagado:** ${{ $invoice->total_price }}
**Comprador:** {{ $buyer->person->first_name ?? $buyer->username }} ({{ $buyer->email }})

## Código de referencia
Usa este código para validar la compra cuando el cliente se presente:

**{{ $referenceCode }}**

## ¿Qué va a pasar ahora?

1. **El cliente te visitará** cuando decida usar su producto
2. **El cliente tocará "Usar"** en su app Alfas para activar el código
3. **Recibirás una notificación** por email confirmando que el producto fue reclamado
4. **Entregas el producto/servicio** al cliente después de verificar el código
5. **La transacción se completa** y el pago se procesa según tu acuerdo

El dinero de esta venta ya está asegurado y se te transferirá según los términos acordados.

Gracias,
{{ config('app.name') }}
@endcomponent
