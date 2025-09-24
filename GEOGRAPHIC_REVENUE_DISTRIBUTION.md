# Geographic Revenue Distribution System

## Overview

The enhanced revenue distribution system now supports **dual-location revenue splitting** for direct plan purchases and **marketplace agency revenue** for expired discount sales. This implements the business requirement where revenue is split between parties in different geographic locations.

## Key Features

### 1. Dual-Location Revenue Distribution

When a client buys a savings plan directly (not via agency invitation), revenue is split using **two geographic references**:

- **Client Location**: Where the client lives → Revenue goes to agencies in this area
- **Plan Location**: Where the plan will be used → Revenue goes to businesses in this area

### 2. Marketplace Agency Revenue

Agencies receive revenue from the global marketplace when users resell unused discounts that originally came from expired plans.

## Database Schema Enhancements

### New Fields in `revenue_distribution_rules`

```sql
-- Geographic context fields
location_context VARCHAR(255) NULL,        -- 'client_location', 'plan_location', 'product_location'
geographic_scope VARCHAR(255) NULL,        -- 'city', 'state', 'country'  
requires_geographic_match BOOLEAN DEFAULT 0, -- Whether geographic matching is required
```

### Updated Unique Constraint

```sql
UNIQUE KEY unique_rule_combination_geo (invoice_type, alfa_module_id, receiver_role, location_context)
```

## Revenue Distribution Rules

### Direct Plan Purchase (Enhanced)

| Receiver Role | Location Context | Geographic Scope | Percentage | Description |
|---------------|------------------|------------------|------------|-------------|
| `agent` | `client_location` | `city` | 30% | Agencies where client lives |
| `business` | `plan_location` | `city` | 40% | Businesses where plan is used |
| `platform` | `null` | `null` | 30% | Platform commission |

**Total: 100%**

### Marketplace Sale (Enhanced)

| Receiver Role | Location Context | Geographic Scope | Percentage | Description |
|---------------|------------------|------------------|------------|-------------|
| `reseller` | `null` | `null` | 55% | Original discount owner |
| `business` | `null` | `null` | 20% | Original business |
| `marketplace_agent` | `client_location` | `city` | 15% | **Agencies in buyer's location** |
| `platform` | `null` | `null` | 10% | Platform commission |

**Total: 100%**

## How It Works

### 1. Direct Plan Purchase Flow

```php
// When client buys plan directly from platform
if ($invoice->invoice_type === 'plan_purchase' && $this->isDirectPlanPurchase($invoice)) {
    
    // Get both locations
    $clientLocation = $this->getClientLocation($invoice);  // Where client lives
    $planLocation = $this->getPlanLocation($invoice);      // Where plan is used
    
    // Apply geographic rules
    $clientRules = getRulesFor('plan_purchase', $alfaModuleId, 'client_location');
    $planRules = getRulesFor('plan_purchase', $alfaModuleId, 'plan_location');
    
    // Distribute to agencies in client location
    foreach ($clientRules as $rule) {
        $agencyPersonId = findAgencyInLocation($clientLocation, $rule->geographic_scope);
        // Create distribution...
    }
    
    // Distribute to businesses in plan location  
    foreach ($planRules as $rule) {
        $businessPersonId = findBusinessInLocation($planLocation, $rule->geographic_scope);
        // Create distribution...
    }
}
```

### 2. Geographic Receiver Resolution

#### Finding Agencies by Location
```php
private function findAgencyInLocation($location, $geographicScope)
{
    $query = DB::table('people')
        ->join('agencies', 'people.agency_id', '=', 'agencies.id')
        ->where('people.agency_id', '>', 0);

    switch ($geographicScope) {
        case 'city':
            $query->where('agencies.city_id', $location['city_id']);
            break;
        case 'state':
            $query->where('agencies.state_id', $location['state_id']);
            break;
        case 'country':
            $query->where('agencies.country_id', $location['country_id']);
            break;
    }

    return $query->select('people.id')->first()?->id;
}
```

#### Finding Businesses by Location
```php
private function findBusinessInLocation($location, $geographicScope, $invoice)
{
    $query = DB::table('people')
        ->join('businesses', 'people.business_id', '=', 'businesses.id')
        ->where('people.business_id', '>', 0);

    // Apply geographic filtering same as agencies
    // Return first available business person
}
```

### 3. Location Context Types

| Context | Description | Usage |
|---------|-------------|-------|
| `client_location` | Where the client/buyer lives | Agency revenue for direct purchases |
| `plan_location` | Where the plan will be used | Business revenue for direct purchases |
| `product_location` | Where the product/service is provided | Product-specific distributions |
| `null` | No geographic context | Platform, standard roles |

## API Usage

### Enhanced Rule Retrieval

```php
// Get all geographic rules for an invoice type
$allRules = RevenueDistributionRule::getGeographicRulesFor('plan_purchase', $alfaModuleId);

// Get rules for specific location context
$clientRules = RevenueDistributionRule::getRulesFor('plan_purchase', $alfaModuleId, 'client_location');
$planRules = RevenueDistributionRule::getRulesFor('plan_purchase', $alfaModuleId, 'plan_location');
```

### Creating Geographic Rules

```php
// Rule for agencies in client's location
RevenueDistributionRule::create([
    'invoice_type' => 'plan_purchase',
    'alfa_module_id' => 1, // Tourism module
    'receiver_role' => 'agent',
    'location_context' => 'client_location',
    'geographic_scope' => 'city',
    'requires_geographic_match' => true,
    'percentage' => 35.00,
    'is_global_default' => false,
]);

// Rule for businesses in plan's location
RevenueDistributionRule::create([
    'invoice_type' => 'plan_purchase',
    'alfa_module_id' => 1,
    'receiver_role' => 'business', 
    'location_context' => 'plan_location',
    'geographic_scope' => 'city',
    'requires_geographic_match' => true,
    'percentage' => 35.00,
    'is_global_default' => false,
]);
```

## Business Logic Examples

### Scenario 1: Tourist from Madrid buys Barcelona plan

```
Client Location: Madrid (city_id: 1)
Plan Location: Barcelona (city_id: 2)
Invoice Total: €100

Distribution:
- 30% (€30) → Agencies in Madrid
- 40% (€40) → Businesses in Barcelona  
- 30% (€30) → Platform
```

### Scenario 2: User from Rome sells unused Barcelona discount

```
Buyer Location: Berlin (city_id: 3)
Original Plan Location: Barcelona (city_id: 2)
Marketplace Sale: €20

Distribution:
- 55% (€11) → Original discount owner in Rome
- 20% (€4) → Original business in Barcelona
- 15% (€3) → Agencies in Berlin (buyer's location)
- 10% (€2) → Platform
```

## Migration & Setup

### 1. Run Migration
```bash
php artisan migrate
```

### 2. Seed Geographic Rules
```bash
php artisan db:seed --class=RevenueDistributionRuleSeeder
```

### 3. Verify Setup
```php
// Check geographic rules exist
$rules = RevenueDistributionRule::getGeographicRulesFor('plan_purchase');
echo "Geographic plan rules: " . $rules->count();

// Validate percentages
$valid = RevenueDistributionRule::validatePercentageSum('plan_purchase');
echo $valid ? "Valid rules" : "Invalid percentages";
```

## Advanced Features

### Module-Specific Geographic Rules

Geographic rules can be module-specific, allowing different revenue splits per industry:

```php
// Tourism module: Higher business percentage
RevenueDistributionRule::create([
    'invoice_type' => 'plan_purchase',
    'alfa_module_id' => 1, // Tourism
    'receiver_role' => 'business',
    'location_context' => 'plan_location', 
    'percentage' => 50.00, // Higher than default 40%
]);

// Cosmetics module: Higher agency percentage
RevenueDistributionRule::create([
    'invoice_type' => 'plan_purchase',
    'alfa_module_id' => 2, // Cosmetics
    'receiver_role' => 'agent',
    'location_context' => 'client_location',
    'percentage' => 40.00, // Higher than default 30%
]);
```

### Geographic Scope Fallback

If no entities are found at the specified scope, the system can be enhanced to fall back:
- `city` → `state` → `country` → `platform`

### Load Balancing

The current implementation selects the first available agency/business. This can be enhanced with:
- Round-robin distribution
- Weighted distribution based on performance
- Random selection
- Geographic proximity scoring

## Validation & Error Handling

### Rule Validation
- Percentages must sum to 100% per invoice type + module combination
- Geographic rules require valid location_context values
- geographic_scope must be valid ('city', 'state', 'country')

### Runtime Validation
- If no geographic entities found, falls back to standard distribution
- Logs warnings for missing geographic matches
- Validates location data availability before applying geographic rules

## Testing

```php
// Test geographic rule retrieval
$rules = RevenueDistributionRule::getGeographicRulesFor('plan_purchase');
$this->assertCount(3, $rules);
$this->assertEquals(100, $rules->sum('percentage'));

// Test location-specific rules
$clientRules = RevenueDistributionRule::getRulesFor('plan_purchase', null, 'client_location');
$this->assertEquals('agent', $clientRules->first()->receiver_role);
```

## Future Enhancements

### 1. Advanced Geographic Matching
- Distance-based agency selection
- Multi-city coverage areas
- Regional partnership networks

### 2. Dynamic Percentage Adjustment  
- Seasonal location popularity adjustments
- Performance-based percentage modifications
- Market demand-based distribution

### 3. Enhanced Reporting
- Geographic revenue reports
- Location-based performance analytics
- Cross-location revenue flow analysis

---

This enhanced system provides the flexibility to handle complex geographic revenue distribution while maintaining the simplicity and reliability of the base revenue distribution framework.