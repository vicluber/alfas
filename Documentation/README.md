# Alfas Platform Documentation

Comprehensive technical documentation for the Alfas discount voucher platform.

---

## 📚 Table of Contents

### Core System Architecture

1. **[Products and Vouchers System](./ProductsAndVouchers.md)** ⭐ **START HERE**
   - How the product/voucher system actually works
   - Database architecture and filtering logic
   - Common misconceptions clarified
   - **Read this first** to understand naming vs. reality

2. **[Login and Session Flow](./Login.md)**
   - Laravel Sanctum SPA authentication
   - Session-based auth for browser, token support for mobile
   - Frontend/backend touchpoints

### Business Logic & Features

3. **[MercadoPago OAuth Integration](./MercadoPagoOAuth.md)**
   - OAuth 2.0 authentication flow with MercadoPago
   - PKCE security implementation
   - Automatic token refresh system
   - Business account connection workflow
   - Dev payment bypass (local only)

4. **[Revenue Distribution](./RevenueDistribution.md)**
   - How marketplace revenue is split between stakeholders
   - Platform markup calculation
   - Business expected price vs. customer payment
   - Amount sources and distribution rules

5. **[Plan System & Expiration](./PlanExpiration.md)**
   - Plan expiration automation
   - Automatic marketplace listing of unredeemed vouchers
   - Neighborhood vs. city-wide plans
   - seller_type: 'platform' vs 'client' (deprecated)

6. **[Credit Management](./CreditManagement.md)**
   - Cash-out system for revenue recipients
   - MercadoPago payouts
   - Credit balance tracking
   - Withdrawal history

7. **[Dev Payment Bypass](./DevPaymentBypass.md)**
   - Local-only MercadoPago bypass for testing
   - Configuration and safety notes
   - Mocked preference and payment flow

8. **[Purchase Context Fix](./PurchaseContextFix.md)**
   - Local vs marketplace purchase context
   - Root cause of misclassified purchases
   - Context-required backend logic

9. **[Marketplace Seller Refactor TODO](./RefactorTodoMarketplaceSeller.md)**
   - Legacy seller attribution notes
   - Current intended business rules
   - Planned refactor scope

### Legacy & Historical

10. **Voucher Products Paradigm** (See root: `VOUCHER-PRODUCTS-PARADIGM.md`)
   - ⚠️ **Historical reference** - Contains outdated info about manual marketplace selling
   - See deprecation notice at top of file
   - Use `ProductsAndVouchers.md` for current architecture

11. **Global Market Flow** (See root: `GlobalMarketFlow.md`)
   - ⚠️ **Partially outdated** - Describes removed manual selling feature
   - Platform-initiated listing still accurate

---

## 🚀 Quick Start

### For Developers New to the Project

1. **Read [Products and Vouchers System](./ProductsAndVouchers.md)** - Understand core concept
2. **Read [Login and Session Flow](./Login.md)** - Authentication basics
3. **Check root `CLAUDE.md`** - Development guidelines and conventions
4. **Review `README.md`** (root) - Project setup instructions

### For Understanding Specific Features

- **How discounts work?** → [Products and Vouchers System](./ProductsAndVouchers.md)
- **How authentication works?** → [Login and Session Flow](./Login.md)
- **How MercadoPago OAuth works?** → [MercadoPago OAuth Integration](./MercadoPagoOAuth.md)
- **How to bypass payments locally?** → [Dev Payment Bypass](./DevPaymentBypass.md)
- **How revenue is distributed?** → [Revenue Distribution](./RevenueDistribution.md)
- **How plans expire?** → [Plan System & Expiration](./PlanExpiration.md)
- **How cash-outs work?** → [Credit Management](./CreditManagement.md)
- **Why local purchases were treated as marketplace?** → [Purchase Context Fix](./PurchaseContextFix.md)

---

## 📁 Documentation Organization

### `/Documentation/` (This folder)
**Purpose**: Clear, authoritative, up-to-date feature documentation
- One file per major feature/system
- Technical but readable
- Explains "what", "how", and "where"
- Maintained and current

### Root `.md` Files
**Purpose**: Technical deep-dives, implementation notes, historical context
- Some files are historical/outdated (check deprecation notices)
- Implementation-specific details
- May contain legacy information

### `CLAUDE.md` (Root)
**Purpose**: AI assistant development guidelines
- Coding conventions
- Project structure
- Common commands
- Critical rules for Claude Code

---

## ⚠️ Important Notes

### Deprecated Features (2025-01-31)

**Manual Marketplace Selling ("Vender" Button)**
- ❌ Clients can NO LONGER manually list products to marketplace
- ✅ Only platform auto-lists via plan expiration
- Files with outdated info: `VOUCHER-PRODUCTS-PARADIGM.md`, `GlobalMarketFlow.md`

### Database Naming vs. Reality

The database uses confusing names:
- `products` → Actually discount offer **templates**
- `purchases` → Actually voucher **redemptions**
- `market_products` → Actually marketplace **listing references**

See [Products and Vouchers System](./ProductsAndVouchers.md) for full explanation.

---

## 🔄 Migration & Historical Context

### Why Are Some Files in Root?

Many MD files remain in root for historical reasons:
- Created during rapid development
- Contain implementation details and decision rationale
- Referenced in git history and team discussions
- Will be gradually migrated to `/Documentation/` or archived

### Documentation Standards (Going Forward)

New documentation should:
1. ✅ Be placed in `/Documentation/` folder
2. ✅ Follow the style of `Login.md` and `ProductsAndVouchers.md`
3. ✅ Include clear sections: Concept, Architecture, Flow, Touchpoints
4. ✅ Avoid time-based references ("currently", "recently") - use dates
5. ✅ Update this README index when adding new files

---

## 🛠️ Technical References

### Database Schema
- **Products**: Discount templates (infinite supply)
- **Purchases**: Redemption records (one per user per product)
- **Market Products**: Marketplace listings (references, not copies)
- **Plans**: Access grants to location/module products
- **Invoices**: Payment records with revenue distribution data

### Key Controllers
- `ProductController`: Product listing and filtering
- `PurchaseController`: Purchase flow and MercadoPago
- `BusinessController`: Business listing for plans
- `BusinessMercadoPagoController`: OAuth integration with MercadoPago
- `MarketProductController`: Marketplace operations
- `PlanController`: Plan management and expiration

### Key Services
- `PaymentProcessingService`: 7-step payment processing
- `RevenueDistributionService`: Revenue split calculations
- `PlanService`: Plan creation and pricing
- `MercadoPagoService`: MercadoPago API wrapper and OAuth support

### Frontend Structure
```
resources/js/
├── components/
│   ├── common/              # Reusable components
│   │   ├── form-fields/     # Custom form components (ALWAYS USE)
│   │   ├── ProductItem.vue
│   │   ├── ProductsList.vue
│   │   └── MarketplaceProductItem.vue
│   ├── dashboards/          # Role-specific dashboards
│   └── views/               # Public pages
├── services/
│   ├── api.js               # API client
│   └── hydrateStores.js     # Store initialization
└── stores/                  # Pinia state management
```

---

## 📝 Contributing to Documentation

When documenting new features:

1. **Create file in `/Documentation/`**
   ```bash
   touch Documentation/YourFeature.md
   ```

2. **Follow established structure**
   - Clear concept explanation
   - Database architecture
   - How it works (step-by-step)
   - Frontend/backend touchpoints
   - Common misconceptions

3. **Update this README**
   - Add to appropriate section
   - Include brief description
   - Link from Quick Start if major feature

4. **Use clear, technical language**
   - Explain "why" not just "what"
   - Include code examples
   - Reference specific files with line numbers where relevant

---

## 🔗 External Resources

- **Laravel Sanctum**: https://laravel.com/docs/sanctum
- **MercadoPago API**: https://www.mercadopago.com.ar/developers
- **Vue 3**: https://vuejs.org/
- **Pinia**: https://pinia.vuejs.org/
- **PrimeVue**: https://primevue.org/

---

## 📧 Questions?

For questions about:
- **Architecture decisions**: Check git history and commit messages
- **Current implementation**: Read relevant `/Documentation/` file
- **Legacy features**: Check root MD files (with deprecation awareness)
- **Development setup**: See root `README.md` and `CLAUDE.md`

---

**Last Updated**: 2026-01-06
**Documentation Version**: 1.0
**Platform Version**: See `composer.json` and `package.json`
