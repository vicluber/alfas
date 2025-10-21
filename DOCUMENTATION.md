# Alfas Project - Technical Feature Documentation

## AuthController
- **login()** - User authentication with email/password → Login.vue
- **register()** - New user registration → Register.vue  
- **logout()** - Session termination → Navbar logout button

## PlanController
- **store()** - Agency/host creates plan invitation with token → Agency/Host dashboards
- **startMercadoPagoPlanPurchase()** - User direct plan purchase via MercadoPago → AlfasPlanCard.vue
- **mercadoPagoPlanCallback()** - MercadoPago payment confirmation, creates active plan
- **acceptInvitation()** - User accepts plan invitation, creates account → Plan invitation emails
- **checkStatus()** - Live plan status check (acquisition_method, active dates) → Client dashboard, ProductsList.vue
- **⚠️ UNIFIED CLIENT ROLE**: All end users are 'client' role - access determined by active plan status, not role switching

## ProductController  
- **index()** - List business products → Business dashboard
- **store()** - Business creates discount product → CreateProduct.vue
- **show()** - Single product details → Product detail views
- **update()** - Modify existing product → Business dashboard
- **destroy()** - Delete product → Business dashboard
- **productsForClient()** - Products available to clients with active plans → Client dashboard
- **productsForClientBusiness()** - Products from specific business for clients → ProductsList.vue

## PurchaseController
- **store()** - Direct product purchase → ProductItem.vue buy button
- **startMercadoPago()** - Product purchase via MercadoPago → ProductItem.vue buy button  
- **mercadoPagoCallback()** - Payment confirmation, creates purchase record

## MarketProductController
- **index()** - Public marketplace products list → MarketProducts.vue, Client dashboard marketplace tab
- **store()** - Publish discount access for resale → ProductItem.vue sell button (clients with purchased plans only)
- **⚠️ INCOMPLETE**: Missing purchase functionality - users can list discount vouchers but cannot buy them
- **⚠️ MISSING**: Voucher system for tracking transferred discount rights
- **⚠️ MISSING**: Revenue distribution implementation for marketplace_sale transactions

## BusinessController
- **index()** - List businesses for admin → Admin dashboard
- **store()** - Admin creates new business → Admin dashboard
- **businessesForClient()** - Businesses with products for clients → Client dashboard (requires active plan)
- **show()** - Single business details with products → ProductsList.vue (/client/business/{id}/products)
- **uploadLogo()** - Business logo upload → Business dashboard
- **getBusinessLocations()** - Geographic business filtering by alfa module → Location selection

## AgencyController
- **index()** - List agencies for admin → Admin dashboard  
- **store()** - Admin creates new agency → Admin dashboard
- **getAgencyInvoices()** - Agency's invoice history → Agency dashboard
- **getAgencyAgreements()** - Agency's agreement list → Agency dashboard

## AgreementController
- **index()** - List agreements for admin → Admin dashboard
- **store()** - Create agency-business agreement → Agency dashboard
- **acceptInvitation()** - Business accepts agreement invitation → Agreement invitation emails
- **checkAgreementStatus()** - Agreement status for hosts → Host dashboard

## InvoiceController  
- **index()** - Invoice management → Admin/Agency dashboards
- **store()** - Create new invoice → System-generated from purchases/plans
- **Enhanced**: All invoices now track buyer_person_id, seller_person_id, and invoice_type
- **Invoice Types**: plan_purchase, product_purchase, agency_sale, marketplace_sale

## AlfaModuleController
- **index()** - List business modules (tourism, cosmetics) → Admin dashboard
- **store()** - Create new module → Admin dashboard
- **show()** - Single module details → Admin dashboard  
- **update()** - Modify module → Admin dashboard
- **destroy()** - Delete module → Admin dashboard

## ModuleAssignmentController
- **index()** - List module-location assignments → ModuleAssignments.vue (admin)
- **store()** - Assign module to state/city/neighborhood → ModuleAssignments.vue
- **destroy()** - Remove module assignment → ModuleAssignments.vue

## UserController
- **index()** - List all users → Admin dashboard
- **store()** - Admin creates new user → Admin dashboard
- **me()** - Current user profile → Authentication checks across app

## PersonController
- **index()** - List persons → Admin dashboard
- **store()** - Create person profile → User registration flows
- **update()** - Update person data → User settings

## InvitationController
- **accept()** - Accept various invitation types → Email invitation links

## Geographic Controllers (CityController, StateController, NeighborhoodController)
- **index()** - List geographic entities → hydrateStores.js, form dropdowns
- **getByState()** - Cities by state → Location selection forms
- **getByCity()** - Neighborhoods by city → Location selection forms

## FileUploadController
- **upload()** - Handle file uploads → Business logos, product images across dashboards

---

## 🏗️ Architecture Notes

### **Store Separation (December 2024)**
- **useUserStore()**: Authentication data only (user, userId, role, isLoggedIn, email)
- **usePeopleStore()**: Person data (firstName, lastName, address, businessId, agencyId, cityId)
- **useBusinessStore()**: Business data for business users (businessName, businessAddress, etc.)
- **Hydration**: `hydrateStores.js` loads role-appropriate data on app initialization

### **Unified Client Role System (September 2024)**
- **Single Role**: All end users are 'client' role regardless of plan status
- **Plan-Based Access**: Features determined by runtime plan status check, not role switching
- **API Compatibility**: Client role uses `/client/*` endpoints (migrated from `/tourist/*`)
- **Conditional Rendering**: Dashboard shows different features based on active plan status

### **Global Marketplace System Status**
- **Current State**: 50% complete - users can list discount vouchers but cannot purchase them
- **Missing**: Complete purchase flow, voucher management, revenue distribution implementation
- **Business Model**: Clients sell discount access rights (vouchers), not physical products
- **Documentation**: See `GlobalMarketFlow.md` for detailed analysis and implementation roadmap

### **Invoice System Enhancement (September 2024)**
- **Enhanced Tracking**: All invoices track buyer_person_id, seller_person_id, invoice_type
- **Transaction Types**: plan_purchase, product_purchase, agency_sale, marketplace_sale
- **Revenue Distribution**: Percentage-based system exists but marketplace_sale implementation missing