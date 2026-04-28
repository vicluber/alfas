# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## 🚨 CRITICAL RULES

### Never Assume by Name — Always Read the Code
**NEVER assume you understand what a property, column, or variable does just from its name.** Names can be legacy, misleading, or renamed. Always read the actual code and database schema to understand what is really used.

- If a column is called `seller_person_id` it might be legacy and always hardcoded to `1` — do NOT use it to filter ownership
- Read the controller, the service, AND the DB schema before drawing conclusions
- When debugging, trace the full data flow end-to-end instead of guessing from names
- If something seems wrong, ask — do not assume the name tells the truth

### Never Auto-Commit or Auto-Push
**NEVER commit or push changes without EXPLICIT user request.** This is a production codebase.
- Wait for clear instructions like "commit the changes" or "commit and push"
- NEVER assume the user wants changes deployed to production
- NEVER chain `git commit` and `git push` in a single command unless explicitly told to do both
- After making code changes, STOP and wait for the user to decide when to commit/push
- Even if the user says "now it works" or similar, do NOT automatically commit - wait for explicit instruction

### Never Use Silent Fallbacks / Default Values
**NEVER silently fall back to a default when expected data is missing.** If something is missing, THROW AN EXCEPTION — do NOT substitute with a hardcoded default.

❌ **Wrong:**
```php
$alfaModuleId = $data['alfa_module_id'] ?? 1;
$module = AlfaModule::find($id) ?? AlfaModule::first();
$duration = $module->plan_duration ?? 7;
```

✅ **Correct:**
```php
if (!$data['alfa_module_id']) {
    throw new \Exception('alfa_module_id is required');
}
$module = AlfaModule::find($id);
if (!$module) {
    throw new \Exception("AlfaModule {$id} not found");
}
```

If the user wants a BMW and there's no BMW, you don't give them a VW — you tell them there's no BMW. Silent fallbacks hide bugs and charge users the wrong price.

### Question vs Implementation
- Questions ("Why...", "What does...", "How does...") → READ and EXPLAIN only
- Requests ("Fix...", "Implement...", "Add...") → READ then EDIT

**IMPORTANT:** When the user asks questions or expresses confusion, they are NOT necessarily saying they're right or that the implementation is wrong. They're asking to UNDERSTAND. Don't assume the current implementation is incorrect just because the user questions it. Explain how it works and why it's designed that way.

### Always Use Custom Form Fields
NEVER use raw PrimeVue components (InputText, Dropdown, etc.). ALWAYS use custom FormField components from `/resources/js/components/common/form-fields/`:

✅ **Correct:**
```vue
<script setup>
import * as yup from 'yup'
import BaseForm from '@/js/components/common/BaseForm.vue'

const validationSchema = yup.object({
  firstName: yup.string().required('El nombre es obligatorio'),
  category: yup.mixed().required('La categoría es obligatoria')
})
</script>

<template>
  <BaseForm :validation-schema="validationSchema" @submit="onSubmit">
    <TextField name="firstName" label="Nombre" />
    <SelectField name="category" :options="options" />
  </BaseForm>
</template>
```

❌ **Wrong:**
```vue
<InputText v-model="formData.firstName" />
<Dropdown v-model="formData.category" />
```

**Available FormFields:** TextField, EmailField, PasswordField, PriceField, NumberField, SelectField, DateField, CheckboxField, FileUploadField, and more.

## Essential Commands

### DDEV Environment (Always prefix PHP commands with `ddev exec`)

```bash
# Start development environment
ddev start

# Database operations
ddev exec php artisan migrate          # Run migrations
ddev exec php artisan migrate:fresh --seed  # Reset database with seed data
ddev exec php artisan db:seed          # Seed data only

# Laravel commands
ddev exec php artisan tinker           # Interactive shell
ddev exec php artisan route:list       # List all routes
ddev exec php artisan test             # Run tests
ddev exec php artisan make:migration <name>  # Create migration
ddev exec php artisan make:controller <name> # Create controller
ddev exec php artisan make:model <name>      # Create model

# Database direct access
ddev mysql                             # MySQL CLI (use freely - dev data only)

# Cache clearing
ddev exec php artisan config:clear
ddev exec php artisan cache:clear
ddev exec php artisan route:clear
```

### Frontend Development

```bash
# Development server (runs persistently in background - don't restart)
npm run dev

# Dependencies
npm install

# Production build
npm run build
```

### Initial Setup

```bash
cp sample-env .env
ddev start
ddev exec php artisan migrate --seed
npm install
npm run dev
```

## Core Architecture

### Backend (Laravel + Sanctum SPA Auth)

**Role-Based API Routes:**
- `/admin/*` - Admin operations
- `/agency/*` - Agency management
- `/business/*` - Business/product management
- `/host/*` - Accommodation features
- `/external/*` - Business proof submissions
- `/client/*` - End-user marketplace (uses legacy `/tourist/*` endpoints internally)

**Service Layer Pattern:**
Controllers delegate business logic to services (`app/Services/`):
- `PlanService` - Plan creation, pricing, payment
- `RevenueDistributionService` - Revenue sharing calculations (active, being replaced)
- `PaymentProcessingService` - MercadoPago integration
- `app/Services/Revenue/` - New refactored distributor (`InvoiceRevenueDistributor`) split into `GeographicLookup`, `InvoiceContext`, `ReceiverResolver`, `RuleBasedDistributor`. **Not yet wired up** — `PaymentProcessingService` still calls the old service. Swap happens once all invoice types are verified. See `Documentation/RevenueDistribution.md`.

**Key Models & Relationships:**
```
User -> Person -> Business/Agency
              -> Agreements -> Plans -> Invoices
States -> Cities -> Neighborhoods
Products -> Businesses (with alfa_module_id)
```

### Frontend (Vue 3 + Pinia + PrimeVue)

**Component Structure:**
```
resources/js/components/
├── common/              # Shared components
│   └── form-fields/     # Custom form components (ALWAYS USE THESE)
├── dashboards/          # Role-specific dashboards
│   ├── admin-components/
│   ├── agency-components/
│   ├── business-components/
│   ├── host-components/
│   └── client-components/
└── views/               # Public pages (login, register, landing)
```

**Store Hydration System** (`resources/js/services/hydrateStores.js`):
- Loads static data ONCE on app initialization
- Role-based data loading (only loads what user needs)
- Prevents duplicate API calls with `isLoaded`/`isLoading` flags

**Standard Store Pattern:**
```javascript
export const useEntityStore = defineStore('entity', () => {
  const data = ref([]);
  const isLoaded = ref(false);
  const isLoading = ref(false);

  const loadData = async (force = false) => {
    if (isLoaded.value && !force) return data.value;
    if (isLoading.value) return data.value;

    isLoading.value = true;
    try {
      const response = await api.getData();
      data.value = response.data;
      isLoaded.value = true;
      return data.value;
    } finally {
      isLoading.value = false;
    }
  };

  return { data, isLoaded, isLoading, loadData };
});
```

### Styling Architecture

**Brand Color:** `#3291a1` (use consistently in gradients, buttons, focus states)

**SCSS Organization** (`resources/css/`):
- `app.scss` - Main entry with all imports
- `variables.scss` - Brand colors & design tokens
- `buttons.scss`, `forms.scss`, `layouts.scss` - Reusable patterns
- Component-specific SCSS files (import in app.scss)

**Component Styling Rules:**
1. Check existing modular SCSS files first (buttons.scss, forms.scss, etc.)
2. Only add scoped styles for unique component needs
3. Components should be self-contained with their own spacing
4. Import new pattern files in app.scss

## Critical Architecture Changes

### Store Separation (December 2024)

**BREAKING CHANGE:** Person and business data separated into dedicated stores.

❌ **Old (DEPRECATED):**
```javascript
const userStore = useUserStore();
const { firstName, lastName, businessId } = storeToRefs(userStore);
```

✅ **New (REQUIRED):**
```javascript
const userStore = useUserStore();       // Auth only: user, userId, role, email
const peopleStore = usePeopleStore();   // Person data: firstName, lastName, businessId, agencyId
const businessStore = useBusinessStore(); // Business data: businessName, businessAddress

const { role, email } = storeToRefs(userStore);
const { firstName, lastName, businessId } = storeToRefs(peopleStore);
const { businessName } = storeToRefs(businessStore);
```

### Unified Client Role (September 2024)

**BREAKING CHANGE:** `tourist` and `external_user` roles merged into single `client` role.

❌ **Old (DEPRECATED):**
```javascript
if (userRole === 'tourist') { /* show features */ }
```

✅ **New (REQUIRED):**
```javascript
// Feature access based on plan status, not role
if (planStatus.is_currently_active) {
  // Show local businesses + marketplace
} else {
  // Show marketplace only + plan teaser
}
```

All end users are `client` role - features determined by runtime plan status check.

## Key Business Logic

### Alfa Modules System
Each business belongs to an `alfa_module` (Turismo, Cosmética, etc.):
- Different pricing per module
- `market_markup` - Platform % from marketplace discounts
- `minimum_discount_threshold` - Minimum to publish products
- Plans are module-specific (Tourism clients can't see Beauty businesses)

### MercadoPago OAuth Connection (MANDATORY - January 2026)
**Businesses MUST have MercadoPago connected to operate:**
- ❌ **Cannot create/edit products** without MercadoPago OAuth connection
- ❌ **Invisible to clients** - business won't appear in listings or marketplace
- ✅ **Token expiration validated** - expired tokens treated as "not connected"
- ⚡ **Auto-refresh** - tokens expiring in < 20 days are renewed automatically

**Validation Points:**
- Backend: `Business::hasMercadoPagoConnected()` checks token exists AND not expired
- Product CRUD: `ProductController::store()` and `update()` block operations
- Client listings: `BusinessController::businessesForClient()` filters non-connected
- Marketplace: `MarketProductController::index()` filters non-connected
- Product details: `ProductController::productsForClientBusiness()` blocks access

**Frontend Behavior:**
- Business dashboard shows ONLY `ConnectMercadoPago` component when not connected
- All product creation/editing forms hidden until connected
- Status loaded via `api.getMercadoPagoStatus()` on mount

**Development Testing:**
```bash
# Connect business for testing (local dev only)
ddev psql -c "UPDATE businesses SET
  mp_access_token = 'TEST_TOKEN', mp_user_id = '999999',
  mp_token_expires_at = '2026-12-31 23:59:59' WHERE id = 1;"
```

See `MERCADOPAGO_MANDATORY_TODO.md` for complete implementation details.

### Neighborhood-Level Plans (November 2024)
Plans can target specific neighborhoods OR entire cities:
- `plan.neighborhood_id` - Optional neighborhood restriction
- Business filtering validates BOTH `alfa_module_id` AND location
- Examples: "Belgrano Tourism Plan" (neighborhood-only) vs "Buenos Aires Beauty Plan" (city-wide)

### Revenue Distribution System
Rules-based revenue sharing across stakeholders:
- `RevenueDistributionRule` records in database
- Invoice types: `direct_plan_purchase`, `agency_plan_sale`, `host_plan_sale`, `local_product_purchase`, `marketplace_product_purchase`, `platform_marketplace_sale`
- Missing stakeholder revenue goes to platform only (no redistribution)
- Geographic distribution based on client location (city/neighborhood)

### Expired Plan Automation
Daily cron (`plans:expire` command):
1. Marks expired plans as inactive
2. Finds unused product allocations
3. Auto-lists to marketplace with `seller_type = 'platform'`
4. Platform marketplace sales use formal distribution rules

### ⚠️ REMOVED FEATURE: Manual Marketplace Selling (2025-01-31)
**The "Vender" button has been completely removed from the frontend.**
- Clients can NO LONGER manually sell products to marketplace
- Only the platform can list products via automated plan expiration
- Backend code (`MarketProductController::store`) may exist but is NOT accessible
- Documentation references to manual selling are historical only
- Invoice type `marketplace_sale` (client-initiated) is now deprecated
- Only `platform_marketplace_sale` (auto-listing) is active

### External User System
⚠️ **FEATURE CURRENTLY DISABLED** — The "Invitar Excepcional" UI is not shown in the admin dashboard. The backend and the component (`InviteExternalUser.vue`) are intact and functional; the component is simply not rendered in `AdminSideBarMenu.vue`. To re-enable, import and add `<InviteExternalUser />` back to the sidebar grid.

External users recommend valuable clients for free plans:
1. Submit business proof documents via `/external/*` endpoints
2. Admin receives email with download link and "Invite Client" button
3. Creates free 1-year plan with `acquisition_method = 'admin_invitation'`
4. Client location (state/city/neighborhood) determines revenue distribution
5. Plan destination determines available businesses

## User Roles

1. **Admin** - Full system access, manages agencies/businesses
2. **Agency User** - Creates agreements, sales, invoices
3. **Business User** - Manages products, business profile
4. **Host User** - Views agreements, pays for guest plan invitations via MercadoPago at agent price (`host_plan_sale`); inherits `alfa_module_id` from the agency that created their agreement
5. **External User** - Submits business proof for client recommendations
6. **Client** - Unified end-user role (plan-based feature access)

## Development Patterns

### Adding New Static Data
1. Create store following standard pattern
2. Add to `hydrateStores.js` in appropriate role section
3. Use in components without additional API calls

### Adding Role-Specific Features
1. Create API endpoints with role prefix
2. Add routes with role-based guards
3. Create components in appropriate dashboard folder
4. Update store hydration if needed

### Form Handling
- Use custom FormField components (REQUIRED)
- **Always create local validation schemas** with Yup in each form file
- Pass `:validation-schema` prop to BaseForm (REQUIRED)
- Initialize checkbox fields to `false` in `:initial-values`
- Convert boolean checkboxes to `1/0` when sending to Laravel backend
- Handle loading states and error feedback
- See `Documentation/FrontendValidation.md` for complete validation guide

## Data Management Philosophy

**Static Data (Load Once):**
- Geographic data (cities, states, neighborhoods)
- User profile, agencies, business listings
- Product catalogs

**Dynamic Data (Live Requests):**
- Transactions, payments, invoices
- Real-time agreement status
- User-generated content

Always use store hydration for static data - improves performance by avoiding repeated API calls.

## Security & Performance

- Laravel Sanctum SPA authentication with CSRF protection
- Role-based access control at route and API level
- Email verification required
- Static data caching in stores
- Role-based data hydration
- Lazy loading for non-critical components
- Proper database indexing

## Common Pitfalls

1. **Using raw PrimeVue instead of custom FormFields** - Always use custom components
2. **Missing validation schema on BaseForm** - Every form MUST have `:validation-schema` prop with local Yup schema
3. **Not initializing checkbox fields** - Always set `terms: false` in `:initial-values`
4. **Sending boolean to Laravel's `accepted` rule** - Convert to integer: `terms: formValues.terms ? 1 : 0`
5. **Accessing person data from userStore** - Use `usePeopleStore()` instead
6. **Role-based feature checks on client** - Use plan status, not role
7. **Forgetting `ddev exec`** - Always prefix PHP commands
8. **Restarting `npm run dev`** - It's persistent, don't restart
9. **Ignoring alfa_module_id** - Always validate module for business filtering
10. **Making repeated API calls for static data** - Use store hydration pattern
11. **Duplicating SCSS patterns** - Check existing modular files first (buttons.scss, forms.scss, etc.)
