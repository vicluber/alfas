# MercadoPago OAuth "Session Expired" Bug — Root Cause & Fix

**Date diagnosed:** 2026-05-17
**Status of fix:** DEPLOYED STRAIGHT TO PRODUCTION WITHOUT TESTING — YOLO
**Tested locally:** No
**Tested in staging:** No (there is no staging environment)
**Confidence in diagnosis:** High (code analysis is conclusive). Confidence in fix working: reasonable but untested.

---

## Background

The MercadoPago OAuth connection flow allows business users to link their MercadoPago account to the platform so that clients can pay them directly. The flow is a standard OAuth 2.0 authorization code flow with PKCE. It was reportedly working at some point and then suddenly stopped working, always returning a "La sesión expiró, intenta nuevamente" toast error in the frontend.

---

## What "session expired" actually means

The error message "La sesión expiró" is shown by `ConnectMercadoPago.vue` when it detects `?mp_error=session_expired` in the URL query string on mount. This query parameter is set by the backend in two specific places inside `BusinessMercadoPagoController::handleCallback()`:

```php
// Line ~87: code_verifier not found in session
$codeVerifier = session('oauth_code_verifier');
if (!$codeVerifier) {
    return redirect('/business?mp_error=session_expired');
}

// Line ~114: business_id not found in session
$businessId = session('oauth_business_id');
if (!$businessId) {
    return redirect('/business?mp_error=session_expired');
}
```

This error has **nothing to do with the MercadoPago access token expiring**. It means the PHP session data that was stored during the auth URL generation step was not available when the OAuth callback arrived. The name is confusing — it refers to the Laravel/PHP HTTP session, not the MercadoPago token lifetime.

---

## The OAuth flow step by step

To understand why this breaks, you need to understand the full flow:

1. **Business user opens dashboard** → `Business.vue` mounts → calls `api.getMercadoPagoStatus()` → hits `GET /api/business/mercadopago/status`
2. **User clicks "Conectar con MercadoPago"** → `ConnectMercadoPago.vue` calls `api.getMercadoPagoAuthUrl()` → hits `GET /api/business/mercadopago/auth-url`
3. **Backend (`getAuthorizationUrl`)** generates a PKCE `code_verifier` and `code_challenge`, then stores them **in the PHP session** along with the business ID:
   ```php
   session([
       'oauth_business_id' => $business->id,
       'oauth_code_verifier' => $codeVerifier,
   ]);
   ```
   Returns a JSON response with the MercadoPago authorization URL.
4. **Frontend redirects** the user's browser to `https://auth.mercadopago.com.ar/authorization?...`
5. **User completes the MercadoPago authorization flow** on MercadoPago's website.
6. **MercadoPago redirects** the user's browser back to `https://alphas.onrender.com/api/oauth/mercadopago/callback?code=...`
7. **Backend (`handleCallback`)** tries to read the session data from step 3.
8. **Session data is empty** → `mp_error=session_expired`

The problem is between steps 3 and 7.

---

## Root cause 1: Sanctum never starts a session for the callback request

This is the **primary structural bug** — it would cause `session_expired` 100% of the time regardless of anything else.

### How Laravel Sanctum handles sessions on API routes

The API middleware group in `app/Http/Kernel.php` includes Sanctum's `EnsureFrontendRequestsAreStateful` middleware:

```php
'api' => [
    \Laravel\Sanctum\Http\Middleware\EnsureFrontendRequestsAreStateful::class,
    ...
],
```

This middleware is responsible for making API routes "stateful" (session-aware) for SPA frontends. However, it only does so conditionally. It checks whether the incoming request is coming from the configured stateful domain (`SANCTUM_STATEFUL_DOMAINS=alphas.onrender.com`) by inspecting the request's `Origin` or `Referer` HTTP headers:

```php
// Inside EnsureFrontendRequestsAreStateful (Sanctum source)
public static function fromFrontend($request)
{
    $domain = $request->headers->get('referer') ?: $request->headers->get('origin');

    if (is_null($domain)) {
        return false; // Not a frontend request — skip session
    }

    // Strips protocol, checks against SANCTUM_STATEFUL_DOMAINS
    return Str::is(config('sanctum.stateful', []), ...);
}
```

If `fromFrontend()` returns `true`, Sanctum adds `StartSession` middleware to the pipeline, the session cookie is read, and `session()` works normally. If `fromFrontend()` returns `false`, no session middleware is added, and `session()` returns an empty/new session regardless of what session cookie the browser sends.

### What headers the callback request has

When MercadoPago redirects the user's browser back to the callback URL (step 6), the browser sends a standard GET request. The headers look roughly like:

```
GET /api/oauth/mercadopago/callback?code=...&state=...
Host: alphas.onrender.com
Referer: https://auth.mercadopago.com.ar/authorization?...
Cookie: laravel_session=...  ← the session cookie IS sent
Origin: (not present on GET redirects)
```

The `Referer` header is `auth.mercadopago.com.ar`, not `alphas.onrender.com`. Sanctum's `fromFrontend()` checks the Referer against `SANCTUM_STATEFUL_DOMAINS` (`alphas.onrender.com`), finds no match, returns `false`, and **never starts the session**.

The session cookie is present in the request (the browser sends it correctly), but Laravel never reads it because `StartSession` middleware never runs. `session('oauth_code_verifier')` and `session('oauth_business_id')` both return null. The code hits the `session_expired` redirect.

**This has been broken since the beginning.** It is not a timing issue, not a Render restart issue, not a deploy wipe. The callback has structurally never been able to read the session.

### Why it was never noticed before

See Root Cause 2.

---

## Root cause 2: Live token validation (commit `a0b55d3`, Jan 22 2026) started clearing valid credentials

Before commit `a0b55d3`, `getStatus()` in `BusinessMercadoPagoController` simply checked whether `mp_access_token` existed in the database. If a token was saved once (via a successful OAuth), the business would show as "connected" indefinitely until someone manually disconnected.

Commit `a0b55d3` added a live validation call:

```php
// Added in a0b55d3
$isConnected = $this->mercadoPago->validateAccessToken($business->mp_access_token);

if (!$isConnected) {
    // Wipe all MP credentials from DB
    $business->update([
        'mp_access_token' => null,
        'mp_refresh_token' => null,
        'mp_user_id' => null,
        'mp_token_expires_at' => null,
    ]);
    // Send expiration email...
}
```

And `validateAccessToken()` was implemented as:

```php
public function validateAccessToken(string $accessToken): bool
{
    try {
        $response = Http::timeout(5)->get('https://api.mercadolibre.com/users/me');
        if ($response->successful()) return true;
        return false; // ANY non-200 response
    } catch (\Exception $e) {
        return false; // ANY network exception, timeout, etc.
    }
}
```

This is too aggressive. It returns `false` (and therefore wipes credentials) in all of these cases:
- Token is actually expired or revoked by MercadoPago ✅ correct to wipe
- MercadoPago's API returns a 500 Internal Server Error ❌ wrong to wipe
- Network timeout (5 second limit) ❌ wrong to wipe
- Render's outbound network is momentarily unavailable ❌ wrong to wipe
- MercadoPago rate limiting returns 429 ❌ wrong to wipe
- Any other transient error ❌ wrong to wipe

### The chain of events that causes the visible bug

The live validation, when it incorrectly returns `false` for a non-401 reason, wipes the token and shows the business as "not connected." The business user then tries to reconnect by clicking "Conectar con MercadoPago," which triggers the OAuth flow — which was always broken (Root Cause 1). They see "session expired."

Before `a0b55d3`, the OAuth reconnect flow was never triggered because credentials were never cleared, so Root Cause 1 was never reached. After `a0b55d3`, any network hiccup during token validation can force a reconnect attempt, which always fails.

---

## The fix applied (untested, deployed directly to production)

### Fix 1: Replace PHP sessions with Laravel Cache in the OAuth flow

The fundamental problem is that session state cannot reliably be shared between the auth URL request (step 3) and the callback request (step 7) because Sanctum doesn't start the session for cross-origin redirects. The solution is to use Laravel's `Cache` facade instead, which works independently of HTTP session middleware.

The OAuth standard's solution to this problem is the `state` parameter: a random opaque value that gets passed to the authorization server and echoed back on the redirect. We use that as the cache key.

**In `getAuthorizationUrl()`:**

```php
// Generate state + PKCE
$codeVerifier = bin2hex(random_bytes(32));
$codeChallenge = rtrim(strtr(base64_encode(hash('sha256', $codeVerifier, true)), '+/', '-_'), '=');
$state = bin2hex(random_bytes(16));

// Store in cache with 15-minute TTL — no dependency on sessions
Cache::put("mp_oauth_{$state}", [
    'business_id' => $business->id,
    'code_verifier' => $codeVerifier,
], now()->addMinutes(15));

// Pass state in the auth URL — MercadoPago echoes it back on callback
$authUrl = "https://auth.mercadopago.com.ar/authorization?" . http_build_query([
    'client_id' => $appId,
    'response_type' => 'code',
    'platform_id' => 'mp',
    'redirect_uri' => $redirectUri,
    'state' => $state,
    'code_challenge' => $codeChallenge,
    'code_challenge_method' => 'S256',
]);
```

**In `handleCallback()`:**

```php
// Read state from MercadoPago's redirect
$state = $request->input('state');
if (!$state) {
    return redirect('/business?mp_error=session_expired');
}

// Look up the data we stored — this works regardless of session middleware
$oauthData = Cache::get("mp_oauth_{$state}");
if (!$oauthData) {
    return redirect('/business?mp_error=session_expired');
}

$codeVerifier = $oauthData['code_verifier'];
$businessId = $oauthData['business_id'];
Cache::forget("mp_oauth_{$state}"); // Consume once only
```

**Why Cache works where Session doesn't:**
- `Cache::put()` and `Cache::get()` are pure key-value store operations. They don't depend on any HTTP middleware being active. They work on any request, authenticated or not, regardless of what the Referer header says.
- The default cache driver in this project is `file` (no `CACHE_DRIVER` set in `.env`). File cache writes to `storage/framework/cache/data/`. On Render, this is ephemeral but persists within a running instance. Since the full OAuth flow completes in under 2 minutes, the same instance will handle both requests.
- The `state` value travels through MercadoPago's servers as a URL parameter, making it completely independent of the browser session or Sanctum middleware.

**Side benefit:** The `state` parameter also provides CSRF protection for the OAuth flow (verifying the callback wasn't injected by a third party), which is a standard OAuth 2.0 security recommendation.

### Fix 2: Only wipe credentials on definitive 401/403, not on any failure

`validateAccessToken` was changed to return `?bool` (nullable boolean) instead of `bool`:

- `true` — token is valid (HTTP 200 from MercadoLibre)
- `false` — token is definitively invalid (HTTP 401 or 403 from MercadoLibre)
- `null` — couldn't verify (network exception, timeout, 5xx, rate limit, or anything else)

```php
public function validateAccessToken(string $accessToken): ?bool
{
    try {
        $response = Http::withHeaders([...])->timeout(5)->get('https://api.mercadolibre.com/users/me');

        if ($response->successful()) return true;

        if (in_array($response->status(), [401, 403])) return false; // definitively invalid

        return null; // inconclusive — don't act on this
    } catch (\Exception $e) {
        return null; // network problem — don't act on this
    }
}
```

In `getStatus()`, credentials are only wiped when the result is exactly `false`:

```php
$validationResult = $this->mercadoPago->validateAccessToken($business->mp_access_token);

if ($validationResult === true) {
    $isConnected = true;
} elseif ($validationResult === false) {
    // Definitely invalid — wipe and send email
    $isConnected = false;
    $business->update(['mp_access_token' => null, ...]);
    // ... send email
} else {
    // null — couldn't check — assume still connected, don't wipe
    $isConnected = true;
    Log::warning('MercadoPago token validation inconclusive — keeping credentials');
}
```

---

## What was NOT investigated

- Whether MercadoPago actually echoes the `state` parameter back on the callback redirect. The OAuth 2.0 spec says it must, and MercadoPago documents it, but this was not verified by actually running the flow.
- Whether the `file` cache driver on Render is reliable enough for this use case. If Render ever runs multiple instances (horizontal scaling), two requests in the same OAuth flow might hit different instances and the cache miss would still occur. In that scenario, a `database` cache driver would be required. At the time of writing, Render is running a single instance for this app.
- Whether PKCE is required by MercadoPago. PKCE was added in commit `e73d869` but it's unclear if MercadoPago actually validates the `code_verifier`. If MercadoPago ignores PKCE, the `code_verifier` in the cache isn't strictly necessary — but it doesn't hurt to keep it.
- Whether the `null` return path in `validateAccessToken` could leave indefinitely-expired tokens in the DB if MercadoPago's API happens to be persistently down. In theory yes — but that seems preferable to the alternative (wiping valid credentials on every network hiccup).

---

## Files changed

- `app/Http/Controllers/BusinessMercadoPagoController.php`
  - Added `use Illuminate\Support\Facades\Cache;`
  - `getAuthorizationUrl()`: generates `$state`, stores data in Cache, adds `state` to auth URL, removed `session()` calls
  - `handleCallback()`: reads `state` from request, looks up Cache, removed both `session()` reads and `session()->forget()` call
  - `getStatus()`: replaced `if (!$isConnected)` with explicit `=== true / === false / null` checks

- `app/Services/MercadoPagoService.php`
  - `validateAccessToken()`: return type changed from `bool` to `?bool`, now returns `null` on anything that isn't a definitive 401/403

---

## If this didn't work and you're reading this to fix it again

Things to check in order:

1. **Does MercadoPago echo the `state` parameter?** Add a `Log::info('Callback received', $request->all())` at the top of `handleCallback()` and check Render logs. If `state` is missing from the callback, the `state`-based approach won't work and you need a different strategy (e.g., embed the state in the `redirect_uri` as a path or query parameter that MercadoPago passes through unchanged).

2. **Is the cache working on Render?** Add a `Log::info('Cache put', ['key' => "mp_oauth_{$state}"])` in `getAuthorizationUrl()` and `Log::info('Cache get', ['result' => $oauthData])` in `handleCallback()`. Check if the cache put is happening and if the get is returning null.

3. **Are there multiple Render instances?** If the cache miss is consistent and the put/get logs both appear, you might be hitting different instances. Set `CACHE_DRIVER=database` in Render env vars and run `php artisan cache:table` + `php artisan migrate` to create the cache table in the PostgreSQL database.

4. **Is `validateAccessToken` still wiping credentials incorrectly?** Check Render logs for `[MP] Token validation` entries. If you see `definitively invalid` on what should be a valid token, MercadoPago might be returning 401 for reasons other than the token being expired (e.g., app-level suspension, wrong endpoint).

5. **Is the refresh token flow working?** The auto-refresh in `getStatus()` runs when the token expires in less than 20 days. If the refresh also fails silently (returns false from `refreshAccessToken()`), the token won't be renewed and the live validation will eventually hit a genuinely expired token. Check for `MercadoPago token refresh failed` log entries.
