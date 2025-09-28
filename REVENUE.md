This is how revenue is probably NOT working right now:

Revenue Distribution Rules and Revenue Records - Technical Implementation

  Revenue Distribution Rules (revenue_distribution_rules table)

  Rule Definition Structure

  Each rule in the system defines one slice of revenue distribution for a specific scenario. Rules are granular and specific, with the following key attributes:

  Core Rule Attributes

  [
      'invoice_type' => 'plan_purchase',        // What type of transaction
      'alfa_module_id' => 1,                    // Which module (Tourism=1, Cosmetics=2, null=global)
      'receiver_role' => 'agent',               // Who gets the money
      'location_context' => 'client_location',  // Which location determines the recipient
      'geographic_scope' => 'city',             // How precise the location matching
      'requires_geographic_match' => true,      // Must find stakeholder in location
      'percentage' => 25.00,                    // What percentage of total invoice
      'is_global_default' => false              // Is this a fallback rule
  ]

  Rule Resolution Hierarchy

  1. Module-Specific Rules Take Absolute Priority

  // For Tourism plan purchase, system looks for:
  RevenueDistributionRule::where('invoice_type', 'plan_purchase')
      ->where('alfa_module_id', 1)  // Tourism specific
      ->where('is_global_default', false)
      ->get();

  // If found, these rules are used. Global defaults are IGNORED.

  2. Global Default Fallback

  // Only if NO module-specific rules exist:
  RevenueDistributionRule::where('invoice_type', 'plan_purchase')
      ->whereNull('alfa_module_id')
      ->where('is_global_default', true)
      ->get();

  Geographic Context Resolution

  Location Context Types

  - client_location: Use buyer's registered address
  - plan_location: Use plan's destination city
  - product_location: Use business's location
  - null: No geographic matching (platform revenue)

  Geographic Scope Precision

  - city: Exact city match required
  - state: State/province level matching
  - country: Country level matching

  Rule Validation System

  Percentage Sum Validation

  // For every invoice_type + alfa_module_id combination:
  $rules = RevenueDistributionRule::getRulesFor('plan_purchase', 1);
  $totalPercentage = $rules->sum('percentage');

  if ($totalPercentage != 100) {
      throw new Exception("Rules don't sum to 100%");
  }

  Complete Rule Set Examples

  Tourism Plan Purchase Rules (alfa_module_id = 1):
  // Rule 1: 25% to agencies in client location
  [
      'invoice_type' => 'plan_purchase',
      'alfa_module_id' => 1,
      'receiver_role' => 'agent',
      'location_context' => 'client_location',
      'geographic_scope' => 'city',
      'percentage' => 25.00
  ]

  // Rule 2: 25% to businesses in plan location  
  [
      'invoice_type' => 'plan_purchase',
      'alfa_module_id' => 1,
      'receiver_role' => 'business',
      'location_context' => 'plan_location',
      'geographic_scope' => 'city',
      'percentage' => 25.00
  ]

  // Rule 3: 50% to platform
  [
      'invoice_type' => 'plan_purchase',
      'alfa_module_id' => 1,
      'receiver_role' => 'platform',
      'location_context' => null,
      'percentage' => 50.00
  ]

  Revenue Distribution Records (revenue_distributions table)

  Revenue Record Structure

  For each rule that applies to an invoice, a revenue distribution record is created:

  [
      'invoice_id' => 21,                       // Links to the purchase
      'revenue_distribution_rule_id' => 15,    // Which rule created this distribution
      'receiver_person_id' => 45,              // Who gets the money (specific person)
      'receiver_role' => 'agent',              // What role they represent
      'percentage' => 25.00,                   // What percentage of invoice
      'amount' => 7.50,                        // Actual dollar amount (invoice_total * percentage / 100)
      'status' => 'pending'                    // Payment status (pending, processed, failed)
  ]

  Revenue Creation Process

  Step-by-Step Distribution Creation

  1. Rule Retrieval
  $rules = RevenueDistributionRule::getGeographicRulesFor($invoiceType, $alfaModuleId);
  // Returns all rules for this transaction type + module

  2. Geographic Location Resolution
  $clientLocation = [
      'city_id' => 4634,      // Buenos Aires
      'state_id' => 20,       // Buenos Aires Province  
      'country_id' => 1       // Argentina
  ];

  $planLocation = [
      'city_id' => 12451,     // San Carlos de Bariloche
      'state_id' => 22,       // Rio Negro Province
      'country_id' => 1       // Argentina
  ];

  3. Recipient Resolution for Each Rule
  foreach ($rules as $rule) {
      $receiverPersonId = $this->getGeographicReceiverPersonId(
          $invoice,
          $rule,
          $clientLocation,
          $planLocation
      );

      // Creates revenue_distributions record
  }

  Recipient Resolution Logic

  Platform Recipients (receiver_role = 'platform')

  case 'platform':
      return 1;  // Always Person ID 1 (Alfas company)

  Agency Recipients (receiver_role = 'agent')

  case 'agent':
      if ($rule->location_context === 'client_location') {
          // Find agency in buyer's city
          return $this->findAgencyInLocation($clientLocation, $rule->geographic_scope);
      }
      // Could also be plan_location for some rules

  Agency Finding Query:
  SELECT people.id FROM people
  JOIN agencies ON people.agency_id = agencies.id
  WHERE agencies.city_id = 4634  -- buyer's city
  AND people.agency_id > 0
  LIMIT 1;

  Business Recipients (receiver_role = 'business')

  case 'business':
      if ($rule->location_context === 'plan_location') {
          // Find business in plan destination
          return $this->findBusinessInLocation($planLocation, $rule->geographic_scope);
      }

  Business Finding Query:
  SELECT people.id FROM people
  JOIN businesses ON people.business_id = businesses.id
  WHERE businesses.city_id = 12451  -- plan destination city
  AND people.business_id > 0
  LIMIT 1;

  Revenue Distribution Flow Example

  Real Transaction Walkthrough

  Scenario: User in Buenos Aires buys Tourism plan for Bariloche for $30.00

  Step 1: Rule Resolution

  // System finds these 3 rules for invoice_type='plan_purchase', alfa_module_id=1:
  $rules = [
      ['id' => 15, 'receiver_role' => 'agent', 'location_context' => 'client_location', 'percentage' => 25.00],
      ['id' => 16, 'receiver_role' => 'business', 'location_context' => 'plan_location', 'percentage' => 25.00],
      ['id' => 17, 'receiver_role' => 'platform', 'location_context' => null, 'percentage' => 50.00]
  ];

  Step 2: Geographic Resolution

  $clientLocation = ['city_id' => 4634];    // Buenos Aires
  $planLocation = ['city_id' => 12451];     // Bariloche

  Step 3: Revenue Distribution Creation

  Distribution 1 - Agency Commission:
  RevenueDistribution::create([
      'invoice_id' => 21,
      'revenue_distribution_rule_id' => 15,
      'receiver_person_id' => 67,        // Agency person in Buenos Aires
      'receiver_role' => 'agent',
      'percentage' => 25.00,
      'amount' => 7.50,                  // $30.00 * 25% = $7.50
      'status' => 'pending'
  ]);

  Distribution 2 - Business Revenue:
  RevenueDistribution::create([
      'invoice_id' => 21,
      'revenue_distribution_rule_id' => 16,
      'receiver_person_id' => 89,        // Business person in Bariloche
      'receiver_role' => 'business',
      'percentage' => 25.00,
      'amount' => 7.50,                  // $30.00 * 25% = $7.50
      'status' => 'pending'
  ]);

  Distribution 3 - Platform Revenue:
  RevenueDistribution::create([
      'invoice_id' => 21,
      'revenue_distribution_rule_id' => 17,
      'receiver_person_id' => 1,         // Alfas platform
      'receiver_role' => 'platform',
      'percentage' => 50.00,
      'amount' => 15.00,                 // $30.00 * 50% = $15.00
      'status' => 'pending'
  ]);

  Revenue Status Management

  Status Lifecycle

  - pending: Revenue allocated but not yet paid out
  - processed: Payment completed to recipient
  - failed: Payment attempt failed

  Payment Processing (Future Implementation)

  public function processPendingDistributions()
  {
      $pending = RevenueDistribution::where('status', 'pending')->get();

      foreach ($pending as $distribution) {
          try {
              $this->transferFunds($distribution);
              $distribution->update(['status' => 'processed']);
          } catch (Exception $e) {
              $distribution->update(['status' => 'failed']);
          }
      }
  }

  Rule Management and Validation

  Adding New Module Rules

  Creating Cosmetics Rules Example

  // Different percentages for Cosmetics module
  RevenueDistributionRule::create([
      'invoice_type' => 'plan_purchase',
      'alfa_module_id' => 2,              // Cosmetics
      'receiver_role' => 'agent',
      'location_context' => 'client_location',
      'percentage' => 30.00               // Higher agency commission
  ]);

  RevenueDistributionRule::create([
      'invoice_type' => 'plan_purchase',
      'alfa_module_id' => 2,              // Cosmetics
      'receiver_role' => 'business',
      'location_context' => 'plan_location',
      'percentage' => 20.00               // Lower business share
  ]);

  RevenueDistributionRule::create([
      'invoice_type' => 'plan_purchase',
      'alfa_module_id' => 2,              // Cosmetics
      'receiver_role' => 'platform',
      'location_context' => null,
      'percentage' => 50.00               // Same platform share
  ]);

  Rule Conflict Prevention

  Validation Constraints

  - Rules for same (invoice_type, alfa_module_id) must sum to exactly 100%
  - No duplicate (invoice_type, alfa_module_id, receiver_role, location_context) combinations
  - Module-specific rules completely override global defaults

  Database Constraints

  -- Ensure no negative percentages
  CHECK (percentage >= 0 AND percentage <= 100)

  -- Composite unique index prevents rule conflicts  
  UNIQUE KEY `unique_rule_combination` (
      `invoice_type`,
      `alfa_module_id`,
      `receiver_role`,
      `location_context`
  )

  Advanced Rule Scenarios

  Marketplace Sales Complex Distribution

  // When user resells unused discount:
  $marketplaceRules = [
      ['receiver_role' => 'reseller', 'percentage' => 55.00],           // Original discount owner
      ['receiver_role' => 'business', 'percentage' => 20.00],           // Business that offered discount
      ['receiver_role' => 'marketplace_agent', 'location_context' => 'client_location', 'percentage' => 15.00], // Local agency
      ['receiver_role' => 'platform', 'percentage' => 10.00]           // Platform fee
  ];

  Agency Sale Module Variations

  // Tourism agencies get lower commission
  ['invoice_type' => 'agency_sale', 'alfa_module_id' => 1, 'receiver_role' => 'agent', 'percentage' => 25.00],

  // Cosmetics agencies get higher commission  
  ['invoice_type' => 'agency_sale', 'alfa_module_id' => 2, 'receiver_role' => 'agent', 'percentage' => 50.00],

  Error Handling and Data Integrity

  Critical Validation Points

  Pre-Distribution Validation

  // 1. Geographic data completeness
  if (!$clientLocation || !$planLocation) {
      throw new Exception("Missing geographic data for distribution");
  }

  // 2. Rule completeness
  if ($rules->sum('percentage') != 100) {
      throw new Exception("Rules don't sum to 100%");
  }

  // 3. Stakeholder availability
  foreach ($rules as $rule) {
      if ($rule->requires_geographic_match && !$this->findStakeholder($rule)) {
          throw new Exception("No stakeholder found for geographic rule");
      }
  }

  Transaction Atomicity

  DB::beginTransaction();
  try {
      foreach ($rules as $rule) {
          RevenueDistribution::create([...]);
      }
      DB::commit();
  } catch (Exception $e) {
      DB::rollBack();
      throw $e;
  }

  This system ensures that every revenue distribution is:
  1. Traceable: Each distribution links to a specific rule and invoice
  2. Auditable: Complete paper trail from rule creation to payment processing
  3. Geographically Accurate: Recipients are correctly matched to their geographic contexts
  4. Mathematically Sound: All distributions for an invoice sum to 100% of the total
  5. Module-Aware: Different business modules can have completely different revenue sharing models

