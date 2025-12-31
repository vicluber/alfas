# Global Marketplace Flow Analysis

> **⚠️ IMPORTANT UPDATE (2025-01-31):**
> **Manual Marketplace Selling Feature REMOVED**
>
> This document discusses manual marketplace listing ("Vender" button) which has been **completely removed** from the system.
>
> **Current State:**
> - ❌ **Step 2: Marketplace Listing (Current: Partially Implemented)** - NO LONGER AVAILABLE
> - ❌ **Client-initiated selling** - REMOVED
> - ✅ **Platform-initiated listing** (plan expiration) - ACTIVE
>
> Most workflows described here are **historical** and do not reflect current functionality.

## 🎯 Business Model Clarification

### **What Clients Actually Own**
Clients with active plans **DO NOT own the products/discounts directly**. Instead, they own:
- **Access Permission**: The right to purchase products at discounted prices in their plan's city
- **Discount Vouchers**: The ability to use specific business discounts during their plan period

### **What Gets Sold in Global Marketplace**
When a client "sells" in the marketplace, they are selling:
- **Their discount access rights** to specific products
- **Permission to purchase** at the discounted price
- **Transferable voucher** that allows another user to buy from the original business at the discount rate

## 🔄 Correct Workflow Understanding

### **Step 1: Plan Purchase & Access**
1. Client purchases plan for specific city (e.g., Buenos Aires)
2. Plan grants access to discounts from businesses in that city
3. Client can browse and purchase products at discounted prices
4. **Client never owns the physical products** - they own access rights

### **Step 2: Marketplace Listing (Current: Partially Implemented)**
1. Client views their available discount access rights
2. Client can choose to sell unused discount permissions
3. **What's being sold**: The right to purchase Product X at Y% discount from Business Z
4. Marketplace listing = "Buy this discount voucher to get X% off at Business Z"

### **Step 3: Marketplace Purchase (Current: MISSING)**
1. Any user (with or without plan) can browse global marketplace
2. User purchases a discount voucher from marketplace
3. **Transaction**: Buyer pays voucher price to seller (with revenue sharing)
4. **Result**: Buyer receives permission to purchase from original business at discount

### **Step 4: Discount Redemption (Current: MISSING)**
1. Marketplace buyer goes to original business (virtually or physically)
2. Uses the purchased discount voucher to buy actual product
3. **Second transaction**: Buyer pays discounted price to business
4. Business fulfills actual product/service

## 📊 Current Implementation Status

### **✅ What Works**
- **Plan System**: Clients can purchase city-specific plans
- **Local Access**: Clients with active plans can browse local businesses
- **Local Purchases**: Clients can buy products at discount from local businesses
- **Marketplace Listing**: Clients can list their discount access for sale
- **Marketplace Display**: Public browsing of available discount vouchers

### **❌ Critical Missing Components**

#### **1. Marketplace Purchase Flow**
- **Missing**: API endpoint to purchase discount vouchers from marketplace
- **Missing**: Invoice creation with `marketplace_sale` type
- **Missing**: Transfer of discount access from seller to buyer
- **Missing**: MarketProduct status update to 'sold'

#### **2. Voucher Management System**
- **Missing**: Voucher/token system to track transferred discount rights
- **Missing**: Database structure to link purchased vouchers to users
- **Missing**: Expiration handling for marketplace-purchased vouchers

#### **3. Discount Redemption Flow**
- **Missing**: Mechanism for marketplace buyers to use purchased vouchers
- **Missing**: Business-side validation of marketplace vouchers
- **Missing**: Second transaction flow (voucher → actual product purchase)

#### **4. Revenue Distribution**
- **Infrastructure exists** but not implemented:
  - 70% to reseller (original plan holder)
  - 20% to business (original discount provider)
  - 10% to platform (Alfas)

## 🏗️ Database Architecture Analysis

### **Current Structure**
```
MarketProduct (Marketplace Listings)
├── product_id → Original discounted product
├── user_id → Seller (original plan holder)
├── price → Voucher price (what buyer pays seller)
├── status → 'available' | 'sold'

Product (Original Business Discounts)
├── business_id → Original business
├── price → Original full price
├── discount → Discount percentage
```

### **Missing Structure**
```
MarketVoucher (Purchased Discount Rights) - MISSING
├── market_product_id → Which marketplace listing was purchased
├── buyer_user_id → Who bought the voucher
├── seller_user_id → Who sold the voucher
├── voucher_code → Unique redemption code
├── status → 'active' | 'redeemed' | 'expired'
├── expires_at → Voucher expiration
├── redeemed_at → When voucher was used
```

## 🚨 Critical Issues Identified

### **1. Broken Purchase Flow**
**Problem**: Marketplace "Comprar" button tries to buy original product, not the voucher
**Impact**: Users cannot actually purchase marketplace vouchers
**Current Code**: 
```javascript
const buyProduct = async () => {
  // This buys the original product, not the marketplace voucher!
  const response = await api.createMercadoPagoPurchase({
    product_id: props.product.id, // Original product ID
    quantity: 1,
    total_price: discountedPrice.value, // Original discount price
  });
}
```

### **2. No Voucher System**
**Problem**: No mechanism to track transferred discount rights
**Impact**: Even if purchase worked, buyers couldn't redeem their vouchers

### **3. Revenue Distribution Not Applied**
**Problem**: `marketplace_sale` invoice type exists but never used
**Impact**: No proper revenue sharing between seller, business, and platform

### **4. UI/UX Confusion**
**Problem**: Same ProductItem component for direct purchases and marketplace vouchers
**Impact**: Users don't understand they're buying access rights, not products

## 🎯 Required Implementation

### **Phase 1: Marketplace Purchase Flow**
1. **New API Endpoint**: `POST /market-products/{id}/purchase`
2. **MarketProduct Purchase Controller**: Handle voucher transactions
3. **Invoice Creation**: Generate `marketplace_sale` invoices
4. **Revenue Distribution**: Apply marketplace rules
5. **Status Management**: Mark MarketProduct as 'sold'

### **Phase 2: Voucher System**
1. **MarketVoucher Model**: Track purchased discount rights
2. **Voucher Generation**: Create unique redemption codes
3. **Expiration Logic**: Handle voucher timeouts
4. **User Voucher Dashboard**: Show purchased vouchers

### **Phase 3: Redemption Flow**
1. **Voucher Validation**: Verify codes at original businesses
2. **Second Purchase Flow**: Convert voucher to actual product purchase
3. **Business Integration**: Allow businesses to validate vouchers
4. **Redemption Tracking**: Mark vouchers as used

### **Phase 4: Enhanced UX**
1. **Marketplace-Specific UI**: Different ProductItem for marketplace
2. **Clear Value Proposition**: Show voucher details vs product details
3. **Seller Dashboard**: Track marketplace sales and earnings
4. **Buyer Dashboard**: Manage purchased vouchers

## 💡 Business Logic Examples

### **Example Scenario**
1. **María** has Buenos Aires plan, can buy "Pizza 30% off" at $10 (original $14.28)
2. **María** lists her discount access for $8 on marketplace
3. **Juan** (no plan) buys María's voucher for $8
4. **Revenue Split**: María gets $5.60, Business gets $1.60, Platform gets $0.80
5. **Juan** receives voucher code to buy pizza at 30% off
6. **Juan** goes to pizza place, uses voucher, pays $10 for pizza
7. **Business** receives $10 for actual pizza sale

### **Technical Flow**
```
1. MarketProduct.create(product_id: pizza, user_id: maria, price: 8)
2. Juan purchases voucher → Invoice(type: marketplace_sale, total: 8)
3. MarketVoucher.create(buyer: juan, seller: maria, product: pizza)
4. MarketProduct.update(status: 'sold')
5. Juan redeems voucher → Purchase(product: pizza, price: 10, voucher_id: X)
6. MarketVoucher.update(status: 'redeemed')
```

## 📋 Next Steps for Implementation

### **Immediate Priorities**
1. Fix marketplace purchase flow (currently completely broken)
2. Implement voucher system for tracking transferred rights
3. Create proper UI distinction between products and vouchers
4. Add revenue distribution for marketplace sales

### **Future Enhancements**
1. Voucher expiration and renewal systems
2. Business dashboard for voucher validation
3. Advanced marketplace features (search, filters, categories)
4. Mobile voucher redemption (QR codes, etc.)

---

**Current State**: 50% complete marketplace with solid foundation but missing core purchase functionality
**Business Impact**: Users can list vouchers but cannot buy them, making marketplace non-functional
**Priority**: HIGH - Core revenue-generating feature is broken