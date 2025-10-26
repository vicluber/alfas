# Dual Invoice System for Marketplace Purchases

## Overview

The marketplace dual invoice system separates marketplace purchase revenue into two distinct invoices, each with its own revenue distribution rules. This approach provides clean separation between business expected revenue and platform markup revenue.

## Architecture

### Problem Solved

Previously, marketplace purchases created a single invoice with complex amount-type logic to distribute revenue between the business and platform. This was confusing and broke the intuitive nature of the revenue distribution system.

### Solution: Dual Invoice System

Each marketplace purchase now creates **two separate invoices**:

1. **Business Invoice**: The amount the business would receive from a local sale
2. **Platform Invoice**: The additional markup charged by the platform

## Technical Implementation

### 1. New Invoice Type

**Added**: `platform_markup_sale` invoice type

- Purpose: Handles platform markup revenue distribution
- Uses separate distribution rules from business revenue
- Allows complete flexibility in how platform markup is distributed

### 2. Payment Processing Flow

#### Frontend Changes

**ProductItem Component** (`resources/js/components/common/ProductItem.vue`):
```javascript
// New props for marketplace detection
isMarketplace: Boolean    // Identifies marketplace products
marketProductId: Number   // Market product ID for marketplace purchases

// Purchase flow branches based on product type
if (props.isMarketplace) {
  // Uses marketplace-specific API endpoint
  response = await api.createMarketplaceMercadoPagoPurchase({
    market_product_id: props.marketProductId,
    quantity: 1,
  });
} else {
  // Uses regular local product API endpoint
  response = await api.createMercadoPagoPurchase({
    product_id: props.product.id,
    quantity: 1,
  });
}
```

**MarketProducts Component** (`resources/js/components/common/MarketProducts.vue`):
```vue
<ProductItem 
  :product="mp.product" 
  :isMarketplace="true"
  :marketProductId="mp.id"
/>
```

#### Backend Changes

**New API Endpoint**:
```
POST /api/client/marketplace-purchases/mercadopago
```

**MarketProductController** (`app/Http/Controllers/MarketProductController.php`):
```php
public function startMarketplaceMercadoPago(Request $request)
{
    // Validates marketplace product
    // Calculates marketplace price server-side
    // Adds is_marketplace flag to payment reference
    // Creates MercadoPago preference
}
```

### 3. Dual Invoice Creation

**PaymentProcessingService** (`app/Services/PaymentProcessingService.php`):

#### Detection Logic
```php
private function createInvoicesFromPayment(array $reference)
{
    $isMarketplace = !empty($reference['is_marketplace']);
    
    if ($isMarketplace) {
        return $this->createMarketplaceDualInvoices($reference);
    } else {
        return $this->createLocalProductInvoice($reference);
    }
}
```

#### Dual Invoice Creation
```php
private function createMarketplaceDualInvoices(array $reference): array
{
    // Calculate amounts
    $businessExpectedAmount = $originalPrice * (1 - $businessDiscount / 100) * $quantity;
    $platformMarkupAmount = $totalPaid - $businessExpectedAmount;
    
    // Create business invoice (uses existing rules)
    $businessInvoice = Invoice::create([
        'total_price' => $businessExpectedAmount,
        'invoice_id' => 'INV-BIZ-' . Str::upper(Str::random(8)),
        'buyer_person_id' => $buyerPersonId,
        'seller_person_id' => $sellerPersonId,
        'invoice_type' => 'local_product_purchase', // Existing rules
    ]);

    // Create platform markup invoice (uses new rules)
    $platformInvoice = Invoice::create([
        'total_price' => $platformMarkupAmount,
        'invoice_id' => 'INV-PLT-' . Str::upper(Str::random(8)),
        'buyer_person_id' => $buyerPersonId,
        'seller_person_id' => 1, // Platform person (Alfas)
        'invoice_type' => 'platform_markup_sale', // New rules
    ]);

    return [$businessInvoice, $platformInvoice];
}
```

### 4. Revenue Distribution

Each invoice triggers revenue distribution independently:

#### Business Invoice Distribution
- **Invoice Type**: `local_product_purchase`
- **Rules**: Uses existing revenue distribution rules
- **Amount**: Exact amount business would receive from local sale
- **Stakeholders**: Business, agencies, platform (based on existing rules)

#### Platform Markup Invoice Distribution
- **Invoice Type**: `platform_markup_sale`
- **Rules**: Uses new revenue distribution rules (admin configurable)
- **Amount**: Platform markup amount (difference between marketplace price and business expected)
- **Stakeholders**: Configurable via admin (platform, agencies, etc.)

## Example Marketplace Purchase

### Scenario
- **Original Product Price**: $1000
- **Business Discount**: 25% 
- **Platform Market Markup**: 50% (of discount)
- **Customer Pays**: $875

### Calculation
```
Business Expected Price = $1000 × (1 - 25%) = $750
Platform Discount Reduction = 25% × 50% = 12.5%
Marketplace Discount = 25% - 12.5% = 12.5%
Customer Price = $1000 × (1 - 12.5%) = $875
Platform Markup = $875 - $750 = $125
```

### Dual Invoices Created
1. **Business Invoice**: $750 (distributed via `local_product_purchase` rules)
2. **Platform Invoice**: $125 (distributed via `platform_markup_sale` rules)

## Revenue Distribution Rules Setup

### For Business Revenue (`local_product_purchase`)
Use existing rules or create new ones:
```
Invoice Type: local_product_purchase
Amount: Business expected amount
Example Rules:
- 70% → Business
- 20% → Platform  
- 10% → Local Agencies
```

### For Platform Markup (`platform_markup_sale`)
Create new rules for platform markup distribution:
```
Invoice Type: platform_markup_sale
Amount: Platform markup amount
Example Rules:
- 60% → Platform
- 25% → Regional Agencies
- 15% → Marketing Partners
```

## Admin Configuration

### Revenue Distribution Rules Interface

The admin can create separate rule sets for each invoice type:

**Business Revenue Rules** (`local_product_purchase`):
- Controls how business expected amount is distributed
- Can include business, platform, agencies, etc.
- Must sum to 100%

**Platform Markup Rules** (`platform_markup_sale`):
- Controls how platform markup is distributed  
- Completely configurable
- Must sum to 100%

### Invoice Types Available
- `direct_plan_purchase`: Direct plan purchases
- `local_product_purchase`: Local product purchases + business portion of marketplace
- `agency_plan_sale`: Agency plan sales
- `marketplace_product_purchase`: (Legacy - not used in dual system)
- `platform_markup_sale`: **NEW** - Platform markup portion of marketplace
- `host_plan_invitation`: Host plan invitations

## Database Changes

### No Migration Required
The dual invoice system uses existing database schema. New invoice type `platform_markup_sale` is handled via application logic and existing `invoice_type` enum validation.

## Benefits

### 1. **Intuitive Design**
- Two clear, separate invoices
- Each invoice uses simple, single-purpose rules
- No complex amount-type logic

### 2. **Business Clarity**
- Business always gets exactly what they expect
- Platform markup is completely transparent
- Clear audit trail for all revenue

### 3. **Administrative Flexibility**
- Platform can configure markup distribution independently
- Business revenue rules remain unchanged
- Can create complex distribution scenarios for platform markup

### 4. **System Integration**
- Works with existing revenue distribution system
- Uses established patterns and code paths
- Minimal changes to core functionality

## Testing Scenarios

### 1. **Local Product Purchase**
- Should create single invoice with `local_product_purchase` type
- Should use existing revenue distribution rules
- No changes to current behavior

### 2. **Marketplace Product Purchase**
- Should create two invoices:
  - Business invoice: `local_product_purchase` type
  - Platform invoice: `platform_markup_sale` type
- Should calculate amounts correctly
- Should trigger revenue distribution twice

### 3. **Revenue Distribution**
- Business invoice should distribute via existing rules
- Platform invoice should distribute via new rules
- Total distributed should equal marketplace purchase amount

### 4. **Admin Interface**
- Should allow creation of `platform_markup_sale` rules
- Should validate percentage sums to 100% per invoice type
- Should display both invoice types clearly

## Migration Guide

### For Existing Deployments

1. **Deploy Code Changes**
   - No database migrations required
   - All changes are application-level

2. **Create Platform Markup Rules**
   - Access Revenue Distribution Rules admin interface
   - Create rules for `platform_markup_sale` invoice type
   - Ensure percentages sum to 100%

3. **Test Marketplace Purchases**
   - Verify dual invoice creation
   - Confirm revenue distribution works correctly
   - Check admin reporting shows both invoices

### For New Deployments

1. **Set Up Revenue Distribution Rules**
   - Configure `local_product_purchase` rules for business revenue
   - Configure `platform_markup_sale` rules for platform markup
   - Ensure both rule sets sum to 100%

2. **Configure Market Markup**
   - Set `market_markup` percentage in Alfa Modules
   - This controls how much discount reduction the platform takes

## Files Changed

### Backend
- `app/Http/Controllers/MarketProductController.php`: Added marketplace MercadoPago endpoint
- `app/Http/Controllers/RevenueDistributionRuleController.php`: Added platform_markup_sale type
- `app/Services/PaymentProcessingService.php`: Implemented dual invoice creation
- `routes/api.php`: Added marketplace purchase route

### Frontend
- `resources/js/components/common/ProductItem.vue`: Added marketplace detection logic
- `resources/js/components/common/MarketProducts.vue`: Pass marketplace props
- `resources/js/services/api.js`: Added marketplace purchase API method
- `resources/js/components/dashboards/administrator-components/RevenueDistributionRulesTable.vue`: Added platform_markup_sale labels

### Documentation
- `DUAL_INVOICE_MARKETPLACE_SYSTEM.md`: This comprehensive documentation

## Support

For questions or issues with the dual invoice system:

1. **Revenue Distribution Issues**: Check that rules exist for both `local_product_purchase` and `platform_markup_sale` invoice types
2. **Marketplace Purchase Failures**: Verify that `market_markup` is configured in Alfa Modules
3. **Dual Invoice Not Created**: Check that `is_marketplace` flag is properly set in payment reference

The dual invoice system provides a clean, intuitive approach to marketplace revenue distribution while maintaining full backward compatibility with existing local product purchases.