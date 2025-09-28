Comprehensive Revenue Distribution System for Alfas Platform

  System Overview

  The Alfas platform implements a sophisticated geographic-based revenue distribution system that automatically distributes purchase revenue among multiple stakeholders based on geographic relationships,
  user roles, and business contexts. ALL purchases in the system use geographic distribution - there are no exceptions or fallback scenarios.

  Core Principles

  Geographic Distribution Mandate

  Every single purchase transaction must distribute revenue based on geographic relationships between:
  - Client Location: Where the buyer/user lives (their registered address)
  - Purchase/Plan Destination: Where the service/plan will be used or where the business is located
  - Stakeholder Locations: Where agencies and businesses are geographically positioned

  No Fallback System

  The system has zero tolerance for fallback distributions. If geographic distribution cannot be completed due to missing data or incomplete rules, the transaction must fail with an error. There are no
  emergency 100% platform distributions or other fallback mechanisms.

  Revenue Distribution Rules Structure

  Rule Hierarchy

  1. Module-Specific Rules: Rules tied to specific alfa modules (Tourism, Cosmetics, etc.) take absolute priority
  2. Global Default Rules: Only used when no module-specific rules exist
  3. Geographic Context: Rules specify which geographic location determines the recipient

  Geographic Context Types

  - client_location: Revenue goes to stakeholders in the buyer's geographic area
  - plan_location/product_location: Revenue goes to stakeholders in the destination/service area
  - null (platform): Revenue goes directly to platform regardless of location

  Detailed Revenue Distribution by Transaction Type

  Plan Purchases (Direct User Purchases)

  Tourism Plans (alfa_module_id = 1)

  Total Distribution: 25% + 25% + 50% = 100%

  1. 25% to Local Agencies (client_location)
    - Rule: Find agencies located in the same city as the buyer
    - Geographic Scope: City-level matching
    - Logic: Agencies in the buyer's hometown get revenue for facilitating access to the tourism ecosystem
    - Rationale: Local agencies can provide pre-travel consultation and support
  2. 25% to Destination Businesses (plan_location)
    - Rule: Find businesses located in the same city as the plan's target destination
    - Geographic Scope: City-level matching
    - Logic: Local businesses in the destination city get revenue as they will provide the actual services
    - Rationale: Incentivizes local business participation in the destination location
  3. 50% to Platform (null)
    - Rule: Direct platform revenue (Person ID 1)
    - Logic: Platform receives the largest share for providing the infrastructure, technology, and coordination

  Cosmetics Plans (alfa_module_id = 2)

  Total Distribution: 30% + 20% + 50% = 100%

  1. 30% to Local Agencies (client_location)
    - Rule: Find agencies located in the same city as the buyer
    - Geographic Scope: City-level matching
    - Logic: Higher agency commission for cosmetics due to more personalized consultation needs
  2. 20% to Destination Businesses (plan_location)
    - Rule: Find businesses located in the same city as the plan's target destination
    - Geographic Scope: City-level matching
    - Logic: Lower business share as cosmetics services require less destination-specific infrastructure
  3. 50% to Platform (null)
    - Rule: Direct platform revenue
    - Logic: Same platform share across modules for consistency

  Other Modules

  Each alfa module can have its own unique geographic distribution percentages, defined in the revenue distribution rules with specific alfa_module_id values.

  Product Purchases (Discounted Business Products)

  Geographic Distribution Logic:
  - Client Location: Where the buyer lives
  - Product Location: Where the business offering the product is located
  - Distribution: Revenue shared between local agencies (buyer's area), the business (product area), and platform

  Agency Sales (Agency Sells Plan to Client)

  Module-Specific Agency Commissions:
  - Tourism: 25% to agency, 75% to platform
  - Cosmetics: 50% to agency, 50% to platform
  - Other Modules: Custom percentages per module

  Marketplace Sales (Resale of Unused Discounts)

  Complex Geographic Revenue Sharing:
  - 55% to the original discount owner (reseller)
  - 20% to the business that originally offered the discount
  - 15% to agencies in the buyer's location (expired discount marketplace commission)
  - 10% to platform

  Logic: When users resell unused discounts on the global marketplace, local agencies in the new buyer's area still receive commission to maintain the geographic distribution principle.

  Geographic Matching Algorithm

  Location Resolution Process

  1. Extract Geographic Hierarchy: City ID → State ID → Country ID
  2. Match by Geographic Scope:
    - city: Exact city match required
    - state: State-level matching (if city match fails)
    - country: Country-level matching (if state match fails)
  3. Stakeholder Selection: Find first available stakeholder in the geographic area

  Agency Selection (client_location rules)

  SELECT people.id FROM people
  JOIN agencies ON people.agency_id = agencies.id
  WHERE agencies.city_id = [buyer_city_id]
  AND people.agency_id > 0
  LIMIT 1

  Business Selection (plan_location/product_location rules)

  SELECT people.id FROM people
  JOIN businesses ON people.business_id = businesses.id
  WHERE businesses.city_id = [destination_city_id]
  AND people.business_id > 0
  LIMIT 1

  Critical System Requirements

  Mandatory Data Validation

  - Buyer Location: Every user must have a valid city_id in their profile
  - Destination Location: Every plan must specify target city_id, every product must link to business with city_id
  - Stakeholder Presence: System must verify agencies and businesses exist in required geographic areas
  - Rule Completeness: Revenue distribution rules must sum to exactly 100% for each invoice type + module combination

  Error Handling (No Fallbacks)

  - Missing Geographic Data: Transaction fails with clear error message
  - No Stakeholders Found: Transaction fails with geographic coverage error
  - Incomplete Rules: Transaction fails with rule validation error
  - Percentage Mismatch: Transaction fails if rules don't sum to 100%

  Transaction Integrity

  - Atomic Operations: All revenue distributions for an invoice are created in a single database transaction
  - Rollback on Failure: If any distribution fails, the entire transaction rolls back
  - Audit Trail: Every distribution links to specific rule_id and geographic context

  Revenue Distribution Service Flow

  Main Distribution Method

  public function distributeRevenue(Invoice $invoice)
  {
      // 1. Get alfa_module_id from invoice (plan/product)
      // 2. Get client location (buyer's city)
      // 3. Get destination location (plan city or business city)  
      // 4. Validate both locations exist
      // 5. Get module-specific geographic rules
      // 6. Validate rules sum to 100%
      // 7. Create distribution records for each rule
      // 8. Commit transaction or rollback on any failure
  }

  Geographic Rule Resolution

  // Priority: Module-specific rules > Global defaults
  $rules = RevenueDistributionRule::getGeographicRulesFor(
      $invoiceType,
      $alfaModuleId  // null for global defaults
  );

  Stakeholder Assignment

  For each rule, determine recipient based on:
  - Rule receiver_role: platform, agent, business, marketplace_agent
  - Rule location_context: client_location, plan_location, product_location, null
  - Geographic matching: Find stakeholder in specified location

  Business Logic Examples

  Example 1: Tourism Plan Purchase

  - Buyer: Lives in Buenos Aires, Argentina
  - Plan: Tourism plan for San Carlos de Bariloche, Argentina
  - Distribution:
    - 25% → Agency in Buenos Aires (client_location)
    - 25% → Business in San Carlos de Bariloche (plan_location)
    - 50% → Alfas Platform

  Example 2: Cosmetics Plan Purchase

  - Buyer: Lives in Mexico City, Mexico
  - Plan: Cosmetics plan for Cancun, Mexico
  - Distribution:
    - 30% → Agency in Mexico City (client_location)
    - 20% → Business in Cancun (plan_location)
    - 50% → Alfas Platform

  Example 3: Product Purchase

  - Buyer: Lives in São Paulo, Brazil
  - Product: Discounted restaurant meal from business in Rio de Janeiro
  - Distribution: Based on product_purchase rules with geographic contexts

  System Scalability Considerations

  Multi-Level Geographic Fallback

  If no stakeholders found at city level:
  1. Search at state/province level
  2. Search at country level
  3. Fail transaction if no stakeholders at any level

  Load Balancing (Future Enhancement)

  Instead of "first available" stakeholder, implement:
  - Round-robin distribution among multiple stakeholders
  - Weighted distribution based on stakeholder capacity
  - Performance-based allocation

  International Expansion

  System supports multi-country operations with:
  - Country-level geographic scoping
  - Currency-specific revenue calculations
  - International stakeholder networks

  Module Extension Framework

  Adding New Alfa Modules

  1. Create module-specific revenue distribution rules
  2. Define geographic distribution percentages
  3. Specify stakeholder types and contexts
  4. Ensure rules sum to 100% for all invoice types

  Rule Validation System

  RevenueDistributionRule::validatePercentageSum($invoiceType, $alfaModuleId);
  // Must return true (100%) for system to accept rules

  This system ensures that every purchase transaction properly recognizes and compensates the geographic network of agencies and businesses that make the Alfas ecosystem possible, while maintaining strict
  data integrity and providing clear audit trails for all revenue distributions.
