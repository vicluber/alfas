@component('mail::message')
# Conexión de MercadoPago expirada

Hola {{ $businessName }},

Tu conexión con MercadoPago ha expirado o fue revocada. Esto significa que **no puedes recibir pagos** en este momento.

## ¿Qué significa esto?

- ❌ Los clientes no pueden comprar tus productos
- ❌ No puedes crear o editar productos
- ❌ Tu negocio no aparece en las búsquedas de clientes

## ¿Cómo solucionarlo?

Es muy sencillo, solo necesitas volver a conectar tu cuenta de MercadoPago:

1. **Inicia sesión** en tu cuenta de Alfas
2. **Ve a tu dashboard** de negocio
3. **Haz clic en "Conectar MercadoPago"**
4. **Autoriza la conexión** con tu cuenta de MercadoPago

El proceso toma menos de 2 minutos y tu negocio volverá a estar activo inmediatamente.

@component('mail::button', ['url' => config('app.url') . '/login'])
Reconectar ahora
@endcomponent

Si tienes problemas o preguntas, no dudes en contactarnos.

Gracias,
{{ config('app.name') }}
@endcomponent
