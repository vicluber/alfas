# Marketplace Purchase and Revenue Distribution System

## 📚 **Files to Study - Marketplace Purchase Flow**

### **🎯 1. Frontend - User Interface & API Calls**

#### **ProductItem.vue** (`/resources/js/components/common/ProductItem.vue`)
- **What**: Displays marketplace products with "Comprar" button
- **Key Method**: `buyProduct()` - calls `api.createMercadoPagoPurchase()`
- **Study**: Lines 109-133 (buy product function)

#### **API Service** (`/resources/js/services/api.js`)
- **What**: Frontend API calls to backend
- **Key Method**: `createMercadoPagoPurchase()` - POST to `/client/purchases/mercadopago`
- **Study**: Lines around 291-295

### **🎯 2. Backend - Purchase Initiation**

#### **PurchaseController** (`/app/Http/Controllers/PurchaseController.php`)
- **What**: Handles purchase requests and MercadoPago integration
- **Key Methods**:
  - `startMercadoPago()` (lines 89-115) - **CRITICAL**: Calculates marketplace price vs business price
  - `mercadoPagoCallback()` (lines 124-135) - Handles payment success callback
- **Study Focus**: 
  - Lines 96-122: Price calculation logic for marketplace vs local products
  - Lines 124-135: Payment callback delegation to PaymentProcessingService

### **🎯 3. Core Business Logic - Payment Processing**

#### **PaymentProcessingService** (`/app/Services/PaymentProcessingService.php`)
- **What**: **MOST IMPORTANT FILE** - Handles complete payment processing workflow
- **Key Method**: `processMercadoPagoPayment()` (lines 41-65)
- **Study Focus**:
  - Lines 41-65: Complete 7-step payment processing workflow
  - Lines 118-184: `createInvoiceFromPayment()` - **CRITICAL** marketplace financial breakdown calculation
  - Lines 276-285: Revenue distribution trigger after all entities created

**7-Step Workflow in PaymentProcessingService:**
1. Validate payment with MercadoPago
2. Extract payment reference data  
3. **Create invoice** (with marketplace financial breakdown)
4. Record MercadoPago transaction
5. Mark marketplace product as sold
6. Create purchase record
7. **Distribute revenue** (after everything exists)

### **🎯 4. Revenue Distribution System**

#### **RevenueDistributionService** (`/app/Services/RevenueDistributionService.php`)
- **What**: Handles automatic revenue distribution based on rules
- **Key Methods**:
  - `distributeRevenue()` (lines 14-38) - Main distribution logic
  - `getAlfaModuleFromInvoice()` (lines 193-211) - **CRITICAL**: How it finds the module for rules
  - `distributeGeographicRevenue()` (lines 43-72) - Distribution processing
- **Study Focus**:
  - Lines 14-38: Main distribution workflow with error handling
  - Lines 193-211: Module resolution from invoice->purchases->product->business
  - Lines 71-85: Rules loading and amount source grouping

#### **RevenueDistributionRule Model** (`/app/Models/RevenueDistributionRule.php`)
- **What**: Defines distribution rules and amount source logic
- **Key Methods**:
  - `getRulesGroupedByAmountSource()` - Groups rules by amount source
  - `getAmountFromInvoice()` - Extracts specific amounts from invoice
- **Study Focus**: How rules target specific invoice amounts (business_expected_price vs platform_markup_amount)

### **🎯 5. Database Models & Relationships**

#### **Invoice Model** (`/app/Models/Invoice.php`)
- **What**: Financial record with comprehensive breakdown
- **Key Fields**: `business_expected_price`, `platform_markup_amount`, `total_price`, `invoice_type`
- **Study Focus**: 
  - Lines 95-102: Revenue distribution trigger (commented out - moved to service)
  - Financial breakdown helper methods

#### **MarketProduct Model** (`/app/Models/MarketProduct.php`)
- **What**: Tracks products available in marketplace
- **Key Fields**: `product_id`, `user_id`, `price`, `status` (available/sold)

#### **Product Model** (`/app/Models/Product.php`)
- **What**: Base product with business discount
- **Key Method**: `getTotalPrice()` - Calculates business expected price
- **Key Fields**: `price`, `discount`, `business_id`, `alfa_module_id`

### **🎯 6. Configuration & Rules**

#### **AlfaModule Model** (`/app/Models/AlfaModule.php`)
- **What**: Defines module configuration including marketplace markup percentage
- **Key Field**: `market_markup` - Platform markup percentage (e.g., 25%)

## 📋 **Study Order Recommendation**

### **Phase 1: Understanding the Flow**
1. **Start**: `ProductItem.vue` buyProduct() method
2. **API**: `api.js` createMercadoPagoPurchase()
3. **Controller**: `PurchaseController.php` startMercadoPago() and mercadoPagoCallback()

### **Phase 2: Core Business Logic**  
4. **Main Logic**: `PaymentProcessingService.php` - **SPEND MOST TIME HERE**
5. **Models**: `Invoice.php`, `MarketProduct.php`, `Product.php`

### **Phase 3: Revenue Distribution**
6. **Distribution**: `RevenueDistributionService.php`
7. **Rules**: `RevenueDistributionRule.php`
8. **Configuration**: `AlfaModule.php`

## 🔍 **Key Concepts to Understand**

### **Marketplace Pricing Logic:**
- **Business Product**: $2000 with 10% discount = Business expects $1800
- **Platform Markup**: 25% reduces the discount: 10% → 7.5%
- **Customer Pays**: $2000 × (1 - 7.5%) = $1850
- **Revenue Split**: Business gets $1800, Platform gets $50

### **Revenue Distribution Rules:**
- Rules target specific invoice amounts (`amount_source`)
- `business_expected_price`: 100% to business person
- `platform_markup_amount`: 100% to platform (person_id = 1)

### **Entity Dependencies:**
- Revenue distribution requires: Invoice → Purchase → Product → Business → AlfaModule
- Distribution runs **after** all entities are created to avoid null references

## 🚨 **Critical Implementation Details**

### **Price Calculation Sequence:**
1. **PurchaseController.startMercadoPago()**: Calculates marketplace price for MercadoPago
2. **PaymentProcessingService.createInvoiceFromPayment()**: Recalculates and stores financial breakdown
3. **RevenueDistributionService.distributeRevenue()**: Uses stored amounts for distribution

### **Marketplace vs Local Product Detection:**
- Check `MarketProduct` table for `product_id` with `status = 'available'`
- If found: Apply marketplace pricing logic
- If not found: Use standard business pricing

### **Revenue Distribution Timing:**
- **Old**: Triggered on `Invoice::created` event (failed - no purchases exist yet)
- **New**: Triggered manually after all entities (invoice, purchase, mercado_pago_invoice) are created

### **Financial Breakdown Fields:**
- `total_price`: What customer actually paid (marketplace price)
- `business_expected_price`: What business gets (their original expected amount)
- `platform_markup_amount`: What platform gets (the markup difference)
- `original_price`: Product's listed price
- `business_discount_amount`: Original discount amount business offered

This system ensures fair revenue distribution while maintaining the marketplace model where the platform profits by reducing discounts and keeping the difference.