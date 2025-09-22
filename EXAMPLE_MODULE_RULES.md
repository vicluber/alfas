# Module-Specific Revenue Rules Example

## Scenario: Agency Plan Sales with Different Commission Rates

### Business Case
- **Tourism Agency Users**: Earn 25% commission on plan sales
- **Cosmetics Agency Users**: Earn 50% commission on plan sales

### Current System Support

Our revenue distribution system handles this automatically through **module-specific rule overrides**.

## Database Structure

### Alfa Modules (Existing)
```sql
id | name      
---|----------
1  | tourism   
2  | cosmetics 
```

### Revenue Distribution Rules (Enhanced)
```sql
-- Global Default (fallback for any other modules)
invoice_type='agency_sale', alfa_module_id=NULL, receiver_role='agent', percentage=30.00
invoice_type='agency_sale', alfa_module_id=NULL, receiver_role='platform', percentage=70.00

-- Tourism Module Override (25% commission)
invoice_type='agency_sale', alfa_module_id=1, receiver_role='agent', percentage=25.00
invoice_type='agency_sale', alfa_module_id=1, receiver_role='platform', percentage=75.00

-- Cosmetics Module Override (50% commission)
invoice_type='agency_sale', alfa_module_id=2, receiver_role='agent', percentage=50.00
invoice_type='agency_sale', alfa_module_id=2, receiver_role='platform', percentage=50.00
```

## Rule Resolution Logic

When an agency user creates a plan invitation (invoice), the system:

1. **Identifies the Agency's Module**:
   ```php
   // From seller_person_id -> User -> alfa_module_id
   $agencyUser = $invoice->sellerPerson->user;
   $alfaModuleId = $agencyUser->alfa_module_id; // 1 (tourism) or 2 (cosmetics)
   ```

2. **Loads Module-Specific Rules**:
   ```php
   // Looks for: invoice_type='agency_sale' + alfa_module_id=1 or 2
   $rules = RevenueDistributionRule::getRulesFor('agency_sale', $alfaModuleId);
   ```

3. **Creates Distribution**:
   ```php
   // Tourism agency (alfa_module_id = 1)
   // Creates: 25% to agent, 75% to platform
   
   // Cosmetics agency (alfa_module_id = 2)  
   // Creates: 50% to agent, 50% to platform
   ```

## Example Workflow

### Tourism Agency Sale ($100 plan)
```
Agency User (tourism module) sells plan → Invoice created
├── invoice_type: 'agency_sale'
├── alfa_module_id: 1 (from agency user)
├── total_price: $100
└── Revenue Distribution:
    ├── Agent (Tourism): $25 (25%)
    └── Platform: $75 (75%)
```

### Cosmetics Agency Sale ($100 plan)
```
Agency User (cosmetics module) sells plan → Invoice created
├── invoice_type: 'agency_sale'
├── alfa_module_id: 2 (from agency user)
├── total_price: $100
└── Revenue Distribution:
    ├── Agent (Cosmetics): $50 (50%)
    └── Platform: $50 (50%)
```

## Implementation Steps

### 1. Add Module-Specific Rules to Seeder
```php
// In RevenueDistributionRuleSeeder.php - add after global defaults

// Tourism Agency Rules (25% commission)
RevenueDistributionRule::create([
    'invoice_type' => 'agency_sale',
    'alfa_module_id' => 1, // tourism
    'receiver_role' => 'agent',
    'percentage' => 25.00,
    'is_global_default' => false,
]);

RevenueDistributionRule::create([
    'invoice_type' => 'agency_sale',
    'alfa_module_id' => 1, // tourism
    'receiver_role' => 'platform',
    'percentage' => 75.00,
    'is_global_default' => false,
]);

// Cosmetics Agency Rules (50% commission)
RevenueDistributionRule::create([
    'invoice_type' => 'agency_sale',
    'alfa_module_id' => 2, // cosmetics
    'receiver_role' => 'agent',
    'percentage' => 50.00,
    'is_global_default' => false,
]);

RevenueDistributionRule::create([
    'invoice_type' => 'agency_sale',
    'alfa_module_id' => 2, // cosmetics
    'receiver_role' => 'platform',
    'percentage' => 50.00,
    'is_global_default' => false,
]);
```

### 2. The System Works Automatically

No code changes needed! The existing `RevenueDistributionService` already:
- ✅ Detects alfa_module_id from the selling agency user
- ✅ Looks for module-specific rules first
- ✅ Falls back to global defaults if no module rules exist
- ✅ Creates revenue distributions automatically when invoices are created

## Validation

The system validates that percentages sum to 100% per rule group:

```php
// Tourism rules validation
RevenueDistributionRule::validatePercentageSum('agency_sale', 1); // true (25 + 75 = 100)

// Cosmetics rules validation  
RevenueDistributionRule::validatePercentageSum('agency_sale', 2); // true (50 + 50 = 100)
```

## Future Extensibility

This pattern works for any combination:
- Different modules can have different commission structures
- New modules automatically use global defaults until specific rules are added
- Other transaction types (product_purchase, marketplace_sale) can also have module-specific rules

The system is designed to be completely flexible while maintaining simplicity.