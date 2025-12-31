# Login and Session Flow

## Browser (SPA) flow
- The frontend authenticates with cookies using Laravel Sanctum. Axios calls `/sanctum/csrf-cookie` to set the XSRF token, then posts to `POST /api/login`.
- Backend login validates email/password and uses `Auth::attempt` to start a session. It does **not** return bearer tokens to the SPA.
- Authenticated API calls rely on the session cookie; Sanctum’s stateful domains must include the frontend host.
- Logout uses `POST /api/logout` (protected by `auth:sanctum`). It revokes only the current token if present, logs out the session, invalidates, and regenerates the CSRF token.
- Token lifetime is controlled by `SANCTUM_EXPIRATION` (set to 60 minutes in the sample env). Session cookies are secure, same-site by default.

## Registration
- `POST /api/register` creates the user, person, and sets role `client`. Passwords are hashed server-side. The endpoint now returns only the user payload; it does not issue tokens to the SPA.

## Mobile / token-specific notes
- A `tokenLogin`/`tokenLogout` pair exists in `AuthController` to support device tokens, but routes are not currently exposed. If enabled for native apps, keep tokens short-lived and stored in secure OS storage (Keychain/Keystore), and add refresh/rotation endpoints.

## Security controls
- Login is rate-limited (`throttle:10,1`), logout requires authentication, CORS uses an allowlist with credentials enabled, and session cookies default to secure + strict same-site in production.

## Frontend (Vue) touchpoints
- `resources/js/services/api.js`: wraps axios, calls `/sanctum/csrf-cookie`, performs `POST /api/login`, `POST /api/logout`, `POST /api/register`, and uses `withCredentials` for cookies.
- `resources/js/components/views/Login.vue`: login form; calls `api.login`, hydrates stores, and redirects home on success.
- `resources/js/components/views/Register.vue`: registration form; calls `api.register` and redirects to email verification.
- `resources/js/components/common/LogoutButton.vue`: calls `api.logout` and redirects to `/login`.
- `resources/js/stores/user.js` (plus `people.js`, `business.js`): holds auth state, user/person/business data; set/clear after login/logout.
- `resources/js/helpers/hydrateStores.js`: run after login to populate client-side stores.

## Backend (Laravel) touchpoints
- `routes/api.php`: public routes for `POST /login`, `POST /register`, `POST /logout` (auth protected), `GET /session-check`; login is throttled, logout requires `auth:sanctum`.
- Registration/acceptance routes are throttled; invitation/plan/agreement tokens expire after 7 days by default (configurable via `auth.*_token_ttl_days` config values if added).
- `app/Http/Controllers/AuthController.php`: handles register, login (session-based), logout (current token revoke + session invalidation), `tokenLogin`/`tokenLogout` helpers.
- `config/sanctum.php`: stateful domains, expiration (`SANCTUM_EXPIRATION`), middleware stack.
- `config/session.php`: cookie security, same-site, domain settings.
- `config/cors.php`: allowed origins and credentials setting for cross-domain SPA access.
- `app/Http/Kernel.php`: includes Sanctum stateful middleware in the `api` group and CSRF/session middleware for web/stateful API requests.
- `app/Http/Middleware/VerifyCsrfToken.php`: CSRF protection for stateful requests (no custom exemptions defined).
