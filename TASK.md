🎯 Objective

Design a flexible mechanism to define percentage-based revenue distribution rules, segmented by:

Transaction type (e.g., plan_purchase, product_purchase, marketplace_sale, agency_sale)

Alfa Module (industry or regional segmentation — alfa_modules table)

Receiver roles (e.g., agent, business, platform, reseller, etc.)

Each transaction (plan purchase, product purchase, etc.) should trigger a lookup for the relevant rules and split the money accordingly.

📘 Current Schema Highlights

invoices.invoice_type defines transaction types.

Each invoice links to a plan, purchase, or market_product depending on context.

Each entity (plan, product, business, user) has an alfa_module_id that defines its module/industry.

Users have role (e.g., agency_user, business_user, client, etc.)

📐 Requirements

Configurable Rules Table
Propose a schema that lets us define multiple distribution rules per combination of invoice_type + alfa_module_id + receiver_role.

Dynamic Resolution
When an invoice is created, the system must:

Determine the relevant alfa_module_id based on the associated entity (plan, product, etc.)

Load the rules for that invoice_type and alfa_module_id

Distribute the money accordingly to the different parties (users or system roles)

Defaults and Fallbacks
If no alfa_module_id-specific rule is defined, a fallback to global default percentages for that invoice_type must be possible.

Multiple Receivers
A single transaction may have more than two receivers. For example:

A product_purchase might distribute 85% to the business, 10% to the agent, and 5% to the platform.

A marketplace_sale may include a reseller.

Extensibility
Future needs may include conditions like:

Variable rules depending on acquisition method (purchase vs invitation)

Rules that consider geographic attributes like city_id

Suggestions Wanted
You may suggest:

Laravel-friendly model structure for this logic

Seeder example for rule definitions

Caching strategy for rule lookups

Strategy for validating that sum of all rule percentages = 100 for each group