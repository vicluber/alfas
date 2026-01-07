@component('mail::message')
# ¡Compra confirmada!

Hola {{ $purchase->user->person->first_name ?? $purchase->user->username }},

Tu compra fue procesada correctamente.

**Producto:** {{ $product->name ?? 'Producto' }}
**Total pagado:** ${{ $invoice->total_price }}
**Negocio:** {{ $businessName }}

## Codigo de referencia
Presenta este codigo en el negocio para validar tu compra:

**{{ $referenceCode }}**

Si tienes dudas, contactanos y comparte este codigo de referencia.

Gracias,  
{{ config('app.name') }}
@endcomponent
