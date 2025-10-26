# Amount-Source Revenue Distribution System

## Overview

The Amount-Source Revenue Distribution System is a revolutionary approach to marketplace revenue sharing that provides crystal-clear transparency by allowing different percentage rules to be applied to specific portions of an invoice amount.

Instead of applying all rules to the total invoice amount, this system allows administrators to create rules that target specific "pots" of money within each transaction.

## Core Concept

### Traditional Approach (Limited)
```
Invoice Total: $875
Rules apply to entire $875:
- 60% Platform = $525
- 30% Business = $262.50
- 10% Agents = $87.50
```

### Amount-Source Approach (Revolutionary)
```
Invoice Total: $875
├── Business Expected: $750
│   └── 100% → Business = $750
└── Platform Markup: $125
    ├── 70% → Platform = $87.50
    └── 30% → Local Agents = $37.50

Total Distributed: $875 ✅
```

## Available Amount Sources

| Amount Source | Description | Use Case |
|---------------|-------------|----------|
| `total_paid` | Full amount client paid | Simple transactions |
| `business_expected_price` | What business should receive | Marketplace business revenue |
| `platform_markup_amount` | Platform's markup portion | Marketplace platform revenue |
| `subtotal` | Amount before tax | Pre-tax distributions |
| `tax_amount` | Tax portion only | Tax-specific allocations |
| `business_discount_amount` | Original discount given | Discount-based incentives |
| `original_price` | Pre-discount price | Reference-based calculations |

## Marketplace Example Breakdown

### Scenario: Tourist buys discounted product from marketplace

**Product Details:**
- Original Price: $100
- Business Discount: 25% (Business expects $75)
- Platform Markup: 50% of discount (Platform takes $12.50)
- Final Client Price: $87.50

**Invoice Breakdown:**
```json
{
  "total_paid": 87.50,
  "original_price": 100.00,
  "business_discount_amount": 25.00,
  "business_expected_price": 75.00,
  "platform_markup_amount": 12.50,
  "marketplace_discount_amount": 12.50
}
```

**Revenue Distribution Rules:**

1. **Business Gets Their Expected Revenue**
   ```json
   {
     "amount_source": "business_expected_price",
     "receiver_role": "business",
     "percentage": 100,
     "result": "$75.00 to business"
   }
   ```

2. **Platform Gets Most of Markup**
   ```json
   {
     "amount_source": "platform_markup_amount", 
     "receiver_role": "platform",
     "percentage": 60,
     "result": "$7.50 to platform"
   }
   ```

3. **Local Agents Get Markup Share**
   ```json
   {
     "amount_source": "platform_markup_amount",
     "receiver_role": "agent", 
     "location_context": "client_location",
     "geographic_scope": "city",
     "percentage": 40,
     "result": "$5.00 to local agents"
   }
   ```

**Final Distribution:**
- Business: $75.00 (100% of what they expected)
- Platform: $7.50 (60% of $12.50 markup)  
- Local Agents: $5.00 (40% of $12.50 markup)
- **Total: $87.50** ✅

## Key Benefits

### 1. **Crystal Clear Transparency**
Each stakeholder knows exactly which "pot" their revenue comes from:
- Business always gets their expected amount
- Platform revenue comes from markup only
- Agents get geographical incentives from platform markup

### 2. **Flexible Business Models**
- **Local Sales**: 100% of total_paid using traditional rules
- **Marketplace Sales**: Split between business_expected_price and platform_markup_amount
- **Agency Sales**: Complex multi-party splits with geographic distribution
- **Tax Scenarios**: Separate rules for pre-tax vs tax amounts

### 3. **Accurate Financial Tracking**
- Complete audit trail of revenue sources
- Clear separation of business vs platform revenue
- Geographic revenue attribution for market analysis

### 4. **Validation & Integrity**
- Rules must sum to 100% per amount_source
- System validates all stakeholders get their fair share
- Automatic fallback and redistribution logic

## Configuration Examples

### Example 1: Simple Local Product Purchase
```json
{
  "invoice_type": "local_product_purchase",
  "amount_source": "total_paid",
  "rules": [
    {"receiver_role": "business", "percentage": 80},
    {"receiver_role": "platform", "percentage": 15}, 
    {"receiver_role": "agent", "percentage": 5}
  ]
}
```

### Example 2: Complex Marketplace Purchase
```json
{
  "invoice_type": "marketplace_product_purchase",
  "business_rules": {
    "amount_source": "business_expected_price",
    "rules": [{"receiver_role": "business", "percentage": 100}]
  },
  "platform_rules": {
    "amount_source": "platform_markup_amount", 
    "rules": [
      {"receiver_role": "platform", "percentage": 70},
      {"receiver_role": "agent", "percentage": 30, "geographic": true}
    ]
  }
}
```

### Example 3: Tax-Aware Distribution
```json
{
  "invoice_type": "agency_plan_sale",
  "subtotal_rules": {
    "amount_source": "subtotal",
    "rules": [
      {"receiver_role": "agent", "percentage": 50},
      {"receiver_role": "platform", "percentage": 50}
    ]
  },
  "tax_rules": {
    "amount_source": "tax_amount",
    "rules": [{"receiver_role": "platform", "percentage": 100}]
  }
}
```

## Technical Implementation

### Database Schema
```sql
-- Enhanced invoices table with financial breakdown
ALTER TABLE invoices ADD COLUMN business_expected_price DECIMAL(10,2);
ALTER TABLE invoices ADD COLUMN platform_markup_amount DECIMAL(10,2);
-- ... other amount source fields

-- Revenue distribution rules with amount_source
ALTER TABLE revenue_distribution_rules ADD COLUMN amount_source ENUM(...);
```

### Service Logic
```php
// Group rules by amount_source for processing
$rulesGroupedByAmountSource = RevenueDistributionRule::getRulesGroupedByAmountSource($invoiceType, $alfaModuleId);

foreach ($rulesGroupedByAmountSource as $amountSource => $rules) {
    $baseAmount = $rules->first()->getAmountFromInvoice($invoice);
    // Process rules for this specific amount source
    // Ensures 100% distribution per amount source
}
```

### Admin Interface
- Dropdown to select amount_source when creating rules
- Clear labels and examples for each amount source  
- Validation that percentages sum to 100% per amount_source
- Visual indication of which amount source each rule targets

## Migration Guide

### For Existing Installations

1. **Run Migrations**
   ```bash
   php artisan migrate
   ```

2. **Update Existing Rules**
   - All existing rules get `amount_source = 'total_paid'` (backward compatible)
   - No functionality changes for existing transactions

3. **Configure New Marketplace Rules**
   - Create rules with `amount_source = 'business_expected_price'`
   - Create rules with `amount_source = 'platform_markup_amount'`
   - Ensure percentages sum to 100% per amount_source

### For New Installations
- System comes pre-configured with sensible defaults
- Example rules provided for common scenarios
- Admin interface guides proper rule creation

## Best Practices

### 1. **Rule Organization**
- Group rules by amount_source for clarity
- Use descriptive receiver_role names
- Document business logic in rule descriptions

### 2. **Validation**
- Always ensure rules sum to 100% per amount_source
- Test with real transaction scenarios
- Monitor revenue distribution reports

### 3. **Geographic Rules**
- Use geographic distribution for local market incentives
- Provide fallback rules when no local stakeholders found
- Consider state/city level distribution based on market density

### 4. **Marketplace Setup**
- Business expected price: Usually 100% to business
- Platform markup: Split between platform and geographic incentives
- Consider platform operational costs in markup percentage

## Conclusion

The Amount-Source Revenue Distribution System transforms marketplace revenue sharing from a single-pool model to a multi-pool transparency model. This enables sophisticated business models while maintaining clear stakeholder understanding of revenue sources.

This system scales from simple local transactions to complex international marketplace scenarios, providing the flexibility needed for modern multi-party commerce platforms.