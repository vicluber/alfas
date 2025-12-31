# Products and Vouchers System

## Core Concept

Despite the naming in the database (`products`, `purchases`), this system implements **discount voucher templates**, not traditional product inventory. Businesses create reusable discount offers that clients with active plans can redeem once per user.

## What "Products" Actually Are

- **Discount Templates**: Each product represents a business's discount offer (e.g., "30% off pizza", "50% off hotel room")
- **Reusable**: Unlimited users can redeem the same product template
- **One-Time Per User**: Each user can only redeem a specific product once
- **No Inventory**: Products never "run out" - they remain available indefinitely
- **Location-Specific**: Products belong to businesses in specific cities/neighborhoods

## Database Architecture

### Core Tables

```sql
products (the discount templates)
├─ id
├─ business_id          → Which business offers this discount
├─ name                 → "Habitación Familiar Deluxe"
├─ description          → Details about the offer
├─ price                → Original price ($140.00)
├─ discount             → Discount percentage (12.00%)
└─ alfa_module_id       → Optional module override (usually NULL, inherited from business)

purchases (redemption records)
├─ id
├─ user_id              → Who redeemed the voucher
├─ product_id           → Which discount template was redeemed
├─ invoice_id           → Payment record
├─ quantity             → Always 1 (kept for future flexibility)
└─ total_price          → Discounted price paid ($123.20)

market_products (marketplace listings)
├─ id
├─ product_id           → Reference to product template (NOT a copy)
├─ user_id              → Original plan holder (for tracking)
├─ status               → 'available' | 'sold'
└─ seller_type          → 'platform' (auto-listed after plan expiration)
```

**IMPORTANT**: `market_products` is a **reference table**, not a copy. It acts like a "for sale" flag on existing products.

## How The System Works

### 1. Business Creates Discount Offer

```php
// Business user creates a "product" (actually a discount template)
Product::create([
    'business_id' => 4,
    'name' => 'Habitación Familiar Deluxe',
    'price' => 140.00,
    'discount' => 12.00,  // 12% off
]);
```

### 2. Plan Gives Access to Offers

When a client purchases a plan for a location (city/neighborhood) and module (Turismo, Cosmética, etc.), they gain **virtual access** to ALL discount offers from businesses matching their plan's:
- `alfa_module_id` (e.g., Turismo = 5)
- Location (`city_id` or `neighborhood_id`)
- Minimum discount threshold met by business

**No explicit allocation records are created** - access is computed dynamically when user browses products.

### 3. Client Redeems Voucher

```php
// Client "purchases" product (redeems discount voucher)
// GET /client/business/{business}/products
$products = Product::where('business_id', $business->id)
    ->whereDoesntHave('purchases', function ($query) use ($user) {
        $query->where('user_id', $user->id);  // Hide what THIS user already redeemed
    })
    ->get();
```

When client clicks "Comprar":
1. MercadoPago payment initiated for discounted price ($123.20)
2. Payment processed
3. `Purchase` record created (user_id + product_id)
4. Product disappears from **this user's** view
5. Other users can still see and redeem the same product

### 4. Automatic Marketplace Listing (Plan Expiration)

When a plan expires, the system automatically lists unredeemed vouchers to the marketplace:

```php
// Daily cron: php artisan plans:expire
// Finds products client was eligible for but didn't redeem
$eligibleProducts = Product::whereHas('business', function($query) use ($plan) {
    $query->where('alfa_module_id', $plan->alfa_module_id);
    // ... location filtering
})->whereDoesntHave('purchases', function($query) use ($user) {
    $query->where('user_id', $user->id);  // Not redeemed
})->whereDoesntHave('marketProduct')  // Not already listed
  ->get();

// Auto-list to marketplace
foreach ($eligibleProducts as $product) {
    MarketProduct::create([
        'product_id' => $product->id,
        'seller_type' => 'platform',
        'status' => 'available',
    ]);
}
```

## Product Filtering Logic

### For Plan Users (Business Products View)

```php
// ProductController::productsForClientBusiness()
$products = Product::where('business_id', $business->id)
    ->whereDoesntHave('purchases', function ($query) use ($user) {
        $query->where('user_id', $user->id);  // ONLY hide what THIS user redeemed
    })
    ->get();
```

**Key Point**: Products in marketplace are **NOT filtered out** for plan users. Marketplace status is independent of plan user access.

### For Business Listing

```php
// BusinessController::businessesForClient()
$businesses = Business::where('alfa_module_id', $plan->alfa_module_id)
    ->whereHas('alfaModule', function ($moduleQuery) {
        // Only show businesses that meet minimum discount threshold
        $moduleQuery->whereRaw('
            (SELECT COALESCE(SUM(p.price * p.discount / 100), 0)
             FROM products p
             WHERE p.business_id = businesses.id) >= alfa_modules.minimum_discount_threshold
        ');
    })
    ->where('city_id', $plan->city_id)  // or neighborhood_id
    ->get();
```

## Marketplace Mechanics

### How Marketplace Differs from Plan Access

| Aspect | Plan Users | Marketplace Users |
|--------|-----------|-------------------|
| **Price** | Business discount price (e.g., $123.20) | Reduced discount price (e.g., $129.50) |
| **Access** | Must have active plan in correct location/module | Anyone globally |
| **Listing** | Automatic (platform lists expired plan vouchers) | N/A (manual client listing removed) |
| **Stock** | Unlimited (template) | One per marketplace listing |

### Platform Markup

When products are in marketplace, platform reduces the discount to make profit:

```php
// Example: Business offers 10% discount
$businessDiscount = 10.00;  // Business gets $1800 for $2000 product

// Platform reduces discount by 25% (market_markup)
$platformMarkup = 25.00;
$marketplaceDiscount = $businessDiscount * (1 - $platformMarkup / 100);
// = 10% * 0.75 = 7.5%

// Customer pays more
$customerPays = 2000 * (1 - 0.075) = $1850;

// Revenue split
$businessGets = $1800;  // What they expected
$platformGets = $50;    // Difference
```

## Key Business Rules

### Product Visibility
✅ **Always visible to plan users** (until THEY redeem it)
✅ **Visible in marketplace** (when listed by platform)
✅ **Hidden only after user's own redemption** (not marketplace status)

### Redemption Limits
✅ **One redemption per user per product**
✅ **Unlimited users can redeem same product**
✅ **No stock/inventory limits**

### Marketplace Rules
✅ **Only platform can list** (via plan expiration automation)
❌ **Clients CANNOT manually list** (feature removed)
✅ **Each marketplace listing sells once**
✅ **Marketplace sales don't affect plan user access**

## Revenue Distribution

### Plan User Purchase (Direct)
```
Invoice Type: product_purchase
Customer Pays: $123.20 (discounted price)
Distribution:
- Business: 100% of discounted price
```

### Marketplace Purchase (Platform-Listed)
```
Invoice Type: platform_marketplace_sale
Customer Pays: $129.50 (reduced discount price)
Distribution:
- Business: $123.20 (their expected discounted price)
- Platform: $6.30 (markup difference)
- Geographic stakeholders: Split based on rules
```

## Frontend Components

### Product Display
- `resources/js/components/common/ProductItem.vue`: Individual product card
- `resources/js/components/common/ProductsList.vue`: Business products grid
- `resources/js/components/common/MarketplaceProductItem.vue`: Marketplace product card

### API Endpoints
```
GET  /client/businesses                      → List businesses for client's plan
GET  /client/business/{id}/products          → Products from specific business
POST /purchases/mercadopago                  → Start purchase flow
GET  /market-products                        → Public marketplace listings
```

## Backend Controllers

### Product Management
- `app/Http/Controllers/ProductController.php`
  - `productsForClientBusiness()`: Returns products user can redeem
  - Filters by user's purchases, NOT marketplace status

### Purchase Flow
- `app/Http/Controllers/PurchaseController.php`
  - `startMercadoPago()`: Initiates payment
  - `mercadoPagoCallback()`: Processes successful payment
- `app/Services/PaymentProcessingService.php`
  - 7-step payment processing
  - Creates purchase records
  - Handles marketplace product status updates

### Marketplace
- `app/Http/Controllers/MarketProductController.php`
  - `index()`: Public marketplace listings
  - `store()`: DEPRECATED (manual listing removed)

### Plan Expiration
- `app/Console/Commands/ExpirePlans.php`
  - Daily cron job
  - Auto-lists unredeemed vouchers to marketplace
  - Marks plans as inactive

## Common Misconceptions

### ❌ "Products are inventory that runs out"
**✅ Reality**: Products are reusable discount templates. Multiple users can redeem the same product.

### ❌ "When in marketplace, products disappear from businesses"
**✅ Reality**: Marketplace status is independent. Plan users see all products (minus their own redemptions).

### ❌ "Each product can only be sold once total"
**✅ Reality**: Each USER can redeem a product once. Unlimited users can redeem the same product.

### ❌ "Clients can list products to marketplace"
**✅ Reality**: Feature removed. Only platform auto-lists via plan expiration.

### ❌ "Products in purchases table are 'purchased items'"
**✅ Reality**: Purchases table tracks voucher redemptions - which user redeemed which discount offer.

## Future Considerations

### Potential Enhancements
- **Explicit allocations**: Track specific vouchers allocated to each plan
- **Voucher limits**: "This plan gives 10 vouchers max"
- **Transferable vouchers**: Allow users to transfer specific redemption rights
- **Expiration dates**: Time-limited voucher redemptions
- **Multi-use products**: Flag certain products as repeatable

### Migration Paths
If moving to explicit allocations:
```sql
CREATE TABLE plan_voucher_allocations (
    id BIGINT,
    plan_id BIGINT,
    product_id BIGINT,
    status ENUM('available', 'redeemed', 'listed', 'expired'),
    allocated_at TIMESTAMP,
    redeemed_at TIMESTAMP,
    expires_at TIMESTAMP
);
```

## Summary

The Alfas platform uses a **virtual voucher allocation system** where:
1. **Products** = Discount offer templates created by businesses
2. **Plans** = Grant virtual access to all offers in location/module
3. **Purchases** = Track which user redeemed which voucher (one per user)
4. **Marketplace** = Platform resells unredeemed vouchers at reduced discount
5. **No inventory** = Products are infinite templates, never run out
6. **Per-user filtering** = Products disappear only after YOUR redemption

This architecture provides unlimited scalability (no allocation records needed) while ensuring fair usage (one redemption per user per product).
