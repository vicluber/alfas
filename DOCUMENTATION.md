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
- **checkStatus()** - Live plan status check (acquisition_method, active dates) → ProductsList.vue, External.vue

## ProductController  
- **index()** - List business products → Business dashboard
- **store()** - Business creates discount product → CreateProduct.vue
- **show()** - Single product details → Product detail views
- **update()** - Modify existing product → Business dashboard
- **destroy()** - Delete product → Business dashboard

## PurchaseController
- **store()** - Direct product purchase → ProductItem.vue buy button
- **startMercadoPago()** - Product purchase via MercadoPago → ProductItem.vue buy button  
- **mercadoPagoCallback()** - Payment confirmation, creates purchase record

## MarketProductController
- **index()** - Public marketplace products list → MarketProducts.vue, External.vue marketplace
- **store()** - Publish product for resale → ProductItem.vue sell button (acquisition_method = 'purchase' only)

## BusinessController
- **index()** - List businesses for admin → Admin dashboard
- **store()** - Admin creates new business → Admin dashboard
- **businessesForTourist()** - Businesses with products for clients → External.vue, client dashboard
- **show()** - Single business details with products → ProductsList.vue (/client/business/{id}/products)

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