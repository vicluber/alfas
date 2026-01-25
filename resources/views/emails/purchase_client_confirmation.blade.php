@component('mail::message')
# ¡Compra confirmada!

Hola {{ $purchase->user->person->first_name ?? $purchase->user->username }},

Tu compra fue procesada correctamente.

**Producto:** {{ $product->name ?? 'Producto' }}
**Total pagado:** ${{ $invoice->total_price }}
**Negocio:** {{ $businessName }}

## Código de referencia
Guarda este código para presentarlo en el negocio:

**{{ $referenceCode }}**

## ¿Cómo canjear tu compra?

1. **Dirígete al negocio** cuando quieras usar tu producto
2. **Abre tu app Alfas** y ve a la sección de productos del negocio
3. **Toca el botón "Usar"** en el producto que compraste
4. **Muestra tu pantalla** al personal del negocio para confirmar
5. **¡Disfruta tu compra!** El negocio te entregará tu producto/servicio

@component('mail::button', ['url' => $useUrl])
Usar producto
@endcomponent

Si tienes dudas, contáctanos y comparte este código de referencia.

Gracias,
{{ config('app.name') }}
@endcomponent
