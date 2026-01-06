# MercadoPago OAuth Integration

Sistema de autenticación OAuth 2.0 que permite a los negocios conectar sus cuentas de MercadoPago con la plataforma.

---

## 🎯 Qué Es

OAuth es un protocolo que permite a la plataforma acceder a la API de MercadoPago **en nombre del negocio**, sin que el negocio tenga que compartir su contraseña.

**Resultado:** El negocio autoriza una vez, la plataforma guarda un `access_token` y puede hacer requests a MercadoPago como si fuera ese negocio.

---

## 📁 Archivos Involucrados

### Backend

**`app/Http/Controllers/BusinessMercadoPagoController.php`**
- `getAuthorizationUrl()` - Genera URL para que el usuario autorice
- `handleCallback()` - Recibe respuesta de MercadoPago y guarda tokens
- `getStatus()` - Verifica conexión y auto-refresca tokens
- `disconnect()` - Elimina tokens (desconecta)
- `refreshAccessToken()` - Renueva access_token cuando está por expirar

**`app/Models/Business.php`**
- Columnas: `mp_access_token`, `mp_refresh_token`, `mp_user_id`, `mp_public_key`, `mp_token_expires_at`
- `hasMercadoPagoConnected()` - Verifica si tiene token válido y no expirado
- `$casts['mp_token_expires_at']` - Convierte a Carbon datetime

**`routes/api.php`**
- `GET /business/mercadopago/auth-url` - Obtiene URL de autorización
- `GET /business/mercadopago/status` - Verifica estado
- `POST /business/mercadopago/disconnect` - Desconecta
- `GET /oauth/mercadopago/callback` - Callback público de MercadoPago

**`database/migrations/2026_01_06_000000_add_mercadopago_oauth_to_businesses_table.php`**
- Crea columnas OAuth en tabla `businesses`

### Frontend

**`resources/js/components/dashboards/business-components/ConnectMercadoPago.vue`**
- UI para conectar/desconectar
- Abre OAuth en nueva ventana
- Detecta callback success/error
- Muestra estado de conexión

**`resources/js/services/api.js`**
- `getMercadoPagoAuthUrl()` - GET /business/mercadopago/auth-url
- `getMercadoPagoStatus()` - GET /business/mercadopago/status
- `disconnectMercadoPago()` - POST /business/mercadopago/disconnect

**`resources/js/components/dashboards/Business.vue`**
- Incluye `<ConnectMercadoPago />` en el dashboard

---

## 🔄 Flujo OAuth Completo

### 1. Usuario Hace Click en "Conectar"

```
Frontend: ConnectMercadoPago.vue
  ↓
  connectMercadoPago() método
  ↓
  api.getMercadoPagoAuthUrl()
  ↓
Backend: getAuthorizationUrl()
```

### 2. Backend Genera URL con PKCE

```php
// Genera code_verifier random (64 chars)
$codeVerifier = bin2hex(random_bytes(32));

// Calcula code_challenge (SHA256 hash)
$codeChallenge = rtrim(strtr(base64_encode(hash('sha256', $codeVerifier, true)), '+/', '-_'), '=');

// Guarda en sesión
session([
    'oauth_business_id' => $business->id,
    'oauth_code_verifier' => $codeVerifier,
]);

// Construye URL
https://auth.mercadopago.com.ar/authorization?
  client_id=886404014457428
  response_type=code
  platform_id=mp
  redirect_uri=https://alphas.onrender.com/api/oauth/mercadopago/callback
  code_challenge=xxx
  code_challenge_method=S256
```

### 3. Usuario Autoriza en MercadoPago

```
Frontend abre URL en nueva ventana
  ↓
MercadoPago muestra pantalla de autorización
  ↓
Usuario hace click en "Autorizar"
  ↓
MercadoPago redirige a:
  https://alphas.onrender.com/api/oauth/mercadopago/callback?code=TG-xxxxx
```

### 4. Backend Intercambia Code por Tokens

```php
// Obtiene code_verifier de sesión
$codeVerifier = session('oauth_code_verifier');

// Llama a MercadoPago
POST https://api.mercadopago.com/oauth/token
{
  client_id: "886404014457428",
  client_secret: "xxx",
  grant_type: "authorization_code",
  code: "TG-xxxxx",
  redirect_uri: "https://alphas.onrender.com/api/oauth/mercadopago/callback",
  code_verifier: "xxx"  // ← PKCE verification
}

// MercadoPago responde
{
  access_token: "APP_USR-xxx",
  refresh_token: "TG-xxx",
  user_id: "123456789",
  public_key: "APP_USR-xxx",
  expires_in: 15552000  // 180 días en segundos
}
```

### 5. Backend Guarda Tokens en BD

```php
$business->update([
    'mp_access_token' => $data['access_token'],
    'mp_refresh_token' => $data['refresh_token'],
    'mp_user_id' => $data['user_id'],
    'mp_public_key' => $data['public_key'],
    'mp_token_expires_at' => now()->addSeconds(15552000),
]);

// Limpia sesión
session()->forget(['oauth_business_id', 'oauth_code_verifier']);

// Redirige al dashboard
return redirect('/business?mp_connected=success');
```

### 6. Frontend Muestra Éxito

```javascript
// Detecta query param
const route = useRoute();
if (route.query.mp_connected === 'success') {
  toast.add({
    severity: 'success',
    summary: 'MercadoPago conectado',
    detail: 'Tu cuenta fue vinculada exitosamente'
  });
}

// Recarga status
loadStatus(); // Ahora muestra "Conectado ✅"
```

---

## 🔐 PKCE (Proof Key for Code Exchange)

**Por qué se usa:**
MercadoPago lo **requiere** desde 2024 para prevenir ataques de interceptación del código OAuth.

**Cómo funciona:**

1. **Antes de la autorización:**
   - Genera `code_verifier` random (64 chars)
   - Calcula `code_challenge = SHA256(code_verifier)`
   - Envía `code_challenge` a MercadoPago

2. **Después de la autorización:**
   - MercadoPago devuelve `code`
   - Backend envía `code` + `code_verifier` original
   - MercadoPago verifica: `SHA256(code_verifier) == code_challenge`
   - Solo si coincide, devuelve tokens

**Beneficio:** Aunque alguien intercepte el `code`, no puede intercambiarlo por tokens sin el `code_verifier` original.

---

## 🔄 Renovación Automática de Tokens

**Problema:** Los `access_token` expiran en 180 días.

**Solución:** Auto-refresh cuando el usuario carga su dashboard.

### Flujo de Renovación

```
1. Usuario entra a /business
   ↓
2. ConnectMercadoPago.vue monta
   ↓
3. Llama loadStatus() → api.getMercadoPagoStatus()
   ↓
4. Backend: getStatus()
   - Verifica: ¿Expira en <20 días?
   ↓
5a. NO expira pronto → Retorna status normal
   ↓
5b. SÍ expira en <20 días:
   ↓
   refreshAccessToken(business)
   ↓
   POST https://api.mercadopago.com/oauth/token
   {
     client_id: "xxx",
     client_secret: "xxx",
     grant_type: "refresh_token",
     refresh_token: "TG-xxx"
   }
   ↓
   MercadoPago responde:
   {
     access_token: "APP_USR-nuevo",
     refresh_token: "TG-nuevo",
     expires_in: 15552000  // Otros 180 días
   }
   ↓
   Actualiza BD con nuevos tokens
   ↓
   Retorna status actualizado
   ↓
6. Frontend muestra "Conectado ✅" normalmente
   (Usuario no se entera que se renovó)
```

**Umbral:** 20 días antes de expiración (configurable en línea 202 de `BusinessMercadoPagoController.php`)

---

## 🔌 Desconectar MercadoPago

### Flujo

```
1. Usuario hace click en "Desconectar"
   ↓
2. Frontend muestra confirmDialog
   ↓
3. Usuario confirma
   ↓
4. api.disconnectMercadoPago()
   ↓
5. Backend: disconnect()
   ↓
   $business->update([
       'mp_access_token' => null,
       'mp_refresh_token' => null,
       'mp_user_id' => null,
       'mp_public_key' => null,
       'mp_token_expires_at' => null,
   ]);
   ↓
6. Frontend recarga status
   ↓
7. Muestra "MercadoPago no conectado"
```

**Nota:** Esto solo elimina los tokens de la BD local. **NO revoca** el acceso en MercadoPago. El usuario puede revocar desde su cuenta de MercadoPago si quiere.

---

## 📊 Estados de Conexión

| Estado | Condición | UI Muestra |
|--------|-----------|------------|
| **No conectado** | `mp_access_token` es null | Botón "Conectar con MercadoPago" |
| **Conectado válido** | Token existe y `now() < mp_token_expires_at` | "MercadoPago Conectado ✅" + user_id |
| **Expirado** | `now() > mp_token_expires_at` | "MercadoPago no conectado" |
| **Expirando pronto** | Expira en <20 días | Se auto-refresca al cargar dashboard |

**Método de verificación:**
```php
// app/Models/Business.php
public function hasMercadoPagoConnected(): bool
{
    if (empty($this->mp_access_token) || empty($this->mp_user_id)) {
        return false;
    }

    if ($this->mp_token_expires_at && now()->isAfter($this->mp_token_expires_at)) {
        return false;
    }

    return true;
}
```

---

## ⚙️ Configuración

**Variables de entorno (.env):**
```env
MERCADOPAGO_APP_ID=886404014457428
MERCADOPAGO_APP_SECRET=koRVm7XnLg04xKrWnqGqBVioBdCSIaS9
```

**Redirect URI en MercadoPago:**
- Ir a: https://www.mercadopago.com.ar/developers/panel/app
- Agregar: `https://alphas.onrender.com/api/oauth/mercadopago/callback`

**Migración:**
```bash
ddev exec php artisan migrate
```

---

## 🧪 Testing

**Verificar en BD:**
```bash
ddev exec php artisan tinker
>>> $b = \App\Models\Business::find(1);
>>> $b->hasMercadoPagoConnected();
=> true

>>> $b->mp_token_expires_at;
=> Illuminate\Support\Carbon @1752278951 {
     date: 2025-07-05 22:09:11.0 UTC (+00:00)
   }
```

**Logs importantes:**
```
[INFO] Auto-refreshing MercadoPago token (expires soon)
[INFO] MercadoPago token refreshed successfully
[INFO] MercadoPago OAuth successful
[ERROR] MercadoPago OAuth token exchange failed
[ERROR] MercadoPago token refresh failed
```

---

## 🚨 Casos de Error

### Error 1: "No code_verifier in session"
**Causa:** Sesión expiró entre autorización y callback
**Solución:** Usuario debe volver a conectar

### Error 2: "Token exchange failed - 400"
**Causa:** Redirect URI no coincide con el configurado en MercadoPago
**Solución:** Verificar redirect_uri en panel de MercadoPago

### Error 3: Token refresh failed
**Causa:** `refresh_token` inválido o expiró
**Solución:** Usuario debe reconectar OAuth manualmente

---

## 📝 Notas Técnicas

- **Tokens duran:** 180 días (definido por MercadoPago, no configurable)
- **Refresh token:** No expira (o expira mucho después)
- **PKCE:** Obligatorio desde 2024
- **Session storage:** Solo para `code_verifier` y `business_id` durante flujo OAuth
- **Auto-refresh:** Se ejecuta cada vez que el usuario carga su dashboard
- **Múltiples negocios:** Cada negocio tiene sus propios tokens independientes

---

**Implementado:** 2026-01-06
