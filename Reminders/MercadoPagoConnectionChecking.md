# MercadoPago Connection Checking Paradigm

## The Problem

A business can have MercadoPago credentials stored in the database that **look valid** but are actually **revoked or expired on MercadoPago's side**. This happens when:
- The user disconnects the app from their MercadoPago account
- MercadoPago revokes the token for security reasons
- The token expires and refresh fails

Without live validation, purchases would fail with confusing errors.

## Two Types of Checks

### 1. DB-Only Check: `Business::hasMercadoPagoConnected()`

**Location:** `app/Models/Business.php`

**What it checks:**
- Token exists in DB (`mp_access_token`, `mp_user_id`)
- Token hasn't expired by date (`mp_token_expires_at`)

**Does NOT make any API call to MercadoPago.**

```php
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

**Use when:** Quick checks where false positives are acceptable (e.g., filtering lists, UI display).

---

### 2. Live Validation: `MercadoPagoService::validateAccessToken()`

**Location:** `app/Services/MercadoPagoService.php`

**What it does:**
- Makes an API call to `https://api.mercadolibre.com/users/me`
- Returns `true` only if MercadoPago confirms the token is valid
- Returns `false` if token is revoked, expired, or invalid

```php
public function validateAccessToken(string $accessToken): bool
{
    // Skip in local environment for testing with fake tokens
    if (app()->environment('local')) {
        return true;
    }

    $response = Http::withHeaders([
        'Authorization' => 'Bearer ' . $accessToken,
    ])->timeout(5)->get('https://api.mercadolibre.com/users/me');

    return $response->successful();
}
```

**Use when:** Critical operations where you MUST know the token is valid (payments, status checks).

---

## Where Each Type Is Used

### DB-Only Check (`hasMercadoPagoConnected`)

| Location | Purpose |
|----------|---------|
| `ProductController` | Block product creation/editing if not connected |
| `BusinessController` | Filter businesses visible to clients |
| `MarketProductController` | Filter marketplace products |

### Live Validation (`validateAccessToken`)

| Location | Purpose |
|----------|---------|
| `BusinessMercadoPagoController::getStatus()` | When business checks their connection status |
| `PurchaseController::createPreference()` | Before processing a payment |

---

## The Pattern in Controllers

When live validation is needed, follow this pattern:

```php
// 1. Quick DB check first
$hasCredentials = !empty($business->mp_access_token) && !empty($business->mp_user_id);

// 2. Live validation only if credentials exist
$isConnected = false;
if ($hasCredentials) {
    $isConnected = $this->mercadoPago->validateAccessToken($business->mp_access_token);

    // 3. If invalid, clean up and notify
    if (!$isConnected) {
        // Clear credentials
        $business->update([
            'mp_access_token' => null,
            'mp_refresh_token' => null,
            'mp_user_id' => null,
            'mp_token_expires_at' => null,
        ]);

        // Send notification email
        Mail::to($businessOwner)->send(new MercadoPagoConnectionExpired(...));
    }
}

// 4. Use $isConnected for the rest of the logic
```

---

## Local Development

In local environment (`APP_ENV=local`), `validateAccessToken()` always returns `true`. This allows testing with fake tokens:

```sql
UPDATE businesses SET
  mp_access_token = 'TEST_TOKEN',
  mp_user_id = '999999',
  mp_token_expires_at = '2026-12-31 23:59:59'
WHERE id = 1;
```

---

## Email Notification

When a token is found to be invalid during live validation, the system:
1. Clears all MP credentials from the business
2. Sends `MercadoPagoConnectionExpired` email to the business owner

**Files:**
- `app/Mail/MercadoPagoConnectionExpired.php`
- `resources/views/emails/mercadopago_connection_expired.blade.php`

---

## Summary Table

| Method | API Call? | Speed | Accuracy | Use For |
|--------|-----------|-------|----------|---------|
| `hasMercadoPagoConnected()` | No | Fast | May have false positives | Filtering, UI |
| `validateAccessToken()` | Yes | ~200-500ms | 100% accurate | Payments, status |

---

## Why Not Always Use Live Validation?

1. **Performance**: Each API call takes 200-500ms
2. **Rate limits**: MercadoPago may rate-limit excessive calls
3. **Unnecessary**: For filtering lists, a false positive just means the business shows up but payment will fail (which then triggers cleanup)

Live validation is reserved for **critical moments** when we absolutely must know the token works.
