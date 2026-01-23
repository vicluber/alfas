# Development Payment Bypass (MercadoPago)

This document describes the development-only MercadoPago payment bypass. The goal is to allow full purchase and plan flows without real OAuth credentials or real money movement in local environments.

## Purpose

Local development often cannot:
- Complete a real MercadoPago OAuth flow.
- Perform real charges (especially when using the same account as buyer and seller).

The bypass simulates MercadoPago checkout and payment approval **only in local development**.

## Scope

The bypass applies to:
- Product purchases (`/client/purchases/mercadopago`)
- Plan purchases (`/plans/mercadopago`)

It does **not** alter:
- Business OAuth requirements for product CRUD (those still rely on DB tokens).
- Production or staging behavior.

## How It Works

When enabled, `MercadoPagoService`:
1. Generates a fake preference (`dev_pref_*`).
2. Generates a fake payment id (`dev_pay_*`).
3. Returns a “payment URL” that **redirects directly to the callback** with `payment_id=dev_pay_*`.
4. Stores the `external_reference` in cache for 30 minutes.
5. When the callback tries to validate the payment, `getPayment()` returns a mock approved payment using the cached reference.

The rest of the purchase flow is unchanged:
- Invoice creation
- Purchase creation
- Revenue distribution
- Emails

## Configuration

### Backend (.env)

```
APP_ENV=local
MERCADOPAGO_BYPASS_PAYMENTS=true
```

### Frontend (Vite env)

```
VITE_MERCADOPAGO_BYPASS_PAYMENTS=true
```

This is used only for UI hints (e.g., "Modo desarrollo: pago simulado").

### Defaults (sample-env)

```
MERCADOPAGO_BYPASS_PAYMENTS=false
VITE_MERCADOPAGO_BYPASS_PAYMENTS=false
```

## Notes

- The bypass is **guarded** by `APP_ENV=local` and the env flag.
- If config is cached, run:
  ```
  ddev exec php artisan config:clear
  ```
- Restart the Vite dev server to pick up `VITE_*` env changes.

## Key Implementation Points

- `app/Services/MercadoPagoService.php`
  - `shouldBypassPayments()` gates the bypass.
  - `createBypassPreference()` generates the fake preference.
  - `getPayment()` returns a mock approved payment when the id starts with `dev_pay_`.
- `config/services.php`
  - Added `mercadopago.bypass_payments`.
- `resources/js/components/common/AlfasPlanCard.vue`
  - Shows a development hint when `VITE_MERCADOPAGO_BYPASS_PAYMENTS=true`.

## Safety

- Bypass is disabled outside local environment.
- It requires explicit `MERCADOPAGO_BYPASS_PAYMENTS=true` to activate.

