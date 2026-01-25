# Public Notice Page (Email Actions)

This document explains the public **/notice** page used to show user-friendly status messages after email-driven actions (e.g., “Use product”).

## Purpose

Some actions are triggered from **email links** and should not show raw JSON.  
The `/notice` page provides a **clean, public, non-auth** landing screen that displays success/error states and can be reused for other public notifications.

## Current Usage

### 1) Mark Purchase as Used (from Email)

When a client clicks the **“Usar producto”** button in the purchase confirmation email:

1. The signed link hits:
   ```
   GET /api/purchases/use/{purchase}?signature=...&expires=...
   ```
2. The controller marks the purchase as used (if valid).
3. The controller redirects to:
   ```
   /notice?type=purchase_use&state=used&ref=INV-XXXX
   ```

Possible states:
- `state=used` → success
- `state=already_used` → warning
- `state=invalid_state` → error

## URL Format

```
/notice?type=<context>&state=<state>&ref=<reference_code>
```

**Params**
- `type`: context of the notice (`purchase_use`, future types)
- `state`: status (`used`, `already_used`, `invalid_state`)
- `ref` (optional): reference code to display

## Frontend Component

**File:** `resources/js/components/views/PublicNotice.vue`

Behavior:
- Reads query parameters.
- Shows styled success/warning/error states.
- Displays reference code if present.
- Provides “Volver al inicio” and “Ingresar” buttons.

## Backend Integration

**File:** `app/Http/Controllers/PurchaseController.php`  
**Method:** `markAsUsedFromEmail()`

The method:
- Validates signed URL
- Marks purchase as used
- Sends “used” notifications
- Redirects to `/notice` with state params

## Reuse Ideas

The notice page can be reused for:
- Email verification success/failure
- Invitation accepted/expired
- Plan purchase success/failure
- Password reset confirmation

## TODO Notifications (Candidates)

Backend redirects that could point to `/notice`:
- `app/Http/Controllers/UserController.php` → `/login?verified=1`
- `app/Http/Controllers/PlanController.php` → `/plan-purchase-success`
- `app/Http/Controllers/BusinessProofController.php` → custom blade views for invitation status

Frontend “success screens” that could be consolidated into `/notice`:
- `resources/js/components/views/PlanPurchaseSuccess.vue`
- `resources/js/components/views/ResetPassword.vue` (success state)
- `resources/js/components/views/ForgotPassword.vue` (success state)
- `resources/js/components/views/VerifyEmail.vue`
- `resources/js/components/views/EmailConfirmation.vue`

## Notes

- Page is **public** (no auth required).
- Content is driven only by query params.
- Signed links are validated **server-side** before redirect.
