# CLAUDE.md - Alfas Project Development Guidelines

## 🚨 CRITICAL INTERACTION RULE 🚨

**WHEN USER ASKS A QUESTION - JUST ANSWER, DON'T EDIT FILES!**

If the user is asking "WHY" something happens, asking for explanations, or asking questions about the codebase - DO NOT make any file changes. Just read files to understand and provide answers. Only edit files when explicitly asked to fix/implement something.

Examples:
- "Why is this CSS not working?" → READ files, EXPLAIN, don't edit
- "What does this function do?" → READ files, EXPLAIN, don't edit  
- "Fix this CSS" → READ files, then EDIT to fix
- "Implement this feature" → READ files, then EDIT to implement

## ⚠️ CRITICAL ARCHITECTURE CHANGE - STORE SEPARATION ⚠️

**🚨 VERY IMPORTANT: User vs People vs Business Store Separation (December 2024)**

**BREAKING CHANGE**: Person and business data have been separated into dedicated stores:

**❌ OLD (DEPRECATED - WILL CAUSE ERRORS):**
```javascript
const userStore = useUserStore();
const { firstName, lastName, address, businessId, agencyId, cityId } = storeToRefs(userStore);
```

**✅ NEW (REQUIRED):**
```javascript
const userStore = useUserStore();       // Auth data only
const peopleStore = usePeopleStore();   // Person data only  
const businessStore = useBusinessStore(); // Business data only (for business users)

const { role, email } = storeToRefs(userStore);
const { firstName, lastName, address, businessId, agencyId, cityId } = storeToRefs(peopleStore);
const { businessName, businessAddress, businessCityName } = storeToRefs(businessStore);
```

**Key Changes:**
- `useUserStore()`: Only handles `user`, `userId`, `role`, `isLoggedIn`, `email`
- `usePeopleStore()`: Handles all person data via `currentPerson` object + computed properties
- `useBusinessStore()`: Handles current business data via `currentBusiness` object + computed properties
- `hydrateStores.js`: Updated to use `peopleStore.businessId` and `peopleStore.agencyId`
- Person and business data are set/cleared automatically when user logs in/out

**If you see errors about missing properties like `firstName`, `businessId`, `businessName`, etc.:**
1. Check if component imports the correct stores (`usePeopleStore`, `useBusinessStore`)
2. Verify it's using `peopleStore` for person data, not `userStore`
3. Verify it's using `businessStore` for business data (name, address, etc.)
4. Update any remaining `userStore.businessId` → `peopleStore.businessId`
5. Business users automatically get their business data in `businessStore.currentBusiness`

## ⚠️ CRITICAL ARCHITECTURE CHANGE - UNIFIED CLIENT ROLE ⚠️

**🚨 VERY IMPORTANT: Tourist and External User Role Unification (September 2024)**

**BREAKING CHANGE**: The `tourist` and `external_user` roles have been unified into a single `client` role with plan-based feature access:

**❌ OLD (DEPRECATED - WILL CAUSE ERRORS):**
```javascript
// Role switching logic
if (userRole === 'tourist') {
  // Show local businesses + marketplace
} else if (userRole === 'external_user') {
  // Show only marketplace + plan teaser
}
```

**✅ NEW (REQUIRED):**
```javascript
// Plan-based feature access
if (planStatus.is_currently_active) {
  // Show local businesses + marketplace (tourist features)
} else {
  // Show marketplace + plan teaser (external features)
}
```

**Key Changes:**
- **Single Role**: All end users are now `client` role regardless of plan status
- **Plan-Based Access**: Features determined by runtime plan status check, not role
- **No Role Switching**: Users stay `client` when buying/expiring plans
- **Unified Dashboard**: Single `/client` route with conditional rendering
- **API Compatibility**: Client role uses legacy `/tourist/*` endpoints for backwards compatibility

**Migration Summary:**
- All existing `tourist` and `external_user` accounts converted to `client`
- Routes updated from `/tourist` and `/external` to `/client`
- Controllers updated to check for `client` role instead of `tourist`
- Plan expiration command updated to mark plans inactive (not change roles)
- Unified dashboard component with conditional plan-based rendering

## ⚠️ RECENT ENHANCEMENT - INVOICE SYSTEM ⚠️

**🚨 IMPORTANT: Enhanced Invoice Tracking (September 2024)**

**NEW FEATURES**: All invoices now properly track transaction parties and types:

**Invoice Fields Added:**
- `buyer_person_id`: Links to Person making the purchase  
- `seller_person_id`: Links to Person providing the service/product
- `invoice_type`: Categorizes transaction type

**Invoice Types:**
- `plan_purchase`: User buys plan directly → Buyer: User, Seller: Alfas (person_id 1)
- `product_purchase`: User buys discounted product → Buyer: User, Seller: Business owner
- `agency_sale`: Agency sells plan to client → Buyer: Client, Seller: Agency
- `marketplace_sale`: User buys resold discount → Buyer: User, Seller: Original discount owner

**Updated Controllers:**
- All invoice creation now includes proper buyer/seller tracking
- Provides complete audit trail for financial transactions
- Enables proper revenue sharing calculations

## Project Overview

Description:
The Infinite Savings Plan Application is a comprehensive platform designed to offer travelers and individual users access to discounted products in various cities. The application operates through partnerships with tourism agencies, local businesses, and accommodations, creating a collaborative ecosystem where all participants benefit.

Key Components:

Tourism Agency Integration: Travel agencies are required to include the Infinite Savings Plan as part of their travel packages. When a customer buys a travel package, they automatically receive access to the app’s discounts in their destination city.

Business Partnerships: Local businesses in different cities join the platform to offer their products at a discount. They can easily create and manage discounted listings through their business user accounts.

Accommodation Involvement: Agencies can partner with hotels, hostels, or other accommodations to distribute the plan to guests. Accommodations also earn a share of the revenue from discounts used by their guests.

Individual Users: Individuals can register independently and purchase the plan. They have the ability to resell unused discounts on a global marketplace within the app.

Global Discount Marketplace: Any unused discounts can be listed for resale in a global marketplace, allowing other users to purchase them. Agencies, businesses, and accommodations all receive a share of the discount revenue, ensuring mutual benefit.

Administrator Role: Administrators onboard agencies and businesses, providing them with accounts and tools to participate in the ecosystem.

User Roles:

Administrator: Manages invitations and onboarding for agencies and businesses.

Agency: Invites clients, partners with accommodations, and integrates the plan into travel packages.

Business: Creates and manages discounted product listings.

Client: Unified role for all end users. Access to features is determined by active plan status rather than role switching. Can purchase plans directly, receive plans from agencies, access local discounts when plan is active, and use the global marketplace for reselling.

## Core Architecture

### Backend (Laravel)
- **Framework**: Laravel with Sanctum authentication
- **Database**: MySQL with comprehensive migrations and seeders
- **Models**: User, Person, Business, Agency, Product, Agreement, Invoice, Plan, etc.
- **API Structure**: Role-based prefixed routes (`/admin`, `/agency`, `/business`, `/host`, `/client`)
- **Middleware**: Role-based access control with email verification

### Frontend (Vue.js)
- **Framework**: Vue 3 with Composition API
- **State Management**: Pinia stores
- **UI Library**: PrimeVue components with custom styling
- **Routing**: Vue Router with role-based guards
- **Build Tool**: Vite

## Technical Architecture Deep Dive

### File Structure & Organization

```
alfas/
├── app/                        # Laravel backend
│   ├── Http/
│   │   ├── Controllers/        # API controllers organized by role
│   │   │   ├── AdminController.php
│   │   │   ├── AgencyController.php
│   │   │   ├── BusinessController.php
│   │   │   └── ProductController.php
│   │   └── Middleware/         # Custom authentication/role middleware
│   ├── Models/                 # Eloquent models
│   └── Services/               # Business logic services
├── resources/
│   ├── css/                    # SCSS styling architecture
│   │   ├── app.scss           # Main entry point
│   │   ├── variables.scss     # Brand colors & design tokens
│   │   ├── components.scss    # Reusable component styles
│   │   ├── login.scss         # Page-specific styles
│   │   └── landing.scss       # Landing page styles
│   └── js/
│       ├── app.js             # Main Vue application entry
│       ├── components/        # Vue component organization
│       │   ├── common/        # Shared components
│       │   │   └── form-fields/ # Reusable form components
│       │   ├── dashboards/    # Role-specific dashboards
│       │   │   ├── admin-components/
│       │   │   ├── agency-components/
│       │   │   ├── business-components/
│       │   │   ├── host-components/
│       │   │   └── client-components/
│       │   └── views/         # Public pages (auth, landing)
│       ├── stores/            # Pinia state management
│       │   ├── user.js        # User authentication store
│       │   ├── city.js        # Geographic data store
│       │   ├── state.js       # State/province data store
│       │   └── [entity].js    # Entity-specific stores
│       ├── services/          # API and utility services
│       │   ├── api.js         # Centralized API service
│       │   └── hydrateStores.js # Data hydration logic
│       └── router/            # Vue Router configuration
├── database/
│   ├── migrations/            # Database schema migrations
│   └── seeders/               # Sample data for development
├── vite.config.js             # Build configuration
└── package.json               # Frontend dependencies
```

### Build System & Asset Pipeline

**Vite Configuration** (`vite.config.js`):
- **Entry Points**: `resources/css/app.scss`, `resources/js/app.js`
- **Path Aliases**: `@` maps to `resources/` for clean imports
- **SCSS Processing**: Automatic variables injection for brand colors
- **Hot Module Replacement**: Instant development feedback
- **Build Optimization**: Automatic chunking and minification

**SCSS Architecture**:
```scss
// variables.scss - Global design tokens
$brand-primary: #3291a1;
$brand-gradient: linear-gradient(135deg, #{$brand-primary} 0%, ...);

// components.scss - Reusable component patterns
.general-background {
  background: $brand-gradient;
  position: relative;
  
  &::before {
    // SVG dot pattern overlay
    background: url('data:image/svg+xml,...');
    opacity: 0.3;
    pointer-events: none;
  }
}

// Page-specific styles imported as needed
```

### API Architecture & Authentication

**Laravel Sanctum Integration**:
- **SPA Authentication**: Stateful authentication for single-page application
- **CSRF Protection**: Automatic token handling for all requests
- **Role-based Routes**: Organized by user role (`/admin/*`, `/agency/*`, etc.)

**API Service Pattern** (`resources/js/services/api.js`):
```javascript
// Centralized API service with role-based endpoints
class ApiService {
  // Admin endpoints
  async getAgencies() { return this.get('/admin/agencies'); }
  
  // Agency endpoints  
  async createAgreement(data) { return this.post('/agency/agreements', data); }
  
  // Business endpoints
  async createProduct(data) { return this.post('/business/products', data); }
  
  // Automatic CSRF and loading state management
  async request(method, url, data) {
    this.setLoading(true);
    try {
      const response = await axios({ method, url, data });
      return response;
    } finally {
      this.setLoading(false);
    }
  }
}
```

### State Management Architecture

**Pinia Store Pattern**:
Every store follows this standardized pattern for consistency and performance:

```javascript
// Example: resources/js/stores/city.js
import { defineStore } from 'pinia';
import { ref, computed } from 'vue';
import api from '../services/api';

export const useCityStore = defineStore('city', () => {
  // State
  const cities = ref([]);
  const isLoaded = ref(false);
  const isLoading = ref(false);

  // Getters
  const citiesByState = computed(() => (stateId) => 
    cities.value.filter(city => city.state_id === stateId)
  );

  // Actions
  const loadCities = async (force = false) => {
    if (isLoaded.value && !force) return cities.value;
    if (isLoading.value) return cities.value;
    
    isLoading.value = true;
    try {
      const response = await api.getCities();
      cities.value = response.data;
      isLoaded.value = true;
      return cities.value;
    } catch (error) {
      console.error('Error loading cities:', error);
      throw error;
    } finally {
      isLoading.value = false;
    }
  };

  return {
    cities,
    isLoaded,
    isLoading,
    citiesByState,
    loadCities
  };
});
```

**Store Hydration System** (`resources/js/services/hydrateStores.js`):
- **Performance Optimization**: Loads data once on app initialization
- **Role-based Loading**: Only loads relevant data per user role
- **Shared Promises**: Prevents duplicate API calls during concurrent access
- **Cache Management**: Intelligent cache invalidation strategies

### Component Architecture Patterns

**Form Field Components** (`resources/js/components/common/form-fields/`):
- **Standardized Interface**: All form fields follow same prop/event pattern
- **Validation Integration**: Built-in Yup validation support
- **Error Handling**: Consistent error display and styling
- **Accessibility**: ARIA labels and keyboard navigation

**Dashboard Components**:
- **Role Isolation**: Components organized by user role for security
- **Shared Logic**: Common functionality abstracted to mixins/composables
- **Lazy Loading**: Role-specific components loaded on demand

### Database Design Patterns

**Entity Relationships**:
```
Users (authentication) -> Persons (profile data) -> Business/Agency (role data)
                                                 -> Agreements -> Plans -> Invoices
States -> Cities -> Neighborhoods (geographic hierarchy)
Products -> Businesses (discount offerings)
```

**Migration Strategy**:
- **Sequential Numbering**: Logical migration ordering for schema evolution
- **Foreign Key Constraints**: Referential integrity at database level
- **Index Optimization**: Performance indexes on frequently queried fields

## Data Management Philosophy

### Static Data Hydration Strategy

**CRITICAL RULE**: Always handle data that doesn't change frequently through stores that are hydrated on app load. This improves performance and user experience by avoiding unnecessary API calls.

#### Data Categories:

**Static Data (Load Once on App Init)**:
- **Cities & States**: Geographic data loaded via `useCityStore()` and `useStateStore()`
- **User Profile Data**: Loaded once after authentication via `useUserStore()`
- **Reference Data**: Agencies, business listings, product catalogs

**Dynamic Data (Live Requests)**:
- **Transactional Data**: Invoices, purchases, real-time agreement status
- **User-Generated Content**: New products, agreements, sales
- **Time-Sensitive Data**: Payment status, notifications

#### Current Implementation:

The project implements this pattern through `hydrateStores.js` which:

1. **Common Data Loading**: Cities and states are loaded for all users
2. **Role-Based Hydration**: Additional data loaded based on user role:
   - `admin`: Agencies data
   - `agency_user`: Invoices and agreements for their agency
   - `host_user`: Agreements for their business
   - `business_user`: Products for their business  
   - `client`: Business listings (only when active plan exists)

3. **Caching Strategy**: 
   - `isLoaded` flags prevent duplicate API calls
   - `commonDataPromise` ensures single shared request for common data
   - Store data persists until page refresh or explicit cache clear

### Store Patterns

All stores follow this pattern:
```javascript
// State management
const data = ref([]);
const isLoaded = ref(false);
const isLoading = ref(false);

// Loading with cache check
const loadData = async (force = false) => {
  if (isLoaded.value && !force) return data.value;
  if (isLoading.value) return data.value;
  
  // API call and state management
};
```

## User Roles & Permissions

### Role Hierarchy:
1. **Admin**: Full system access, manages all entities
2. **Agency User**: Creates sales, manages agreements, handles invoices
3. **Business User**: Manages products, uploads business logos
4. **Host User**: Views agreements, creates plan invitations
5. **Client**: Unified end-user role with plan-based feature access. Local businesses and purchases available when plan is active, marketplace always available

### Role-Based Data Access:
- Each role has specific API endpoints (`/admin/*`, `/agency/*`, `/business/*`, `/host/*`, `/client/*`)
- Route guards enforce role-based navigation
- Store hydration loads role-appropriate data
- **Client role**: Uses legacy `/tourist/*` API endpoints for backwards compatibility

## Development Conventions

### Code Style & Patterns

1. **Vue Components**:
   - Use Composition API with `<script setup>`
   - Organize components by role in dashboard folders
   - Shared components in `common/` directory
   - Form fields in `common/form-fields/`

2. **Component Reusability & Structure**:
   - **Self-contained styling**: Components should include their own spacing (margins, padding) to be reusable
   - **Consistent spacing**: Use standardized spacing (2rem margin-bottom for section-like components)
   - **No external styling dependencies**: Avoid adding component-specific styles in parent components
   - **Clear structure**: Components should work independently and maintain consistent appearance across usage
   - **Example**: `AlfasPlanCard` includes `margin-bottom: 2rem` so it can be dropped anywhere with consistent spacing

3. **Store Management**:
   - One store per entity type (user, city, state, product, etc.)
   - Always implement `isLoaded`/`isLoading` flags
   - Use computed properties for derived data
   - Follow the hydration pattern for static data

3. **API Integration**:
   - Use the centralized `api.js` service
   - All authenticated requests include CSRF protection
   - Loading states managed through interceptors
   - Role-based endpoint organization

4. **Component Organization**:
   ```
   components/
   ├── common/           # Shared components
   ├── dashboards/       # Role-specific dashboards
   │   ├── admin-components/
   │   ├── agency-components/
   │   ├── business-components/
   │   ├── host-components/
   │   └── client-components/
   └── views/            # Public pages (login, register, etc.)
   ```

5. **SCSS Structure & Component-Oriented Styling**:
   - **Component-specific SCSS files**: Always create separate `.scss` files for component-specific styles
   - **Global import in app.scss**: Import component styles in `resources/css/app.scss` for optimal performance
   - **Performance benefits**: Single CSS bundle, better browser caching, no style duplication
   - **Maintainability**: Each component's styles are isolated and easy to manage
   
   **Structure:**
   ```
   resources/css/
   ├── app.scss              # Main entry point with all imports
   ├── variables.scss         # Brand colors & design tokens  
   ├── components.scss        # Shared component patterns
   ├── plan-status.scss       # Plan status component styles
   ├── user-settings.scss     # User settings component styles
   └── landing.scss           # Landing page styles
   ```
   
   **Import pattern in app.scss:**
   ```scss
   @import 'variables';
   @import 'bootstrap/scss/bootstrap'; 
   @import 'components';
   @import 'plan-status';        // Component-specific styles
   @import 'user-settings';     // Component-specific styles
   @import 'landing';
   ```

### Database Conventions

- **Relationships**: Person belongs to Business/Agency, User belongs to Person
- **Soft Deletes**: Not implemented, use status flags where needed
- **Migrations**: Comprehensive with proper foreign keys
- **Seeders**: Available for all major entities

## Development Workflow

### Local Development Setup:
```bash
# Environment setup
cp sample-env .env
ddev start
ddev exec php artisan migrate --seed
npm run dev
```

**IMPORTANT**: The development server (`npm run dev`) is always running in the background during development. Do not attempt to start it again or check if it's running - it's persistent throughout the development session.

### Data Loading Guidelines

**DO**:
- Load static reference data (cities, states, user profile) once on app init
- Use store hydration for role-appropriate data
- Implement proper loading states and error handling
- Cache data appropriately with `isLoaded` flags

**DON'T**:
- Make API calls for static data on every component mount
- Load all data regardless of user role
- Skip loading states or error handling
- Ignore the established store patterns

### Authentication Flow

1. **Login**: Sets user data in store, triggers store hydration
2. **Session Check**: Validates existing sessions on app load  
3. **Role Routing**: Automatic redirection based on user role
4. **Data Hydration**: Loads role-appropriate data after authentication

### Testing & Quality

- **Frontend**: Component testing recommended for complex forms
- **Backend**: Feature tests exist for MercadoPago and purchase flows
- **Manual Testing**: Test all role-based flows thoroughly

## Common Patterns & Examples

### Adding New Static Data:

1. Create store with standard pattern (see `city.js` or `state.js`)
2. Add to `hydrateStores.js` in appropriate role section
3. Use in components without additional API calls

### Adding New Role-Specific Features:

1. Create API endpoints with proper role prefix
2. Add routes with role-based guards
3. Create role-specific components in appropriate dashboard folder
4. Update store hydration if needed

### Form Handling:

- Use shared form field components from `common/form-fields/`
- Implement proper validation with Yup
- Handle loading states and error feedback
- Follow PrimeVue component patterns

## Security Considerations

- All authenticated routes protected by Sanctum middleware
- Role-based access control at both route and API level
- CSRF protection on all state-changing operations
- Email verification required for new accounts
- File uploads properly validated and stored

## Performance Guidelines

- Static data loaded once and cached in stores
- Role-based data hydration prevents unnecessary API calls
- Lazy loading for non-critical components
- Proper loading states prevent multiple simultaneous requests
- Image optimization for business logos and product photos

---

**Remember**: Always check existing patterns before implementing new features. The hydration and store patterns are fundamental to the application's performance and should be maintained consistently.

## UI Design System & Styling Guidelines

### Brand Identity & Color System

**Primary Brand Color**: `#3291a1`
- This is the core brand color used throughout the application
- Use in gradients, buttons, form focus states, and accent elements
- Gradient variations: `#3291a1` → `#2c7d8c` → `#267078` → `#1f5a64` → `#1a4d56`

**Color Palette**:
```css
/* Primary Brand Colors */
--brand-primary: #3291a1;
--brand-secondary: #2c7d8c;
--brand-tertiary: #267078;
--brand-dark: #1f5a64;
--brand-darker: #1a4d56;

/* Accent Colors */
--accent-gold: #ffd700;
--accent-gold-secondary: #ffed4a;

/* Status Colors */
--success: #28a745;
--warning: #ffc107;
--error: #ef4444;
--info: #17a2b8;

/* Neutral Colors */
--text-primary: #2c3e50;
--text-secondary: #495057;
--text-muted: #6c757d;
--border-light: #e9ecef;
--background-light: #f8f9fa;
```

### Component Styling Patterns

#### 1. **Card Components**
```css
/* Standard Card Pattern */
.modern-card {
  background: white;
  border-radius: 20px; /* Always use 20px+ for modern look */
  box-shadow: 0 8px 30px rgba(50, 145, 161, 0.1);
  border: 1px solid rgba(50, 145, 161, 0.1);
  overflow: hidden;
  transition: all 0.4s ease;
}

.modern-card:hover {
  transform: translateY(-8px);
  box-shadow: 0 20px 60px rgba(50, 145, 161, 0.2);
}

/* Card Headers with Brand Gradient */
.card-header {
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
  color: white;
  position: relative;
  overflow: hidden;
}

/* Pattern Overlay for Headers */
.card-header::before {
  content: '';
  position: absolute;
  top: 0; left: 0; right: 0; bottom: 0;
  background: url('data:image/svg+xml,<svg...>'); /* Subtle pattern */
  opacity: 0.3;
}
```

#### 2. **Button Styling**
```css
/* Primary Button Pattern */
.btn-primary {
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
  color: white;
  border: none;
  border-radius: 12px;
  padding: 1rem 2rem;
  font-weight: 600;
  transition: all 0.3s ease;
  box-shadow: 0 6px 20px rgba(50, 145, 161, 0.3);
}

.btn-primary:hover {
  transform: translateY(-2px);
  box-shadow: 0 10px 30px rgba(50, 145, 161, 0.4);
  background: linear-gradient(135deg, #2c7d8c 0%, #267078 100%);
}

/* Secondary Button Pattern */
.btn-secondary {
  background: rgba(255, 255, 255, 0.15);
  color: white;
  border: 1px solid rgba(255, 255, 255, 0.3);
  /* ... rest of styling */
}
```

#### 3. **Form Field Styling**
```css
/* Modern Input Fields */
.form-input {
  width: 100%;
  padding: 1rem 1.25rem;
  border: 2px solid #e5e7eb;
  border-radius: 12px;
  font-size: 1rem;
  background: white;
  transition: all 0.3s ease;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.05);
}

.form-input:focus {
  outline: none;
  border-color: #3291a1;
  box-shadow: 0 0 0 3px rgba(50, 145, 161, 0.1), 0 4px 12px rgba(0, 0, 0, 0.1);
  transform: translateY(-1px);
}

/* Error States */
.field-error {
  background: linear-gradient(135deg, #fef2f2 0%, #fee2e2 100%);
  border: 1px solid #fecaca;
  border-radius: 8px;
  padding: 0.75rem 1rem;
  animation: errorSlideIn 0.3s ease-out;
}
```

### Layout & Structure Patterns

#### 1. **Full-Screen Backgrounds**
```css
/* Consistent Background Pattern */
.page-background {
  min-height: 100vh;
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 25%, #267078 50%, #1f5a64 75%, #1a4d56 100%);
  position: relative;
  overflow: hidden;
}

.page-background::before {
  content: '';
  position: absolute;
  top: 0; left: 0; right: 0; bottom: 0;
  background: url('data:image/svg+xml,...'); /* Subtle pattern overlay */
  opacity: 0.3;
}
```

#### 2. **Split-Screen Layouts**
```css
/* Hero + Form Pattern */
.split-container {
  display: grid;
  grid-template-columns: 1fr 1fr; /* Or 1fr 1.2fr for emphasis */
  min-height: 600px;
  overflow: hidden;
}

@media (max-width: 1024px) {
  .split-container {
    grid-template-columns: 1fr;
  }
}
```

### Animation & Interaction Guidelines

#### 1. **Standard Animations**
```css
/* Entrance Animations */
@keyframes fadeInUp {
  from { opacity: 0; transform: translateY(30px); }
  to { opacity: 1; transform: translateY(0); }
}

@keyframes slideInLeft {
  from { opacity: 0; transform: translateX(-50px); }
  to { opacity: 1; transform: translateX(0); }
}

@keyframes slideInRight {
  from { opacity: 0; transform: translateX(50px); }
  to { opacity: 1; transform: translateX(0); }
}

/* Hover Effects */
.hover-lift {
  transition: all 0.3s ease;
}

.hover-lift:hover {
  transform: translateY(-3px);
  box-shadow: enhanced-shadow;
}
```

#### 2. **Pulse & Glow Effects**
```css
@keyframes brandPulse {
  0%, 100% { transform: scale(1); }
  50% { transform: scale(1.05); }
}

@keyframes brandGlow {
  0%, 100% { box-shadow: 0 0 0 0 rgba(50, 145, 161, 0.4); }
  50% { box-shadow: 0 0 0 10px rgba(50, 145, 161, 0); }
}
```

### Typography Hierarchy

```css
/* Title Hierarchy */
.hero-title {
  font-size: 3.5rem;
  font-weight: 800;
  text-shadow: 0 4px 20px rgba(0, 0, 0, 0.3);
}

.section-title {
  font-size: 2.5rem;
  font-weight: 700;
  color: #2c3e50;
}

.card-title {
  font-size: 1.3rem;
  font-weight: 700;
  color: #2c3e50;
}

/* Special Text Effects */
.title-highlight {
  background: linear-gradient(45deg, #ffd700, #ffed4a);
  -webkit-background-clip: text;
  -webkit-text-fill-color: transparent;
  background-clip: text;
}
```

### Responsive Design Standards

```css
/* Breakpoints */
@media (max-width: 1024px) { /* Tablet */ }
@media (max-width: 768px) { /* Mobile */ }
@media (max-width: 480px) { /* Small Mobile */ }

/* Mobile Adaptations */
@media (max-width: 768px) {
  .hero-title { font-size: 2.5rem; }
  .section-title { font-size: 2rem; }
  .card-padding { padding: 1.5rem; }
  .button-padding { padding: 0.875rem 1rem; }
}
```

### Icon Usage (PrimeIcons)

**Standard Icons by Context**:
- **User/Profile**: `pi-user`, `pi-id-card`
- **Authentication**: `pi-sign-in`, `pi-user-plus`, `pi-lock`
- **Actions**: `pi-pencil`, `pi-trash`, `pi-eye`, `pi-refresh`
- **Status**: `pi-check-circle`, `pi-times-circle`, `pi-exclamation-triangle`
- **Navigation**: `pi-arrow-left`, `pi-arrow-right`, `pi-external-link`
- **Business**: `pi-shop`, `pi-briefcase`, `pi-building`

### Table & Data Display Styling

```css
/* Modern Table Headers */
.table-header {
  background: #f8f9fa;
  color: #495057;
  font-weight: 600;
  text-transform: uppercase;
  letter-spacing: 0.5px;
  padding: 1.25rem 1rem;
}

/* Table Row Hover */
.table-row:hover {
  background: linear-gradient(135deg, #f8f9fa 0%, #e9ecef 100%);
  transform: translateY(-1px);
  box-shadow: 0 4px 12px rgba(50, 145, 161, 0.1);
}

/* Action Buttons in Tables */
.table-action-btn {
  width: 36px; height: 36px;
  border-radius: 8px;
  transition: all 0.3s ease;
}
```

### Implementation Guidelines

1. **Always use the brand color `#3291a1`** in gradients and primary elements
2. **Consistent border-radius**: Use 12px for small elements, 16px for medium, 20px+ for cards
3. **Box shadows**: Always include subtle shadows for depth
4. **Hover effects**: Include `translateY(-2px to -8px)` transforms
5. **Transitions**: Use `all 0.3s ease` for most interactions
6. **Gradients**: Primary elements use brand color gradients
7. **Background patterns**: Subtle SVG patterns in headers/backgrounds
8. **Mobile-first**: Always include responsive breakpoints
9. **Accessibility**: Maintain proper contrast and focus states
10. **Loading states**: Include spinners and disabled states

### CSS Architecture & DRY Principles

**CRITICAL: Always use centralized CSS classes from `components.scss`**

#### Centralized Class System

All reusable styles are defined in `/resources/css/components.scss`. **Never duplicate CSS across components.**

**Dashboard Components:**
```scss
// Dashboard Layout
.dashboard-container     // Main container with padding
.dashboard-background    // Gradient background with pattern overlay
.dashboard-content      // Centered content wrapper

// Dashboard Headers
.dashboard-header       // Header section styling
.dashboard-header-content // Header content wrapper with animation
.dashboard-header-icon  // Circular icon container with glass effect
.dashboard-title        // Main dashboard title
.dashboard-subtitle     // Subtitle text
.dashboard-body         // Body content with animation
```

**Card Components:**
```scss
// Modern Cards (Dashboard Style)
.modern-card           // Base card with hover effects
.modern-card-header    // Card header with gradient and pattern
.modern-card-body      // Card content area

// Form Sections (Settings Style)
.form-section          // Basic form section container
.section-header        // Section header with icon
.section-icon          // Icon styling in sections
.section-title         // Section title text
.section-body          // Section content area
```

**Product & Grid Components:**
```scss
.products-grid         // Responsive product grid layout
.product-item          // Product grid item
.product-card          // Product card with hover effects
.product-image         // Product image styling
.original-price        // Strikethrough original price
.discounted-price      // Highlighted discount price
```

**Action Components:**
```scss
.create-action-btn     // Primary action buttons (create, save, etc.)
.btn-primary          // General primary buttons
.btn-secondary        // Secondary buttons
```

#### Implementation Rules

1. **Always check components.scss first** before creating new styles
2. **Use centralized classes** - never duplicate dashboard, card, or grid styles
3. **Component-specific styles only** - limit scoped styles to unique component needs
4. **Example of proper usage:**

```vue
<!-- CORRECT: Using centralized classes -->
<template>
  <div class="dashboard-container">
    <div class="dashboard-background">
      <div class="dashboard-content">
        <div class="modern-card">
          <div class="modern-card-header">
            <h3>My Section</h3>
          </div>
          <div class="modern-card-body">
            Content here
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<style lang="scss" scoped>
// Only component-specific styles here
.unique-component-element {
  color: red; // Only styles that don't exist in components.scss
}
</style>
```

```vue
<!-- WRONG: Duplicating existing styles -->
<style lang="scss" scoped>
.my-card {
  background: white;                          // ❌ Use .modern-card
  border-radius: 20px;                       // ❌ Use .modern-card
  box-shadow: 0 8px 30px rgba(50, 145, 161, 0.15); // ❌ Use .modern-card
}

.my-dashboard {
  background: linear-gradient(...);          // ❌ Use .dashboard-background
  min-height: 100vh;                        // ❌ Use .dashboard-container
}
</style>
```

#### Adding New Centralized Classes

When you need a new reusable pattern:
1. Add it to `/resources/css/components.scss`
2. Use semantic, reusable class names
3. Follow existing naming conventions
4. Update this documentation

### Quick Reference for New Components

When creating new components, ensure:
- [ ] **Uses centralized classes from `components.scss`** for layouts, cards, and common elements
- [ ] Uses brand color `#3291a1` in primary elements
- [ ] Includes hover effects with `translateY` transforms
- [ ] Has proper border-radius (12px+)
- [ ] Includes box-shadow for depth
- [ ] Uses gradient backgrounds where appropriate
- [ ] Has mobile responsive design
- [ ] Includes smooth transitions (`0.3s ease`)
- [ ] Follows typography hierarchy
- [ ] Uses consistent padding/margin scales
- [ ] Includes proper loading and error states
- [ ] **Minimal scoped CSS** - only styles unique to the component