@component('mail::message')
# Nueva compra confirmada

Hola {{ $businessName }},

Se confirmó una compra de uno de tus productos.

**Producto:** {{ $product->name ?? 'Producto' }}
**Total pagado:** ${{ $invoice->total_price }}
**Comprador:** {{ $buyer->person->first_name ?? $buyer->username }} ({{ $buyer->email }})

## Codigo de referencia
Usa este codigo para validar la compra cuando el cliente se presente:

**{{ $referenceCode }}**

Gracias,  
{{ config('app.name') }}
@endcomponent
