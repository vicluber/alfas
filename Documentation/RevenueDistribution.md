# Marketplace Revenue Distribution System - Complete Technical Documentation

## 🎯 **CRITICAL OVERVIEW**

This document explains the **complete revenue distribution system for marketplace product purchases** in the Alfas platform. This is a complex financial system where businesses list discounted products, the platform resells them at higher prices (by reducing the discount), and revenue is automatically distributed between business owners and the platform.

**WARNING**: This system involves precise financial calculations and automatic money distribution. Any bugs can result in incorrect payments to stakeholders.

---

## 🏢 **BUSINESS MODEL EXPLANATION**

### **The Marketplace Concept**
1. **Business** lists a product for $2000 with 10% discount
2. **Business expects** to receive: $2000 - 10% = $1800
3. **Platform** resells the same product but **reduces the discount** from 10% to 7.5%
4. **Customer pays**: $2000 - 7.5% = $1850
5. **Money flow**: Business receives $1800 directly via MercadoPago split; platform retains $50 as `marketplace_fee`

### **Key Insight: MercadoPago Splits the Payment at Source**
- The platform doesn't add fees on top
- The platform **reduces the business discount** and keeps the difference
- When the customer pays, MercadoPago routes `business_expected_price` ($1800) directly to the business's MercadoPago account using their OAuth token, and retains `marketplace_fee` ($50) for the platform
- The business receives their money instantly and directly — it never passes through the platform
- The platform then distributes the $50 commission internally via the revenue distribution rules

---

## 💰 **FINANCIAL CALCULATION BREAKDOWN**

### **Example Scenario**
- **Product Original Price**: $2000
- **Business Discount**: 10%
- **Platform Market Markup**: 25%

### **Step-by-Step Calculation**

1. **Business Expected Price**:
   ```
   Business Expected = Original Price × (1 - Business Discount %)
   Business Expected = $2000 × (1 - 10%) = $1800
   ```

2. **Marketplace Discount Reduction**:
   ```
   Marketplace Discount = Business Discount × (1 - Platform Markup %)
   Marketplace Discount = 10% × (1 - 25%) = 7.5%
   ```

3. **Customer Payment (Marketplace Price)**:
   ```
   Customer Pays = Original Price × (1 - Marketplace Discount %)
   Customer Pays = $2000 × (1 - 7.5%) = $1850
   ```

4. **Platform Markup Amount**:
   ```
   Platform Gets = Customer Pays - Business Expected
   Platform Gets = $1850 - $1800 = $50
   ```

### **Financial Validation**
- ✅ Business gets exactly what they expected: $1800 (direct MercadoPago split)
- ✅ Customer pays a reduced discount price: $1850
- ✅ Platform retains the difference as `marketplace_fee`: $50
- ✅ Total adds up: $1800 + $50 = $1850
- ✅ The $50 commission is then distributed internally via revenue distribution rules

---

## 🗄️ **DATABASE SCHEMA EXPLANATION**

### **Key Tables and Their Purpose**

#### **1. `products` Table**
```sql
- id: Product identifier
- price: Original listing price ($2000)
- discount: Business discount percentage (10.00)
- business_id: Which business owns this product
- alfa_module_id: Usually NULL (inherited from business)
```

#### **2. `market_products` Table**
```sql
- id: Marketplace listing identifier
- product_id: References products.id
- user_id: Person who listed it for resale
- price: Usually same as product.price
- status: 'available' or 'sold'
```

#### **3. `invoices` Table - THE FINANCIAL HEART**
```sql
-- BASIC FIELDS
- id: Invoice identifier
- invoice_id: Human-readable invoice number (INV-ABC123)
- invoice_type: 'marketplace_product_purchase' (CRITICAL for revenue rules)

-- FINANCIAL BREAKDOWN FIELDS (All calculated during purchase)
- total_price: What customer actually paid ($1850)
- original_price: Product's listed price ($2000)
- business_expected_price: What business gets ($1800)
- platform_markup_amount: What platform gets ($50)
- business_discount_amount: Original discount amount ($200)

-- PARTICIPANT TRACKING
- buyer_person_id: Customer who purchased
- seller_person_id: For local products: the business owner person. For marketplace: the user who listed on marketplace (legacy — since manual selling was removed, this is effectively the platform user)

-- STATUS TRACKING
- status: 'pending', 'paid', 'failed'
- payment_status: 'pending', 'completed', 'failed'
```

**WHY SO MANY PRICE FIELDS?**
Each field serves a specific purpose in revenue distribution:
- `total_price`: Used for customer payment validation
- `business_expected_price`: Used by revenue rules targeting business
- `platform_markup_amount`: Used by revenue rules targeting platform
- `original_price`: Used for analytics and reporting
- `business_discount_amount`: Used for business analytics

#### **4. `revenue_distribution_rules` Table**
```sql
- id: Rule identifier
- invoice_type: 'marketplace_product_purchase'
- alfa_module_id: Which module this rule applies to (1 = Tourism)
- receiver_role: 'business' or 'platform'
- amount_source: 'business_expected_price' or 'platform_markup_amount'
- percentage: Usually 100.00 (give 100% of the amount source)
```

**Example Rules for Marketplace:**
```sql
-- The business_expected_price ($1800) is NOT distributed via rules.
-- It is paid directly to the business by MercadoPago at payment time (OAuth marketplace split).
-- Only the platform_markup_amount ($50 commission) is distributed via rules:

-- Rule 1: Platform gets 33.3% of the commission
id=1, invoice_type='marketplace_product_purchase', receiver_role='platform',
amount_source='platform_markup_amount', percentage=33.30

-- Rule 2: Agent gets 33.3% of the commission
id=2, invoice_type='marketplace_product_purchase', receiver_role='agent',
amount_source='platform_markup_amount', percentage=33.30

-- Rule 3: Business (geographic) gets 33.3% of the commission
id=3, invoice_type='marketplace_product_purchase', receiver_role='business',
amount_source='platform_markup_amount', percentage=33.30
```

#### **5. `revenue_distributions` Table - THE COMMISSION SPLIT**
```sql
- id: Distribution record identifier
- invoice_id: Which invoice this distribution is for
- revenue_distribution_rule_id: Which rule was applied
- receiver_person_id: Who gets the money
- receiver_role: 'platform', 'agent', or 'business'
- percentage: 33.30 (each stakeholder gets a third of the commission)
- amount: Calculated amount (e.g. $16.65 each from a $50 commission)
- status: 'pending', 'processed', 'paid'
```

**Note**: The business_expected_price ($1800) does NOT appear here. It was already paid directly to the business by MercadoPago at purchase time and requires no further processing.

---

## 🔄 **COMPLETE PURCHASE WORKFLOW**

### **Phase 1: Purchase Initiation**
1. **User clicks "Comprar"** on marketplace product
2. **Frontend** (`ProductItem.vue`) calls `api.createMercadoPagoPurchase()`
3. **Backend** (`PurchaseController::startMercadoPago()`) calculates marketplace price:
   - Detects if product is in `market_products` table
   - If marketplace: Calculates reduced discount price ($1850)
   - If local: Uses business expected price ($1800)
4. **MercadoPago** payment preference created with correct price
5. **Customer** pays through MercadoPago

### **Phase 2: Payment Processing**
6. **MercadoPago** calls back to `PurchaseController::mercadoPagoCallback()`
7. **PaymentProcessingService** takes over with 7-step process:

#### **Step 1: Validate Payment**
- Verify payment was approved in MercadoPago
- Extract payment reference data (user_id, product_id, total_price)

#### **Step 1b: MercadoPago Payment Split (happens before callback)**
Before the callback fires, when the purchase preference was created (`PurchaseController::startMercadoPago`):
- Payment is routed to the **business's MercadoPago account** using their OAuth `sellerAccessToken`
- `marketplace_fee` = `platform_markup_amount` ($50) is retained by the platform automatically
- Business receives $1800 directly — this money never enters the platform's distribution system

#### **Step 2: Create Invoice with Financial Breakdown**
```php
// Detect marketplace product
$marketProduct = MarketProduct::where('product_id', $productId)
    ->where('status', 'available')->first();

if ($marketProduct) {
    // Calculate all the amounts
    $originalPrice = $product->price;  // $2000
    $businessDiscountPercent = $product->discount;  // 10%
    $businessExpectedPrice = $originalPrice * (1 - $businessDiscountPercent / 100);  // $1800

    $alfaModule = $product->business->alfaModule;
    $platformMarkupPercent = $alfaModule->market_markup;  // 25%

    $marketplaceDiscountPercent = $businessDiscountPercent * (1 - $platformMarkupPercent / 100);  // 7.5%
    $customerPaysPrice = $originalPrice * (1 - $marketplaceDiscountPercent / 100);  // $1850

    $platformMarkupAmount = $customerPaysPrice - $businessExpectedPrice;  // $50

    // Store in invoice (business_expected_price is recorded for audit, not for distribution)
    $invoice = Invoice::create([
        'total_price' => $customerPaysPrice,              // $1850 — what customer paid
        'business_expected_price' => $businessExpectedPrice,  // $1800 — already paid to business via MP
        'platform_markup_amount' => $platformMarkupAmount,    // $50 — commission to distribute
        'original_price' => $originalPrice,               // $2000
        'business_discount_amount' => $originalPrice - $businessExpectedPrice,  // $200
        'invoice_type' => 'marketplace_product_purchase', // CRITICAL for rules
        'buyer_person_id' => $buyerPersonId,
        'seller_person_id' => $marketplaceSellerPersonId, // User who listed it on marketplace
    ]);
}
```

#### **Step 3: Record MercadoPago Transaction**
- Create `MercadoPagoInvoice` record for audit trail

#### **Step 4: Mark Product as Sold**
```php
MarketProduct::where('product_id', $productId)
    ->where('status', 'available')
    ->update(['status' => 'sold']);
```

#### **Step 5: Create Purchase Record**
- Link user, product, and invoice together

#### **Step 6: Distribute Revenue**
- **CRITICAL**: This happens AFTER all entities exist
- Calls `RevenueDistributionService::distributeRevenue()`

### **Phase 3: Revenue Distribution**

#### **Step 1: Find Alfa Module**
```php
// Try to get module from product, fall back to business
$alfaModuleId = $product->alfa_module_id ?? $product->business->alfa_module_id;
```

#### **Step 2: Load Distribution Rules**
```php
// Get rules for marketplace purchases in this module
$rules = RevenueDistributionRule::where('invoice_type', 'marketplace_product_purchase')
    ->where('alfa_module_id', $alfaModuleId)
    ->get();

// Group by amount_source
// Group 1: amount_source = 'business_expected_price'
// Group 2: amount_source = 'platform_markup_amount'
```

#### **Step 3: Process Each Amount Source**
```php
// Only platform_markup_amount rules exist for marketplace_product_purchase.
// business_expected_price was already paid to business by MercadoPago — no rule needed.
foreach ($rulesGroupedByAmountSource as $amountSource => $rulesForAmountSource) {
    // $amountSource = 'platform_markup_amount', $baseAmount = $50
    $baseAmount = $invoice->platform_markup_amount;

    foreach ($rulesForAmountSource as $rule) {
        $distributionAmount = $baseAmount * ($rule->percentage / 100);  // 33.3% of $50 = ~$16.65

        // Find who gets this share of the commission
        // 'platform' → platform person ID
        // 'agent'    → agency in the plan's city (geographic lookup)
        // 'business' → seller_person_id on the invoice

        RevenueDistribution::create([
            'invoice_id' => $invoice->id,
            'revenue_distribution_rule_id' => $rule->id,
            'receiver_person_id' => $receiverPersonId,
            'receiver_role' => $rule->receiver_role,
            'percentage' => $rule->percentage,
            'amount' => $distributionAmount,
            'status' => 'pending'
        ]);
    }
}
```

#### **Final Result in `revenue_distributions` table:**
```sql
-- The $1800 (business_expected_price) was already paid to business via MercadoPago — NOT here.
-- Only the $50 commission is distributed:

-- Distribution 1: Platform gets 33.3% of commission
id=1, invoice_id=8, receiver_person_id=1, receiver_role='platform',
amount=16.65, status='pending'

-- Distribution 2: Agent gets 33.3% of commission
id=2, invoice_id=8, receiver_person_id=5, receiver_role='agent',
amount=16.65, status='pending'

-- Distribution 3: Business (geographic) gets 33.3% of commission
id=3, invoice_id=8, receiver_person_id=3, receiver_role='business',
amount=16.65, status='pending'
```

---

## 🎯 **CRITICAL SUCCESS FACTORS**

### **1. Entity Creation Order**
Revenue distribution MUST happen after ALL entities exist:
1. Invoice created ✅
2. MercadoPago transaction recorded ✅
3. Marketplace product marked as sold ✅
4. Purchase record created ✅
5. **THEN** revenue distribution ✅

**Why?** Revenue distribution needs to traverse: `Invoice → Purchase → Product → Business → AlfaModule`

### **2. Price Calculation Consistency**
The SAME calculation logic must be used in TWO places:
1. **PurchaseController** (for MercadoPago price)
2. **PaymentProcessingService** (for invoice breakdown)

Any inconsistency will cause payment/distribution mismatches.

### **3. Invoice Type Accuracy**
The `invoice_type` field MUST be `'marketplace_product_purchase'` for marketplace products. This is how revenue distribution rules know which rules to apply.

### **4. Amount Source Targeting**
Revenue rules only distribute the commission (`platform_markup_amount`). The `business_expected_price` is never distributed via rules — it is paid directly to the business by MercadoPago at purchase time and requires no further processing.
- `platform_markup_amount`: The commission the platform retained via MercadoPago `marketplace_fee` — this is what the rules distribute
- `business_expected_price`: Audit field only — records what the business received directly from MercadoPago
- `total_price`: What the customer paid (not used for distribution)

### **5. Person ID Resolution**
- **Buyer**: Always the customer who purchased
- **Seller**: For local products, the business owner. For marketplace products, the user who listed it (since manual selling was removed, effectively the platform user)
- **Commission Recipients**:
  - Platform role → Platform person ID
  - Agent role → Agency in the relevant city (geographic lookup)
  - Business role → `seller_person_id` on the invoice

---

## 🚨 **COMMON FAILURE POINTS**

### **1. Missing Alfa Module**
If `product.alfa_module_id` is NULL and `business.alfa_module_id` is NULL:
- Revenue distribution fails with "No module found"
- **Fix**: Ensure businesses have assigned alfa_module_id

### **2. Incorrect Price Calculation**
If marketplace price calculation differs between controller and service:
- Customer pays X but invoice shows Y
- **Fix**: Extract calculation to shared method

### **3. Missing Distribution Rules**
If no rules exist for `invoice_type='marketplace_product_purchase'`:
- Revenue distribution silently does nothing
- **Fix**: Ensure rules exist for all invoice types

### **4. Entity Timing Issues**
If revenue distribution runs before purchase is created:
- Cannot resolve alfa_module from invoice→purchase→product
- **Fix**: Ensure distribution runs after ALL entities exist

### **5. Amount Source Confusion**
If rules target wrong amount sources:
- Money goes to wrong amounts (e.g., business gets total instead of expected)
- **Fix**: Verify amount_source fields in rules match invoice fields

---

## 📊 **DEBUGGING CHECKLIST**

When marketplace revenue distribution fails, check:

1. **Is the product detected as marketplace?**
   ```sql
   SELECT * FROM market_products WHERE product_id = X AND status = 'available';
   ```

2. **Does the invoice have correct type and amounts?**
   ```sql
   SELECT invoice_type, total_price, business_expected_price, platform_markup_amount 
   FROM invoices WHERE id = X;
   ```

3. **Do distribution rules exist?**
   ```sql
   SELECT * FROM revenue_distribution_rules 
   WHERE invoice_type = 'marketplace_product_purchase' AND alfa_module_id = X;
   ```

4. **Was a purchase created and linked?**
   ```sql
   SELECT * FROM purchases WHERE invoice_id = X;
   ```

5. **Were distributions created?**
   ```sql
   SELECT * FROM revenue_distributions WHERE invoice_id = X;
   ```

6. **Do amounts add up correctly?**
   ```sql
   -- Should equal invoice.platform_markup_amount (NOT total_price — business_expected_price was paid directly via MercadoPago)
   SELECT SUM(amount) FROM revenue_distributions WHERE invoice_id = X;
   ```

---

## 🎯 **SUMMARY**

The marketplace revenue distribution system automatically splits marketplace purchase revenue between business owners and the platform based on a sophisticated discount reduction model. The platform profits by offering customers smaller discounts than businesses intended, keeping the difference while ensuring businesses receive exactly what they expected.

This system requires precise financial calculations, proper entity creation ordering, and accurate rule configuration to function correctly. Any errors in this system directly impact stakeholder payments and must be thoroughly tested.