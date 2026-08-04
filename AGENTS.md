# Repository Guidelines

## Project Structure & Module Organization
- `app/` Laravel application code (HTTP, Models, Policies, etc.).
- `routes/` API and web routes (`api.php`, `web.php` for SPA entry).
- `resources/js/` Vue 3 app (components, stores, router, services); `resources/css/` styles.
- `public/` public assets and Vite build output.
- `config/`, `database/` (migrations, seeders). No `tests/` — this project has no test suite.
- `artisan` CLI, `composer.json` PHP deps, `package.json` Vite/Vue deps.

## Build, Test, and Development Commands
- `composer install` — install PHP dependencies.
- `npm ci` (or `npm install`) — install frontend dependencies.
- `php artisan key:generate` — set `APP_KEY` after creating `.env` from `sample-env`.
- `php artisan migrate --seed` — set up database locally.
- `php artisan serve` — start Laravel backend on `http://127.0.0.1:8000`.
- `npm run dev` — start Vite dev server for the Vue app.
- `npm run build` — production build of frontend assets.

## Agent Interaction Rules
- When the user asks questions (e.g., “why,” “how,” explanations), read files and answer; do not modify code unless explicitly asked to fix or implement something.
- Only edit files when the request clearly asks to “fix,” “change,” or “implement.”
- Prefer minimal, targeted changes aligned with the architecture notes below.

## Coding Style & Naming Conventions
- PHP: PSR-12; 4-space indent; strict types and return types where possible.
- Run `vendor/bin/pint` before committing (Laravel Pint formatter).
- Vue/JS: 2-space indent; Composition API; component files in PascalCase (`MyWidget.vue`).
- Directories: group UI under `resources/js/components`, state in `resources/js/stores`, and API calls in `resources/js/services`.

## Frontend Architecture — Critical Changes

### Store Separation (Dec 2024)
- `useUserStore()` contains only auth data: `user`, `userId`, `role`, `isLoggedIn`, `email`.
- Person data lives in `usePeopleStore()` via `currentPerson` + computed props.
- Business data lives in `useBusinessStore()` via `currentBusiness` + computed props.
- Replace deprecated usages like `userStore.firstName` or `userStore.businessId` with `peopleStore.firstName`, `peopleStore.businessId`.
- `hydrateStores.js` uses `peopleStore.businessId` and `peopleStore.agencyId` for hydration.

Example:
```js
// Old (do not use)
const userStore = useUserStore();
const { firstName, businessId } = storeToRefs(userStore);

// New
const userStore = useUserStore();
const peopleStore = usePeopleStore();
const businessStore = useBusinessStore();
const { role, email } = storeToRefs(userStore);
const { firstName, lastName, businessId, agencyId, cityId } = storeToRefs(peopleStore);
const { businessName, businessAddress, businessCityName } = storeToRefs(businessStore);
```

### Unified Client Role (Sep 2024)
- `tourist` and `external_user` unified to `client` role.
- Feature access is plan-based at runtime (`planStatus.is_currently_active`), not role-switching.
- Single `/client` route with conditional rendering; legacy `/tourist/*` API endpoints may still be used by the client for compatibility.

Example:
```js
if (planStatus.is_currently_active) {
  // Show local businesses + marketplace
} else {
  // Show marketplace + plan teaser
}
```

### Invoice System Enhancements (Sep 2024)
- New required fields on invoice creation: `buyer_person_id`, `seller_person_id`, `invoice_type`.
- Supported `invoice_type` values include: `plan_purchase`, `product_purchase`, `agency_sale`, `marketplace_sale`.
- Controllers and services should always populate buyer/seller correctly for full auditability and revenue sharing.

## Testing Guidelines
There is **no test suite**, and none should be added unless the owner asks for one.
It was removed on 2026-08-04 — the tests that existed had never run once (they
pointed at SQLite, which cannot handle a `dropForeign` call in one of the
migrations, so all 63 crashed during setup). PHPUnit and Mockery were uninstalled.

Verify changes by hand: `php -l` on changed files, `php artisan route:list`,
`npm run build`, and clicking through the affected screens with `npm run dev`.

## Commit & Pull Request Guidelines
- Use Conventional Commits: `feat:`, `fix:`, `docs:`, `refactor:`, `chore:` with a concise, imperative subject.
- PRs should include: clear description, linked issues (e.g., `Closes #123`), screenshots/GIFs for UI changes, and migration notes if schema changes.
- Ensure code is formatted (Pint) and the frontend builds (`npm run build`).

## Security & Configuration
- Never commit secrets. Use `sample-env` to create `.env` and configure DB and mail.
- Rotate `APP_KEY` only on fresh setups; changing it invalidates cookies.
- If using Docker/DDEV, prefer `ddev start` and `ddev exec` for commands.

## State Management & Data Loading
- Use Pinia with `ref` state, `computed` getters, and `isLoaded`/`isLoading` flags.
- Hydrate static/reference data once on app init via `resources/js/services/hydrateStores.js`.
- Load only role-relevant data: `admin` (agencies), `agency_user` (agreements/invoices), `host_user` (agreements), `business_user` (products), `client` (business listings when plan active).
- Avoid repeated API calls: guard loads with `isLoaded` and share in-flight promises.

Store pattern skeleton:
```js
const data = ref([]);
const isLoaded = ref(false);
const isLoading = ref(false);

const loadData = async (force = false) => {
  if (isLoaded.value && !force) return data.value;
  if (isLoading.value) return data.value;
  // fetch + set flags
};
```

## Frontend Styling & Components
- Use centralized, reusable classes from `resources/css/components.scss`; do not duplicate dashboard/card/grid styles in components.
- Brand color is `#3291a1`; prefer gradient backgrounds and subtle shadows; smooth transitions (`0.3s ease`).
- Keep component-specific styles minimal and isolated; add new reusable patterns to `components.scss` and import in `resources/css/app.scss`.
- Maintain consistent spacing and border-radius (12px small, 16px medium, 20px+ cards).

SCSS import pattern (in `app.scss`):
```scss
@import 'variables';
@import 'bootstrap/scss/bootstrap';
@import 'components';
// @import 'plan-status';
// @import 'user-settings';
// @import 'landing';
```

## Development Workflow Notes
- Local setup: `cp sample-env .env`, then DB migrate/seed and run dev tooling.
- If working with DDEV, use `ddev start` and `ddev exec` for PHP/Laravel commands.
- The Vite dev server may already be running in the background during sessions; avoid redundant starts if managed externally.
