# Purchase Context Fix (Local vs Marketplace)

This document explains why local product purchases were being treated as marketplace purchases, and how the issue was fixed.

## The Problem

The UI uses shared product components to render:
- Local (plan) products
- Marketplace products

Both paths sent the same request payload:

```
{
  product_id: 55,
  quantity: 1
}
```

On the backend, purchase processing detected marketplace items by **product id**:

```php
$marketProduct = MarketProduct::where('product_id', $data['product_id'])
    ->where('status', 'available')
    ->first();
```

If a product existed in `market_products`, the backend always classified the purchase as a marketplace purchase, **even when the user clicked “Comprar” from the plan product list**.

This caused:
- `invoice_type = marketplace_product_purchase`
- Marketplace revenue distribution rules firing
- Marketplace pricing applied

## Root Cause

The backend had **no context** about where the purchase request originated.

It relied solely on `market_products` presence, which is valid for marketplace, but incorrect for local plan purchases when the same product is also listed in the marketplace.

## The Fix

We made purchase context **explicit and required**:

- The frontend now sends `purchase_context` with each purchase request.
- The backend requires it and uses it to decide the flow.

### Context Values

- `local` — standard plan/local purchase.
- `marketplace` — marketplace purchase (must exist in `market_products`).

### Backend Behavior (forced)

- If `purchase_context === 'local'`:
  - The request uses **local pricing and local invoice type**.
  - It does **not** treat the purchase as marketplace even if a `market_products` row exists.
- If `purchase_context === 'marketplace'`:
  - The backend requires a matching `market_products` row and applies marketplace logic.

## Changes Summary

### Frontend

- `ProductItem.vue` sends:
  ```
  purchase_context: 'local'
  ```
- `MarketplaceProductItem.vue` sends:
  ```
  purchase_context: 'marketplace'
  ```

### Backend

`StorePurchaseRequest`:
- Now requires `purchase_context`.

`PurchaseController`:
- Uses `purchase_context` to decide marketplace logic.
- Returns 422 if `purchase_context='marketplace'` but no marketplace record exists.

`PaymentProcessingService`:
- Reads `purchase_context` from the MercadoPago `external_reference`.
- Creates invoices and marks marketplace items as sold **only** when context is `marketplace`.

## Result

Local plan purchases now:
- Create `local_product_purchase` invoices.
- Use local pricing.
- Trigger local (non-marketplace) revenue distribution rules.

Marketplace purchases remain unchanged and still use marketplace pricing and rules.

