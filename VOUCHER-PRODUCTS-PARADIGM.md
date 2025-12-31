# Voucher-Products Paradigm

> **⚠️ IMPORTANT UPDATE (2025-01-31):**
> **Manual Marketplace Selling Feature REMOVED**
>
> The "Vender" button and all manual marketplace selling functionality has been **completely removed from the frontend**. Clients can NO LONGER manually sell products to the marketplace.
>
> **Only the platform can list products** to the marketplace via the automated plan expiration system (`ExpirePlans` cron job).
>
> Backend code for manual selling (`MarketProductController::store`) may still exist but is **NOT accessible** from the frontend and should be considered deprecated.
>
> References to manual selling, "Vender" button, and client-initiated marketplace listings in this document are **for historical context only** and do not reflect current functionality.

## Overview

In the Alfas platform, **"products" are not traditional purchasable goods**. They represent **discount vouchers, bouchers, or one-time offers** that clients with active plans can redeem at participating businesses.

## Core Concept

### What Products Actually Are

- **Discount Vouchers**: Each product represents a unique discount offer from a business
- **One-Time Use**: Each product can only be purchased/redeemed ONCE per user
- **Non-Repeatable**: After a user purchases a product, they cannot access it again
- **Location-Specific**: Products are tied to specific businesses in specific cities/neighborhoods
- **Resellable Rights**: Users can sell their RIGHT to purchase a discount to others via marketplace (Turismo plans only)

### Real-World Example

A business "Café Central" creates a product:
- **Name**: "50% Off Cappuccino"
- **Original Price**: $10.00
- **Discount**: 50%
- **Final Price**: $5.00

When a user with an active plan in that city purchases this product:
1. They pay $5.00 and receive the discount voucher
2. The product disappears from their available products list
3. They **cannot purchase this same discount again**
4. Other users can still purchase it (it's one-per-user, not one-per-product)

## Database Architecture

### Purchases Table Schema

```sql
CREATE TABLE purchases (
    id BIGINT UNSIGNED PRIMARY KEY,
    user_id BIGINT UNSIGNED,           -- Who purchased the discount
    product_id BIGINT UNSIGNED,        -- Which discount was purchased
    invoice_id BIGINT UNSIGNED NULL,   -- Associated payment invoice
    quantity INT,                      -- Quantity (always 1 currently, kept for future flexibility)
    total_price DECIMAL(10,2),         -- Total paid
    created_at TIMESTAMP,              -- When purchased
    updated_at TIMESTAMP,

    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
    FOREIGN KEY (invoice_id) REFERENCES invoices(id) ON DELETE CASCADE
);
```

**Note on Quantity Field**: Currently, `quantity` is always set to 1 since each voucher is a one-time-use discount. The field is maintained in the schema for potential future business requirements but serves no active purpose in the current implementation.

### Market Products Table Schema (Marketplace Listings)

```sql
CREATE TABLE market_products (
    id BIGINT UNSIGNED PRIMARY KEY,
    product_id BIGINT UNSIGNED,        -- REFERENCE to products table (not a copy)
    user_id BIGINT UNSIGNED,           -- Original plan holder (for tracking)
    price DECIMAL(10,2),               -- Marketplace price
    status VARCHAR(50),                -- available, sold
    seller_type ENUM('client', 'platform'), -- Who is selling
    created_at TIMESTAMP,
    updated_at TIMESTAMP,

    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);
```

**Critical Understanding**: `market_products` is **NOT a copy** of products. It's a **reference/listing table** that acts like a "for sale" flag on existing products. Think of it like eBay listings - your item still exists, you just create a listing that references it.

**seller_type Values**:
- `'client'`: User manually listed via "Vender" button (Turismo purchased plans only)
- `'platform'`: System auto-listed after plan expiration (all plan types)

### Key Relationships

```
User ──(has many)──> Purchases ──(belongs to)──> Product
User ──(has many)──> MarketProducts ──(belongs to)──> Product

Product ──(has many)──> Purchases
Product ──(has one)──> MarketProduct  ← One-to-one: Each product can have at most ONE marketplace listing
```

**Important**:
- The `purchases` table acts as the **definitive record** of which users have already redeemed which discounts
- The `market_products` table acts as the **listing flag** indicating a product is for sale in the marketplace

## Enforcement Mechanism

### Backend Filtering Logic

The system uses **Eloquent relationship queries** to automatically filter out both purchased products AND marketplace-listed products:

#### Method 1: All Available Products for Client

```php
// ProductController::productsForClient()
$products = Product::whereHas('business', function ($query) use ($plan) {
    // Filter by plan's module and location
    $query->where('alfa_module_id', $plan->alfa_module_id);

    if ($plan->neighborhood_id) {
        $query->where('neighborhood_id', $plan->neighborhood_id);
    } else {
        $query->where('city_id', $plan->city_id);
    }
})->whereDoesntHave('marketProduct')      // CRITICAL: Exclude products already in marketplace
  ->whereDoesntHave('purchases', function ($query) use ($user) {
    // CRITICAL: Exclude products this user has already purchased
    $query->where('user_id', $user->id);
})->get();
```

#### Method 2: Products for Specific Business

```php
// ProductController::productsForClientBusiness()
$products = Product::where('business_id', $business->id)
    ->whereDoesntHave('marketProduct')  // CRITICAL: Exclude products already in marketplace
    ->whereDoesntHave('purchases', function ($query) use ($user) {
        // CRITICAL: Exclude products this user has already purchased
        $query->where('user_id', $user->id);
    })
    ->get();
```

### Dual Filtering System

Products disappear from a user's view when **either** condition is met:

1. **Purchase Filter**: `whereDoesntHave('purchases')` - Removes products the user bought ("Comprar")
2. **Marketplace Filter**: `whereDoesntHave('marketProduct')` - Removes products listed to marketplace ("Vender" or auto-listed)

**Result**: A product is hidden from the user once they:
- Click "Comprar" (creates `Purchase` record) **OR**
- Click "Vender" (creates `MarketProduct` record) **OR**
- Plan expires and system auto-lists it (creates `MarketProduct` with `seller_type = 'platform'`)

### How It Works Step-by-Step

1. **User with Active Plan**: Requests available products
2. **Location Filtering**: System filters products by plan's city/neighborhood + alfa_module
3. **Marketplace Check**: `whereDoesntHave('marketProduct')` excludes products where:
   - A `MarketProduct` record exists with `product_id` = product's ID
   - This means someone (user OR platform) listed it to marketplace
4. **Purchase History Check**: `whereDoesntHave('purchases')` excludes products where:
   - A `Purchase` record exists with `product_id` = product's ID
   - AND `user_id` = current user's ID
5. **Result**: Only products that are NOT in marketplace AND NOT purchased by user are returned

### Model Relationship

```php
// Product.php
public function purchases()
{
    return $this->hasMany(Purchase::class);
}
```

This relationship enables the `whereDoesntHave()` query to efficiently filter purchased products.

## User Experience Flow

### Scenario: Client with Active Plan

**Step 1: View Available Discounts**
```
Client sees:
- Café Central: 50% Off Cappuccino ($5.00)
- Restaurant Roma: 30% Off Pizza ($14.00)
- Salon Bella: 40% Off Haircut ($30.00)
```

**Step 2: Purchase First Discount**
```
Client purchases "50% Off Cappuccino"
→ Purchase record created: user_id=123, product_id=456
→ Invoice generated
→ Payment processed
```

**Step 3: View Available Discounts Again**
```
Client now sees:
- Restaurant Roma: 30% Off Pizza ($14.00)
- Salon Bella: 40% Off Haircut ($30.00)

"50% Off Cappuccino" is GONE (already purchased)
```

**Step 4: Plan Expires**
```
When plan expires:
- Unpurchased discounts (Pizza, Haircut) auto-listed to marketplace
- Platform can resell these to other users
- Original client cannot purchase them anymore (no active plan)
```

### Scenario: Client with Turismo Plan (Manual Selling)

**Step 1: View Available Discounts**
```
Client with purchased Turismo plan sees:
- Product A: Tour Discount ($50.00) [Comprar] [Vender]
- Product B: Restaurant Discount ($30.00) [Comprar] [Vender]
- Product C: Hotel Discount ($100.00) [Comprar] [Vender]
- Product D: Activity Discount ($40.00) [Comprar] [Vender]
```

**Step 2: Use One, Sell One**
```
Client clicks "Comprar" on Product A:
→ Purchase record created
→ Product A disappears (filtered by whereDoesntHave('purchases'))

Client clicks "Vender" on Product B:
→ MarketProduct record created (seller_type = 'client')
→ Product B disappears (filtered by whereDoesntHave('marketProduct'))
```

**Step 3: View Available Discounts Again**
```
Client now sees:
- Product C: Hotel Discount ($100.00) [Comprar] [Vender]
- Product D: Activity Discount ($40.00) [Comprar] [Vender]

Product A is GONE (purchased)
Product B is GONE (listed to marketplace)
```

**Step 4: Plan Expires**
```
Cronjob runs:
→ Product C auto-listed (seller_type = 'platform')
→ Product D auto-listed (seller_type = 'platform')
→ Client can no longer access any products (plan inactive)

Final Marketplace:
- Product B (seller_type = 'client') - User gets commission
- Product C (seller_type = 'platform') - Platform gets commission
- Product D (seller_type = 'platform') - Platform gets commission
```

## Manual Marketplace Selling: The "Vender" Button

### Overview

Users with **purchased Turismo plans** can manually list their unpurchased products to the marketplace **before their plan expires**. This allows them to monetize their plan allocations without using the discounts themselves.

### Critical Concept: Selling the RIGHT to Purchase

**Users are NOT selling products they've already purchased.** Instead, they're selling their **right to purchase a discount** at the business price.

When a user clicks "Vender" on a product:
- The user **hasn't purchased** that product yet
- They're selling their **allocation/access right** to that discount
- The product is listed to the marketplace for other users to buy
- The marketplace buyer pays a **slightly higher price** (due to platform markup)
- The original user gets a **percentage of the sale** via revenue distribution

### When the "Vender" Button Appears

The "Vender" button is conditionally displayed on products based on these requirements:

```vue
// ProductsList.vue
canSellProducts.value =
  planRes.data.acquisition_method === 'purchase' &&
  plan?.alfa_module_id === 5;  // Turismo module
```

**Requirements for "Vender" Button to Show:**

1. ✅ **Purchased Plan**: User must have `acquisition_method = 'purchase'`
   - ❌ Plans received via agency invitations: NO "Vender" button
   - ❌ Plans received via admin invitations: NO "Vender" button
   - ❌ Plans received via host invitations: NO "Vender" button
   - ✅ Plans purchased directly by user: YES "Vender" button

2. ✅ **Turismo Module Only**: User's plan must be for `alfa_module_id = 5` (Turismo)
   - ✅ Turismo plans: CAN sell to marketplace
   - ❌ Beauty plans (Cosmética): CANNOT sell
   - ❌ Gastronomy plans: CANNOT sell
   - ❌ Other module plans: CANNOT sell

**Why Turismo Only?**
- Tourism products have broader appeal in the marketplace
- Tourism discounts are location-agnostic for travelers
- Other modules (Beauty, Gastronomy) are typically more personal/local

**Note**: The Turismo module ID (5) is intentionally hardcoded and should remain fixed in the system.

### Vender Button Functionality

**Frontend Implementation** (`ProductItem.vue:147-167`):

```javascript
const sellProduct = async () => {
  try {
    await api.publishMarketProduct(props.product.id);
    toast.add({
      severity: 'success',
      summary: 'Producto publicado',
      detail: 'El producto se puso a la venta para usuarios externos.',
      life: 3000,
    });
    emit('product-sold', props.product.id);  // Remove from user's view
  } catch (err) {
    // Error handling
  }
};
```

**Backend Implementation** (`MarketProductController::store`):

```php
public function store(Request $request)
{
    $request->validate([
        'product_id' => 'required|exists:products,id',
    ]);

    $product = Product::findOrFail($request->product_id);

    $marketProduct = MarketProduct::create([
        'product_id' => $product->id,
        'user_id' => auth()->id(),           // Original plan holder
        'price' => $product->price,
        'status' => 'available',
        'seller_type' => 'client'            // Client-initiated sale (not platform)
    ]);

    return new MarketProductResource($marketProduct->load(['product', 'user']));
}
```

### Step-by-Step Marketplace Listing Flow

**Example: User with Turismo Plan Lists Product**

1. **User Views Available Products**
   ```
   User sees (with Turismo purchased plan):
   - Café Central: 50% Off Cappuccino ($5.00) [Comprar] [Vender]
   - Restaurant Roma: 30% Off Pizza ($14.00) [Comprar] [Vender]
   - Salon Bella: 40% Off Haircut ($30.00) [Comprar] [Vender]
   ```

2. **User Clicks "Vender" on Cappuccino**
   ```
   → API call: POST /client/market-products { product_id: 456 }
   → MarketProduct created:
     - product_id: 456
     - user_id: 123 (original plan holder)
     - seller_type: 'client'
     - status: 'available'
   → Product removed from user's available list
   → Success toast displayed
   ```

3. **Product Now in Marketplace**
   ```
   - Listed as available for other users globally
   - Marketplace price = business price + platform markup
   - Original user (123) tracked as seller for revenue distribution
   ```

4. **Another User Purchases from Marketplace**
   ```
   → Purchase creates invoice with type: 'marketplace_product_purchase'
   → Revenue distributed to:
     - Platform (markup percentage)
     - Original business (discount amount)
     - Original plan holder/user 123 (seller commission)
     - Associated agency/host (if applicable)
   ```

5. **Original User's View**
   ```
   User now sees (Cappuccino gone):
   - Restaurant Roma: 30% Off Pizza ($14.00) [Comprar] [Vender]
   - Salon Bella: 40% Off Haircut ($30.00) [Comprar] [Vender]

   Cappuccino is gone from their list (listed to marketplace)
   User receives revenue share when marketplace buyer completes purchase
   ```

### Key Differences: Manual vs Automatic Marketplace Listing

| Aspect | Manual "Vender" | Automatic (Plan Expiration) |
|--------|----------------|----------------------------|
| **Timing** | During active plan | After plan expires |
| **Initiator** | User decision | System cron job |
| **Seller Type** | `seller_type = 'client'` | `seller_type = 'platform'` |
| **Eligibility** | Turismo + purchased plans only | All expired plans |
| **Revenue Share** | User gets commission | Platform gets commission |
| **Products Listed** | User chooses which products | All unpurchased products |

### Why Users Sell Instead of Use

**Motivation for Marketplace Selling:**

1. **Monetization**: Get cash back on unused plan allocations
2. **Preferences**: User doesn't want specific products/businesses
3. **Logistics**: Can't physically visit the business location
4. **Profit**: Marketplace sales provide revenue share to seller
5. **Plan Value**: Maximize return on plan investment

**Example Calculation:**
```
User purchased Turismo plan for Buenos Aires: $100
Plan includes access to 50 discounted products

User scenario:
- Uses 10 products directly (saves $200)
- Sells 15 products to marketplace (earns $50 commission)
- Ignores 25 products (auto-listed when plan expires, platform profits)

Total value extracted: $250 value from $100 plan
```

## Marketplace Integration

### Expired Plan Automation

When a plan expires, the `ExpirePlans` cron job:

```php
// ExpirePlans.php
$eligibleProducts = Product::whereHas('business', function($query) use ($plan) {
    // Products matching plan location/module
})->whereDoesntHave('purchases', function($query) use ($user) {
    // Products user DIDN'T purchase
    $query->where('user_id', $user->id);
})->whereDoesntHave('marketProduct') // Not already listed
  ->get();
```

**Logic**:
- Products the user **was eligible for** but **didn't purchase** during their active plan
- Automatically listed to marketplace with `seller_type = 'platform'`
- Platform resells these unused allocations to other users

## Business Rules

### Purchase Limitations

✅ **Allowed**:
- Purchase each product once per user
- Multiple users can purchase the same product
- Purchase multiple different products from same business

❌ **Not Allowed**:
- Purchase same product twice (filtered out after first purchase)
- Purchase products from wrong alfa_module (filtered by plan)
- Purchase products from wrong city/neighborhood (filtered by plan)
- Purchase without active plan (access denied)

### Marketplace Selling Limitations

✅ **Allowed - Can Sell to Marketplace**:
- User with **purchased** Turismo plan (acquisition_method = 'purchase' AND alfa_module_id = 5)
- Sell **unpurchased** products (products they haven't used yet)
- Sell products they're currently eligible for during active plan

❌ **Not Allowed - Cannot Sell to Marketplace**:
- Users with **invited** plans (agency/admin/host invitations)
- Users with **non-Turismo** plans (Beauty, Gastronomy, other modules)
- Products already purchased by the user
- Products already listed to marketplace
- After plan expires (automatic listing takes over)

### Validation Layers

**Layer 1: Authentication**
- User must have valid authenticated session
- User must have `client` role

**Layer 2: Active Plan Check**
```php
$plan = Plan::where('user_email', $user->email)
    ->where('active', true)
    ->whereDate('starting_date', '<=', now())
    ->whereDate('ending_date', '>=', now())
    ->first();
```

**Layer 3: Business Validation**
- Business must match plan's `alfa_module_id`
- Business must match plan's location (`neighborhood_id` or `city_id`)

**Layer 4: Purchase History Check**
- Product must not exist in user's `purchases` table

## Technical Implementation Details

### API Endpoints

**Get All Available Products**
```
GET /client/products
```
Returns: All products user is eligible for and hasn't purchased

**Get Products for Specific Business**
```
GET /client/businesses/{business_id}/products
```
Returns: All products from that business user hasn't purchased

**List Product to Marketplace (Manual Selling)**
```
POST /client/market-products
Body: { product_id: <id> }
```
Requirements: Purchased Turismo plan, unpurchased product
Returns: Created MarketProduct resource

**Get All Marketplace Products**
```
GET /market-products
```
Returns: All available marketplace products (globally accessible)

**Get Marketplace Price**
```
GET /market-products/price?market_product_id=<id>&quantity=<qty>
```
Returns: Server-calculated marketplace price with markup

### Resource Format

```json
{
  "id": 123,
  "business_id": 45,
  "name": "50% Off Cappuccino",
  "description": "Enjoy half-price cappuccino at Café Central",
  "price": 10.00,
  "discount": 50,
  "discounted_price": 5.00,
  "file": {
    "url": "/storage/products/cappuccino.jpg"
  },
  "categories": [
    { "id": 1, "name": "Beverages" }
  ]
}
```

### Purchase Creation

When a client purchases a product:

```php
Purchase::create([
    'user_id' => $user->id,
    'product_id' => $product->id,
    'invoice_id' => $invoice->id,
    'quantity' => $quantity,
    'total_price' => $product->getDiscountedPrice() * $quantity,
]);
```

This single record ensures the product won't appear in future queries for this user.

## Performance Considerations

### Query Optimization

The `whereDoesntHave()` query is optimized by:
- Database indexes on `purchases.user_id` and `purchases.product_id`
- Efficient subquery generation by Eloquent
- Early filtering before loading relationships

### Scalability

As the system grows:
- Purchase history grows linearly per user
- Filtering remains efficient with proper indexing
- No need for complex state management

## Edge Cases & Special Scenarios

### Scenario 1: User Buys Same Discount in Different Cities

**Q**: Can a user purchase "50% Off Cappuccino" from two different Café Central locations?

**A**: Yes, if they're separate products from separate businesses. Each business creates its own products.

### Scenario 2: Business Updates Product

**Q**: If business updates product details, do past purchases still count?

**A**: Yes. Purchases are linked by `product_id`. Updates to product details don't affect purchase history.

### Scenario 3: Product Deleted

**Q**: What happens if business deletes a product after user purchased it?

**A**: Cascade delete removes the purchase record (`ON DELETE CASCADE`), but invoice remains for audit trail.

### Scenario 4: Multiple Plans

**Q**: User has expired plan, buys new plan for same city. Can they purchase same products again?

**A**: No. Purchase history is tied to `user_id`, not plan. Once purchased, always purchased.

### Scenario 5: Product Listed to Marketplace

**Q**: If User A lists a product to marketplace and User B with same plan/city tries to view products, will they see it?

**A**: No. The `whereDoesntHave('marketProduct')` filter hides marketplace-listed products from ALL local plan users, not just the seller. Once in marketplace, it's a marketplace product, not a local product.

### Scenario 6: User Sells Product Then Tries to Buy It

**Q**: Can a user accidentally buy their own product from the marketplace?

**A**: The dual filtering prevents this in the local products view, but marketplace is global. Technically possible from marketplace view. Business logic should prevent this at purchase time.

## Future Considerations

### Potential Enhancements

1. **Time-Limited Vouchers**: Add expiration dates to purchases
2. **Multi-Use Products**: Flag certain products as repeatable
3. **Quantity Limits**: Per-product purchase limits (already has quantity field)
4. **Purchase History UI**: Show users what they've purchased
5. **Redemption Tracking**: Track when vouchers are actually used at businesses

### Migration Paths

If business requirements change:
- Add `is_repeatable` boolean to `products` table
- Add `purchase_limit` integer to `products` table
- Add `expires_at` timestamp to `purchases` table
- Adjust filtering logic to respect new flags

## Summary

The Alfas platform treats products as **one-time-use discount vouchers** with sophisticated marketplace functionality:

### Core System

✅ **Database-Driven**: Purchase history in `purchases` table + marketplace listings in `market_products` table
✅ **Dual Filtering**: Eloquent relationships filter both purchased AND marketplace-listed products automatically
✅ **Reference Architecture**: `market_products` references products (not copies), acting as "for sale" flags
✅ **Secure**: No way for users to access purchased or sold products again
✅ **Efficient**: Optimized queries with proper indexing and relationship filtering

### Marketplace Functionality

✅ **Manual Selling**: Users with purchased Turismo plans can sell unpurchased product allocations
✅ **Automatic Listing**: Unpurchased vouchers auto-listed to marketplace on plan expiration
✅ **Revenue Sharing**: Both manual and automatic sales distribute revenue to stakeholders
✅ **User Monetization**: Users can recover plan costs by selling unused allocations

### Key Insights

- **Products = Rights**: Users sell the *right to purchase*, not purchased products
- **Reference Tables**: `market_products` references products like listings (not data copies)
- **Dual Filtering**: Products filtered by BOTH `purchases` AND `market_products` relationships
- **Turismo Only**: Only Turismo module (ID: 5) supports manual marketplace selling
- **Purchased Plans Only**: Invited/gifted plans cannot manually sell to marketplace
- **Dual Listing Paths**: Manual (user-initiated, `seller_type='client'`) vs Automatic (plan expiration, `seller_type='platform'`)
- **Seller Differentiation**: `seller_type` determines revenue distribution rules
- **Revenue Optimization**: System maximizes value extraction from plan allocations
- **Automatic Recycling**: All unused products auto-listed when plans expire (all modules, not just Turismo)

This paradigm ensures fair distribution of discounts while maximizing business exposure, platform revenue, and user value through the sophisticated marketplace resale system.
