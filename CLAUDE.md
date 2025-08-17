# CLAUDE.md - Alfas Project Development Guidelines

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

Tourist: Uses the plan received from an agency to access local discounts and the global marketplace.

Independent User: Purchases the plan directly and can resell discounts they do not use.

## Core Architecture

### Backend (Laravel)
- **Framework**: Laravel with Sanctum authentication
- **Database**: MySQL with comprehensive migrations and seeders
- **Models**: User, Person, Business, Agency, Product, Agreement, Invoice, Plan, etc.
- **API Structure**: Role-based prefixed routes (`/admin`, `/agency`, `/business`, `/host`, `/tourist`)
- **Middleware**: Role-based access control with email verification

### Frontend (Vue.js)
- **Framework**: Vue 3 with Composition API
- **State Management**: Pinia stores
- **UI Library**: PrimeVue components with custom styling
- **Routing**: Vue Router with role-based guards
- **Build Tool**: Vite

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
   - `tourist`: Business listings for their city
   - `external_user`: Only common data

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
5. **Tourist**: Browses products, makes purchases
6. **External User**: Limited marketplace access

### Role-Based Data Access:
- Each role has specific API endpoints (`/admin/*`, `/agency/*`, etc.)
- Route guards enforce role-based navigation
- Store hydration loads role-appropriate data

## Development Conventions

### Code Style & Patterns

1. **Vue Components**:
   - Use Composition API with `<script setup>`
   - Organize components by role in dashboard folders
   - Shared components in `common/` directory
   - Form fields in `common/form-fields/`

2. **Store Management**:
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
   │   └── host-components/
   └── views/            # Public pages (login, register, etc.)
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