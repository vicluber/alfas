# Revenue Distribution System - Alfas Project

## Overview

The Revenue Distribution System automatically splits transaction amounts between different parties based on configurable percentage rules. When an invoice is created, the system determines the appropriate distribution rules and creates revenue distribution records for each receiver.

## Key Concepts

### Transaction Types (invoice_type)
- **`plan_purchase`**: User buys plan directly from platform
- **`product_purchase`**: User buys discounted product from business  
- **`agency_sale`**: Agency sells plan to client
- **`marketplace_sale`**: User buys resold discount

### Receiver Roles
- **`platform`**: Alfas platform (Person ID 1)
- **`business`**: Business owner providing the product/service
- **`agent`**: Agency representative making the sale
- **`reseller`**: Original discount owner in marketplace
- **`host`**: Accommodation partner (future use)

### Alfa Module Segmentation
- Rules can be **global defaults** (alfa_module_id = null) or **module-specific**
- Module-specific rules override global defaults
- Enables different revenue splits by region/industry

## Database Schema

### revenue_distribution_rules
Defines percentage splits for each invoice_type + alfa_module_id + receiver_role combination.

```sql
CREATE TABLE revenue_distribution_rules (
    id BIGINT PRIMARY KEY,
    invoice_type VARCHAR(255),           -- plan_purchase, product_purchase, etc.
    alfa_module_id BIGINT NULL,          -- NULL for global defaults
    receiver_role VARCHAR(255),          -- business, agent, platform, etc.
    percentage DECIMAL(5,2),             -- 0.00 to 100.00
    is_global_default BOOLEAN DEFAULT 0, -- true when alfa_module_id is null
    created_at TIMESTAMP,
    updated_at TIMESTAMP,
    
    UNIQUE KEY unique_rule_combination (invoice_type, alfa_module_id, receiver_role),
    KEY idx_lookup (invoice_type, alfa_module_id),
    KEY idx_defaults (invoice_type, is_global_default)
);
```

### revenue_distributions  
Tracks actual revenue splits for each invoice.

```sql
CREATE TABLE revenue_distributions (
    id BIGINT PRIMARY KEY,
    invoice_id BIGINT,                      -- Links to invoices table
    revenue_distribution_rule_id BIGINT,    -- Rule that was applied
    receiver_person_id BIGINT NULL,         -- Who receives the money
    receiver_role VARCHAR(255),             -- business, agent, platform, etc.
    percentage DECIMAL(5,2),                -- Percentage from rule (copied)
    amount DECIMAL(10,2),                   -- Calculated amount
    status VARCHAR(255) DEFAULT 'pending',  -- pending, processed, failed
    processed_at TIMESTAMP NULL,
    created_at TIMESTAMP,
    updated_at TIMESTAMP,
    
    KEY idx_invoice (invoice_id),
    KEY idx_receiver (receiver_person_id),
    KEY idx_status (status)
);
```

## How It Works

### 1. Rule Resolution
When an invoice is created, the system:

1. **Determines alfa_module_id** from the associated entity:
   - Plan invoices: `plan.alfa_module_id`
   - Product invoices: `product.alfa_module_id` 
   - Direct purchases: `buyer.user.alfa_module_id`

2. **Loads distribution rules**:
   - First tries module-specific rules for the invoice_type + alfa_module_id
   - Falls back to global defaults if no module-specific rules exist

3. **Validates percentages sum to 100%**

### 2. Receiver Resolution
The system determines who receives money based on receiver_role:

- **`platform`**: Always Person ID 1 (Alfas company)
- **`business`**: First person associated with the product's business
- **`agent`**: The seller_person_id from the invoice
- **`reseller`**: The seller_person_id (marketplace context)
- **`host`**: Future accommodation partnerships

### 3. Automatic Distribution
Revenue distributions are created automatically when invoices are created via the `Invoice::booted()` method.

## Default Rules (Seeded)

### Plan Purchase (100% to platform)
- Platform: 100%

### Product Purchase (90% business, 10% platform)
- Business: 90%
- Platform: 10%

### Agency Sale (30% agent, 70% platform)  
- Agent: 30%
- Platform: 70%

### Marketplace Sale (70% reseller, 20% business, 10% platform)
- Reseller: 70%
- Business: 20% 
- Platform: 10%

## Usage Examples

### Creating Custom Rules
```php
// Module-specific product purchase rules
RevenueDistributionRule::create([
    'invoice_type' => 'product_purchase',
    'alfa_module_id' => 2, // Tourism module
    'receiver_role' => 'business',
    'percentage' => 85.00,
    'is_global_default' => false,
]);

RevenueDistributionRule::create([
    'invoice_type' => 'product_purchase', 
    'alfa_module_id' => 2,
    'receiver_role' => 'platform',
    'percentage' => 15.00,
    'is_global_default' => false,
]);
```

### Checking Distribution
```php
$invoice = Invoice::find(1);

// Check if distribution was created
if ($invoice->hasRevenueDistribution()) {
    // Get distribution summary
    $summary = $invoice->getDistributionSummary();
    
    echo "Total: {$summary['total_amount']}\n";
    foreach ($summary['distributions'] as $dist) {
        echo "{$dist['role']}: {$dist['percentage']}% = {$dist['amount']}\n";
    }
}
```

### Manual Distribution
```php
use App\Services\RevenueDistributionService;

$service = new RevenueDistributionService();

// Distribute revenue for specific invoice
$success = $service->distributeRevenue($invoice);

// Process pending distributions
$service->processPendingDistributions();
```

## Installation & Setup

### 1. Run Migrations
```bash
php artisan migrate
```

### 2. Seed Default Rules
```bash
php artisan db:seed --class=RevenueDistributionRuleSeeder
```

### 3. Verify Setup
```php
// Check that global defaults exist
$rules = RevenueDistributionRule::globalDefaults()->get();
echo "Global rules count: " . $rules->count();

// Verify percentages sum to 100
$valid = RevenueDistributionRule::validatePercentageSum('product_purchase');
echo $valid ? "Valid rules" : "Invalid percentages";
```

## Key Features

### ✅ Automatic Distribution
- Revenue splits created automatically when invoices are created
- No manual intervention required

### ✅ Flexible Rules
- Global defaults with module-specific overrides
- Easy to add new transaction types and receiver roles

### ✅ Validation
- Ensures percentages sum to 100% per rule group
- Validates rule uniqueness

### ✅ Audit Trail
- Complete tracking of all revenue distributions
- Status tracking (pending, processed, failed)

### ✅ Integration Ready
- Service pattern ready for payment processor integration
- Status management for processing workflows

## Configuration Management

### Adding New Transaction Types
1. Add new `invoice_type` value in rules
2. Create corresponding rules with receiver roles
3. Update `RevenueDistributionService::getReceiverPersonId()` if needed

### Adding New Receiver Roles
1. Add role to distribution rules
2. Update `getReceiverPersonId()` method to handle role resolution
3. Consider adding validation rules

### Module-Specific Rules
Module-specific rules automatically override global defaults:

```php
// This will be used instead of global defaults for alfa_module_id = 3
RevenueDistributionRule::create([
    'invoice_type' => 'product_purchase',
    'alfa_module_id' => 3,
    'receiver_role' => 'business', 
    'percentage' => 95.00,
]);
```

## Future Enhancements

### Payment Processing Integration
The system is designed to integrate with payment processors:

```php
// In RevenueDistributionService::processDistribution()
// - MercadoPago transfers
// - Bank transfers  
// - Wallet credits
// - Cryptocurrency payments
```

### Advanced Conditions
Extend rules to support:
- Geographic conditions (city_id, state_id)
- Acquisition method conditions (direct vs invitation)
- Time-based rules (seasonal adjustments)
- Volume-based tiers

### Reporting & Analytics
- Revenue distribution reports by period
- Receiver earnings statements
- Platform commission tracking
- Module performance analysis

## Troubleshooting

### No Rules Found
If no distribution rules are found:
1. Check that seeders have been run
2. Verify alfa_module_id resolution is working
3. Ensure global defaults exist for the invoice_type

### Percentages Don't Sum to 100%
```php
// Check rule validity
$isValid = RevenueDistributionRule::validatePercentageSum('product_purchase', $moduleId);
if (!$isValid) {
    // Fix rules or add missing roles
}
```

### Distribution Not Created
Check Laravel logs for errors in the `Invoice::booted()` method or `RevenueDistributionService`.

---

This system provides a solid foundation for revenue distribution that can grow with the platform's needs while maintaining simplicity and reliability.