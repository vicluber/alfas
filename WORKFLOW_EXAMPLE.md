# Revenue Distribution Workflow Example

## Scenario: Agency Users Selling Plans

### Setup
- **Tourism Agency User**: alfa_module_id = 1, commission = 25%
- **Cosmetics Agency User**: alfa_module_id = 2, commission = 50%  
- **Plan Price**: $100

### Step-by-Step Workflow

## Case 1: Tourism Agency Sale

### 1. Agency User Creates Plan Invitation
```php
// Tourism agency user (id: 5) invites client (id: 10) to buy plan
$invoice = Invoice::create([
    'total_price' => 100.00,
    'invoice_type' => 'agency_sale',
    'buyer_person_id' => 10,    // Client receiving invitation
    'seller_person_id' => 5,    // Tourism agency user
]);
```

### 2. System Determines Module (Automatic)
```php
// RevenueDistributionService::getAlfaModuleId()
$sellerPerson = Person::find(5);
$sellerUser = $sellerPerson->user;
$alfaModuleId = $sellerUser->alfa_module_id; // = 1 (tourism)
```

### 3. Rule Resolution (Automatic)
```php
// RevenueDistributionRule::getRulesFor('agency_sale', 1)

// System looks for: invoice_type='agency_sale' + alfa_module_id=1
// Finds tourism-specific rules:
[
    { receiver_role: 'agent', percentage: 25.00, alfa_module_id: 1 },
    { receiver_role: 'platform', percentage: 75.00, alfa_module_id: 1 }
]
```

### 4. Revenue Distribution Created (Automatic)
```sql
-- revenue_distributions table
INSERT INTO revenue_distributions VALUES
(1, 123, rule_id_1, 5, 'agent', 25.00, 25.00, 'pending', NULL),     -- $25 to tourism agent
(2, 123, rule_id_2, 1, 'platform', 75.00, 75.00, 'pending', NULL); -- $75 to platform
```

### 5. Result
```
Tourism Agency Sale ($100)
├── Agent (Person ID 5): $25 (25%)
└── Platform (Person ID 1): $75 (75%)
```

---

## Case 2: Cosmetics Agency Sale

### 1. Agency User Creates Plan Invitation
```php
// Cosmetics agency user (id: 8) invites client (id: 12) to buy plan
$invoice = Invoice::create([
    'total_price' => 100.00,
    'invoice_type' => 'agency_sale',
    'buyer_person_id' => 12,    // Client receiving invitation
    'seller_person_id' => 8,    // Cosmetics agency user
]);
```

### 2. System Determines Module (Automatic)
```php
$sellerPerson = Person::find(8);
$sellerUser = $sellerPerson->user;
$alfaModuleId = $sellerUser->alfa_module_id; // = 2 (cosmetics)
```

### 3. Rule Resolution (Automatic)
```php
// RevenueDistributionRule::getRulesFor('agency_sale', 2)

// System looks for: invoice_type='agency_sale' + alfa_module_id=2
// Finds cosmetics-specific rules:
[
    { receiver_role: 'agent', percentage: 50.00, alfa_module_id: 2 },
    { receiver_role: 'platform', percentage: 50.00, alfa_module_id: 2 }
]
```

### 4. Revenue Distribution Created (Automatic)
```sql
-- revenue_distributions table
INSERT INTO revenue_distributions VALUES
(3, 124, rule_id_3, 8, 'agent', 50.00, 50.00, 'pending', NULL),     -- $50 to cosmetics agent
(4, 124, rule_id_4, 1, 'platform', 50.00, 50.00, 'pending', NULL); -- $50 to platform
```

### 5. Result
```
Cosmetics Agency Sale ($100)
├── Agent (Person ID 8): $50 (50%)
└── Platform (Person ID 1): $50 (50%)
```

---

## Case 3: Fallback to Global Default

### If Agency User Has No Module or Unknown Module
```php
// Agency user with alfa_module_id = 3 (not tourism or cosmetics)
$invoice = Invoice::create([
    'total_price' => 100.00,
    'invoice_type' => 'agency_sale',
    'seller_person_id' => 15,    // User with alfa_module_id = 3
]);

// System looks for: invoice_type='agency_sale' + alfa_module_id=3
// No module-specific rules found
// Falls back to global defaults:
[
    { receiver_role: 'agent', percentage: 30.00, is_global_default: true },
    { receiver_role: 'platform', percentage: 70.00, is_global_default: true }
]

// Result: $30 agent, $70 platform (global default)
```

## Key Points

### ✅ Automatic Module Detection
- System automatically detects agency user's alfa_module_id
- No manual configuration needed per transaction

### ✅ Rule Priority
1. **First**: Look for module-specific rules (alfa_module_id = X)
2. **Fallback**: Use global defaults (alfa_module_id = NULL)

### ✅ Flexible Commission Structure
- Tourism agencies: 25% commission
- Cosmetics agencies: 50% commission  
- Other modules: 30% commission (global default)

### ✅ Complete Automation
- Revenue distribution happens automatically via `Invoice::booted()`
- No additional code needed in controllers or services
- System validates percentages sum to 100% per rule group

## Database State After Implementation

### Revenue Distribution Rules
```sql
-- Global Defaults (fallback)
invoice_type='agency_sale', alfa_module_id=NULL, receiver_role='agent', percentage=30.00
invoice_type='agency_sale', alfa_module_id=NULL, receiver_role='platform', percentage=70.00

-- Tourism Override (25% commission)
invoice_type='agency_sale', alfa_module_id=1, receiver_role='agent', percentage=25.00
invoice_type='agency_sale', alfa_module_id=1, receiver_role='platform', percentage=75.00

-- Cosmetics Override (50% commission)  
invoice_type='agency_sale', alfa_module_id=2, receiver_role='agent', percentage=50.00
invoice_type='agency_sale', alfa_module_id=2, receiver_role='platform', percentage=50.00
```

This system provides complete flexibility while maintaining simplicity and automatic operation.