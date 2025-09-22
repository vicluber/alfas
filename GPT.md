# GPT System Documentation - Alfas Project

## Overview

The Alfas Project is a comprehensive Laravel + Vue.js application for managing an "Infinite Savings Plan" ecosystem. It connects tourism agencies, local businesses, accommodations, and individual users in a collaborative discount marketplace platform.

## Core Business Logic

### User Roles & Ecosystem

1. **Administrator (`admin`)**: System management, onboarding agencies and businesses
2. **Agency User (`agency_user`)**: Sells plans to clients, creates agreements with businesses
3. **Business User (`business_user`)**: Creates and manages discounted products
4. **Host User (`host_user`)**: Accommodation partners who distribute plans to guests
5. **Client (`client`)**: Unified end-user role with plan-based feature access

### Key Business Concepts

- **Plans**: Time-limited access to local discounts in specific cities
- **Agreements**: Partnerships between agencies and businesses for profit sharing
- **Products**: Discounted items/services offered by businesses
- **Market Products**: Unused discounts resold on global marketplace
- **Alfa Modules**: Geographic zones that segment the platform by region

## Technical Architecture

### Backend (Laravel)

#### Core Models & Relationships

```
Users (Authentication Layer)
├── person_id → Person (Profile Data)
├── role (admin, agency_user, business_user, host_user, client)
├── alfa_module_id → AlfaModule (Geographic Segmentation)
└── Plans (via email relationship)

Person (Profile/Identity Layer)
├── business_id → Business (Optional: if user works for business)
├── agency_id → Agency (Optional: if user works for agency)
├── city_id → City (Geographic Location)
├── state_id → State (Geographic Location)
├── neighborhood_id → Neighborhood (Geographic Location)
└── User (1:1 relationship)

Business (Service Providers)
├── city_id → City
├── state_id → State 
├── neighborhood_id → Neighborhood
├── alfa_module_id → AlfaModule
├── logo_id → File
├── Products[] (1:many)
├── People[] (1:many - employees)
└── Agreements[] (1:many - with agencies)

Agency (Sales Organizations)
├── owner_id → Person
├── city_id → City
├── state_id → State
├── neighborhood_id → Neighborhood
├── alfa_module_id → AlfaModule
├── Agreements[] (1:many - with businesses)
└── Invoices[] (1:many - sales records)

Product (Discount Offerings)
├── business_id → Business
├── file_id → File (Product image)
├── alfa_module_id → AlfaModule
├── MarketProduct (1:1 - if listed for resale)
└── Purchase[] (1:many - purchase history)

Plan (User Access Periods)
├── user_email → User.email (Can exist before user registers)
├── invoice_id → Invoice
├── city_id → City (Where plan is valid)
├── alfa_module_id → AlfaModule
├── file_id → File (Plan documentation)
├── acquisition_method (direct, agency, invitation)
├── active (boolean)
├── starting_date, ending_date
└── token (for invitation acceptance)

Agreement (Business-Agency Partnerships)
├── business_id → Business
├── agency_id → Agency
├── profit (percentage sharing)
├── start_date, end_date
├── host_email (accommodation contact)
├── token (for invitation acceptance)
└── accepted (boolean)

Invoice (Financial Transactions)
├── buyer_person_id → Person
├── seller_person_id → Person  
├── invoice_type (plan_purchase, product_purchase, agency_sale, marketplace_sale)
├── total_price
├── MercadoPagoInvoice (1:1 - payment processing)
├── Plan (1:1 - if plan purchase)
└── Purchase[] (1:many - if product purchases)

Purchase (Product Transactions)
├── user_id → User
├── product_id → Product
├── invoice_id → Invoice
├── quantity, total_price

MarketProduct (Resale Marketplace)
├── product_id → Product (Original discount)
├── user_id → User (Original owner)
├── price (Resale price)
└── status (available, sold)

Geographic Hierarchy:
State → City → Neighborhood

AlfaModule (Geographic Segmentation)
├── Polymorphic relationships to States, Cities, Neighborhoods
├── Users[], Businesses[], Agencies[], Products[], Plans[]
└── Used to segment platform by geographic regions
```

#### Key Model Features

**User Model** (`app/Models/User.php`):
- Implements `MustVerifyEmail` for email verification
- Uses Sanctum for API authentication
- Has plan status methods: `hasActivePlan`, `activePlans()`, `getActivePlanAttribute()`
- Role-based access via `hasRole()` method

**Person Model** (`app/Models/Person.php`):
- Central profile data separated from authentication
- Links to Business/Agency for role-based data
- Geographic location via city/state/neighborhood

**Plan Model** (`app/Models/Plan.php`):
- Links to users via email (allows plans before registration)
- Active plan determination via date ranges
- Multiple acquisition methods (direct purchase, agency sale, invitation)

**Invoice Model** (`app/Models/Invoice.php`):
- Tracks buyer/seller for all transactions
- Type-based categorization for different transaction flows
- Links to MercadoPago for payment processing

### API Structure

#### Authentication & Public Routes
```
POST /api/register - User registration
POST /api/login - User authentication  
POST /api/logout - User logout
GET /api/session-check - Session validation
POST /api/forgot-password - Password reset initiation
POST /api/reset-password - Password reset completion
GET /api/email/verify/{id}/{hash} - Email verification
POST /api/email/verification/resend - Resend verification

GET /api/states - List all states
GET /api/cities - List all cities
GET /api/neighborhoods - List all neighborhoods
GET /api/neighborhoods/city/{cityId} - Neighborhoods by city

GET /api/market-products - Public marketplace listings
POST /api/plans/accept - Accept plan invitation (public)
POST /api/invitations/accept - Accept system invitation (public)
POST /api/agreements/accept - Accept agreement invitation (public)
```

#### Admin Routes (`/api/admin/*`)
*Requires: `auth:sanctum`, `verified`, `role:admin`*

```
# Entity Management (Full CRUD)
GET|POST|PUT|DELETE /api/admin/people - People management
GET|POST|PUT|DELETE /api/admin/businesses - Business management  
GET|POST|PUT|DELETE /api/admin/agencies - Agency management
GET|POST|PUT|DELETE /api/admin/products - Product management
GET|POST|PUT|DELETE /api/admin/plans - Plan management
GET|POST|PUT|DELETE /api/admin/invoices - Invoice management
GET|POST|PUT|DELETE /api/admin/purchases - Purchase management
GET|POST|PUT|DELETE /api/admin/agreements - Agreement management
GET|POST|PUT|DELETE /api/admin/users - User management
GET|POST|PUT|DELETE /api/admin/neighborhoods - Neighborhood management

# Geographic Data
GET /api/admin/cities/state/{stateId} - Cities by state

# Alfa Module Management
GET|POST|PUT|DELETE /api/admin/alfa-modules - Module management
GET|POST|DELETE /api/admin/module-assignments - Geographic assignments

# Invitation System
POST /api/admin/invitations - Send system invitations
```

#### Agency Routes (`/api/agency/*`)
*Requires: `auth:sanctum`, `verified`, `role:agency_user`*

```
POST /api/agency/createSale - Create plan sale
POST /api/agency/createAgreement - Create business agreement
GET /api/agency/invoices - Agency's invoices
GET /api/agency/agreements/{agency} - Agency's agreements
GET /api/agency/sale/{saleID} - Specific sale details
GET /api/agency/cities/state/{stateId} - Cities by state
POST /api/agency/upload - File upload
```

#### Business Routes (`/api/business/*`) 
*Requires: `auth:sanctum`, `verified`, `role:business_user`*

```
GET|POST|PUT|DELETE /api/business/products - Product management
POST /api/business/logo - Business logo upload
```

#### Host Routes (`/api/host/*`)
*Requires: `auth:sanctum`, `verified`, `role:host_user`*

```
GET /api/host/agreements/business/{business} - Business agreements
POST /api/host/plans - Create plan invitation
```

#### Client Routes (`/api/tourist/*`)
*Requires: `auth:sanctum`, `verified`, `role:client`*
*Note: Uses legacy `/tourist` prefix for backward compatibility*

```
# Product Access (Plan-dependent)
GET /api/tourist/products - Available discounted products
GET /api/tourist/business/{business}/products - Products by business
GET /api/tourist/businesses - Available businesses

# Purchasing
POST /api/tourist/purchases - Direct purchase
POST /api/tourist/purchases/mercadopago - MercadoPago purchase

# Marketplace
POST /api/tourist/market-products - List product for resale
```

#### Payment Processing Routes

```
# MercadoPago Integration
POST /api/plans/mercadopago - Start plan payment
GET /api/mercadopago/plan/callback - Plan payment callback
POST /api/plans/check-status - Check plan payment status
GET /api/mercadopago/purchase/callback - Purchase payment callback
```

#### Shared Authenticated Routes
*Requires: `auth:sanctum`, `verified`*

```
GET /api/user - Current user data
GET /api/cities/state/{stateId} - Cities by state
POST /api/upload - File upload
```

### Frontend (Vue.js)

#### State Management (Pinia Stores)

**Store Architecture Pattern**:
```javascript
// Standard store pattern used across all stores
export const useExampleStore = defineStore('example', () => {
  // State
  const items = ref([]);
  const isLoaded = ref(false);
  const isLoading = ref(false);

  // Actions with caching
  const loadItems = async (force = false) => {
    if (isLoaded.value && !force) return items.value;
    if (isLoading.value) return items.value;
    
    isLoading.value = true;
    try {
      const response = await api.getItems();
      items.value = response.data;
      isLoaded.value = true;
      return items.value;
    } finally {
      isLoading.value = false;
    }
  };

  return { items, isLoaded, isLoading, loadItems };
});
```

**Store Separation Architecture** (Critical):
```javascript
// ❌ OLD: Everything in userStore
const { firstName, businessName, agencyId } = storeToRefs(userStore);

// ✅ NEW: Separated by responsibility
const userStore = useUserStore();        // Auth data only
const peopleStore = usePeopleStore();    // Person profile data
const businessStore = useBusinessStore(); // Business data

const { role, email } = storeToRefs(userStore);
const { firstName, lastName, cityId, businessId, agencyId } = storeToRefs(peopleStore);
const { businessName, businessAddress } = storeToRefs(businessStore);
```

**Key Stores**:

1. **`useUserStore`** - Authentication & session
   - `user`, `userId`, `role`, `isLoggedIn`, `email`
   - `setUser()`, `clearUser()`
   - Automatically hydrates people/business stores on login

2. **`usePeopleStore`** - Person profile data
   - `currentPerson`, `people[]`
   - Computed: `firstName`, `lastName`, `cityId`, `businessId`, `agencyId`
   - `loadPeople()`, `setCurrentPerson()`, `clearCurrentPerson()`

3. **`useBusinessStore`** - Business data
   - `currentBusiness`, `businesses[]`
   - Computed: `businessName`, `businessAddress`, `businessLogoUrl`
   - `loadBusinessesForCity()`, `setCurrentBusiness()`

4. **Geographic Stores**:
   - `useCityStore` - City data with state relationships
   - `useStateStore` - State/province data
   - `useNeighborhoodStore` - Neighborhood data

5. **Entity Stores**:
   - `useAgencyStore` - Agency management
   - `useProductStore` - Product management
   - `useInvoiceStore` - Invoice/sales tracking
   - `useAgreementStore` - Agreement management

#### Component Architecture

```
resources/js/components/
├── common/                 # Shared components
│   ├── form-fields/       # Reusable form inputs
│   └── [utility-components]
├── dashboards/            # Role-specific dashboards
│   ├── admin-components/   # Admin-only components
│   ├── agency-components/  # Agency user components
│   ├── business-components/ # Business user components
│   ├── host-components/    # Host user components
│   └── client-components/  # Client user components
└── views/                 # Public pages (auth, landing)
```

#### API Service Architecture

**Centralized API Client** (`resources/js/services/api.js`):
- Axios-based client with CSRF protection
- Role-based endpoint organization
- Automatic loading state management
- Interceptors for auth and loading states

```javascript
// Role-based prefixes
const ADMIN_PREFIX = '/admin';
const AGENCY_PREFIX = '/agency';  
const BUSINESS_PREFIX = '/business';
const HOST_PREFIX = '/host';
const TOURIST_PREFIX = '/tourist'; // Used by client role

// Example API methods
async login(credentials) {
  await getCsrfCookie();
  return apiClient.post('/login', credentials);
}

// Admin methods
getPeople() { return apiClient.get(`${ADMIN_PREFIX}/people`); }
createBusiness(data) { return apiClient.post(`${ADMIN_PREFIX}/businesses`, data); }

// Agency methods  
createPlanSale(data) { return apiClient.post(`${AGENCY_PREFIX}/createSale`, data); }
getInvoices() { return apiClient.get(`${AGENCY_PREFIX}/invoices`); }

// Business methods
createProduct(data) { return apiClient.post(`${BUSINESS_PREFIX}/products`, data); }
updateBusinessLogo(data) { return apiClient.post(`${BUSINESS_PREFIX}/logo`, data); }

// Client methods (uses tourist prefix for backward compatibility)
getTouristProducts() { return apiClient.get(`${TOURIST_PREFIX}/products`); }
createPurchase(data) { return apiClient.post(`${TOURIST_PREFIX}/purchases`, data); }
```

## Critical System Changes

### 1. Role Unification (September 2024)
**Previous**: Separate `tourist` and `external_user` roles
**Current**: Unified `client` role with plan-based feature access

```javascript
// OLD: Role-based access
if (userRole === 'tourist') {
  // Show local businesses + marketplace
} else if (userRole === 'external_user') {
  // Show marketplace only
}

// NEW: Plan-based access
if (planStatus.is_currently_active) {
  // Show local businesses + marketplace (tourist features)
} else {
  // Show marketplace + plan teaser (external features)  
}
```

### 2. Store Separation (December 2024)
**Critical Breaking Change**: Person and business data moved to dedicated stores

- `useUserStore()`: Only auth data (`user`, `role`, `email`, `isLoggedIn`)
- `usePeopleStore()`: Person data (`firstName`, `lastName`, `cityId`, `businessId`)
- `useBusinessStore()`: Business data (`businessName`, `businessAddress`)

### 3. Enhanced Invoice Tracking (September 2024)
All invoices now track transaction parties:
- `buyer_person_id`: Person making purchase
- `seller_person_id`: Person providing service
- `invoice_type`: Transaction categorization
  - `plan_purchase`: User → Alfas platform
  - `product_purchase`: User → Business
  - `agency_sale`: Client → Agency
  - `marketplace_sale`: User → Original discount owner

## Database Schema Overview

### Core Tables

**users** - Authentication layer
- `id`, `username`, `email`, `password`, `role`, `person_id`, `alfa_module_id`
- `email_verified_at`, `is_new`

**people** - Profile/identity layer  
- `id`, `first_name`, `last_name`, `city_id`, `state_id`, `neighborhood_id`
- Optional: `business_id`, `agency_id`

**businesses** - Service providers
- `id`, `name`, `city_id`, `state_id`, `neighborhood_id`, `alfa_module_id`
- `tax_number`, `logo_id`

**agencies** - Sales organizations
- `id`, `name`, `owner_id`, `city_id`, `state_id`, `neighborhood_id`
- `company_email`, `tax_number`, `alfa_module_id`

**products** - Discount offerings
- `id`, `business_id`, `name`, `description`, `price`, `discount`
- `file_id`, `alfa_module_id`

**plans** - User access periods
- `id`, `user_email`, `invoice_id`, `city_id`, `alfa_module_id`
- `token`, `active`, `acquisition_method`, `starting_date`, `ending_date`

**agreements** - Business-agency partnerships
- `id`, `business_id`, `agency_id`, `profit`, `start_date`, `end_date`
- `host_email`, `token`, `accepted`

**invoices** - Financial transactions
- `id`, `total_price`, `invoice_id`, `buyer_person_id`, `seller_person_id`
- `invoice_type`

**purchases** - Product transactions
- `id`, `user_id`, `product_id`, `invoice_id`, `quantity`, `total_price`

**market_products** - Resale marketplace
- `id`, `product_id`, `user_id`, `price`, `status`

**Geographic Tables**:
- `states` → `cities` → `neighborhoods` (hierarchical)

**alfa_modules** - Geographic segmentation
- `id`, `name`
- Polymorphic relationships to geographic entities
- Controls entity visibility by region

### Key Relationships

1. **User → Person → Business/Agency**: Identity and role hierarchy
2. **Agency → Agreements → Business**: Partnership relationships  
3. **Business → Products → MarketProducts**: Discount lifecycle
4. **User → Plans → City**: Access management
5. **Invoice → Purchases → Products**: Transaction tracking
6. **AlfaModule → [Geographic Entities]**: Regional segmentation

## Development Guidelines

### Authentication Flow
1. Login sets user data and triggers store hydration
2. Role-based routing redirects to appropriate dashboard
3. Store separation ensures clean data management
4. Plan status determines feature access for clients

### API Patterns
- Role-based route prefixes (`/admin`, `/agency`, `/business`, `/host`, `/tourist`)
- CSRF protection on all state-changing operations
- Sanctum middleware for authentication
- Email verification required for new accounts

### Frontend Patterns  
- Composition API with `<script setup>`
- Pinia stores with standardized caching patterns
- PrimeVue components with custom styling
- Role-based component organization

### Data Loading Strategy
- Static data (cities, states) loaded once on app init
- Role-specific data hydrated after authentication
- Caching with `isLoaded`/`isLoading` flags prevents duplicate requests
- Store separation for performance and maintainability

## Security Considerations

- Sanctum SPA authentication with CSRF protection
- Role-based access control at route and API levels  
- Email verification for account activation
- File upload validation and secure storage
- Geographic segmentation via Alfa Modules

## Payment Integration

### MercadoPago Integration
- Handles both plan purchases and product purchases
- Webhook callbacks for payment status updates
- Invoice generation for all transactions
- Support for both direct and marketplace sales

### Transaction Types
1. **Direct Plan Purchase**: User buys plan from platform
2. **Agency Plan Sale**: Agency sells plan to client
3. **Product Purchase**: User buys discounted product
4. **Marketplace Sale**: User buys resold discount

This documentation provides ChatGPT with comprehensive understanding of the Alfas system architecture, business logic, API structure, database relationships, and critical implementation details for effective assistance with the platform.