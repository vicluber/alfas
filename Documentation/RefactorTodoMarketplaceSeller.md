# Refactor TODO: Marketplace Seller Logic

This doc captures the current state and a planned refactor to remove legacy marketplace “seller” logic that no longer matches the product flow.

## Current Intended Business Rules (2026)

1) Local purchase (plan holder):
- Buyer pays business price (price − discount).
- Seller is the business owner.
- Invoice type: `local_product_purchase`.

2) Marketplace purchase (auto‑listed after plan expiration):
- Seller is still the business (receives business expected price).
- Platform keeps markup (difference between marketplace price and business expected price).
- Marketplace listings are effectively platform‑listed (`seller_type = platform`).

Manual client‑listed marketplace selling is deprecated (removed from UI).

## Current Code Behavior (Legacy)

In `PaymentProcessingService::createInvoiceFromPayment`:
- If a marketplace record exists, the seller is set to the **user who listed it**:
  ```php
  $marketSellerUser = User::find($marketProduct->user_id);
  $sellerPersonId = $marketSellerUser->person_id;
  $invoiceType = 'marketplace_product_purchase';
  ```
- This behavior is a holdover from when clients could list their own products.

This can produce incorrect seller attribution under today’s rules:
- Marketplace purchases should credit the **business**, not the lister.

## Why It Still “Works”

Because the legacy feature is disabled:
- Most marketplace rows are platform‑listed.
- The lister may be the platform user, so it “looks correct.”

But the logic is conceptually outdated and a risk if old `seller_type=client` rows exist.

## Refactor Plan (Later)

### Goals
- Remove legacy client‑seller logic.
- Align seller attribution with current product flow.
- Reduce confusion in revenue distribution and auditing.

### Proposed Changes
1) For marketplace purchases, always set:
   - `seller_person_id = business owner`
   - `invoice_type = marketplace_product_purchase` (or platform variant if needed)
2) Ignore `market_products.user_id` for seller attribution.
3) Optionally enforce `seller_type = platform` for marketplace purchases.

### Optional Cleanup
- Identify old marketplace rows with `seller_type != platform` and decide:
  - Convert to platform, or
  - Archive/remove.

## Files Involved

- `app/Services/PaymentProcessingService.php`
- `app/Http/Controllers/PurchaseController.php` (marketplace checks)
- `app/Services/RevenueDistributionService.php` (if invoice type handling changes)
- `market_products` data (optional cleanup/migration)

