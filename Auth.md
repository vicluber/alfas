# Auth Improvement Plan (Browser + Mobile)

Goal: keep browser SPA on cookie/session auth and mobile on token auth, with clear separation so they do not cross-talk.

## Why Two Auth Types
- Browser SPA should use cookie/session auth to avoid storing tokens in the browser (XSS risk).
- Mobile apps can safely store tokens in OS secure storage (Keychain/Keystore) and use Bearer auth.
- Sanctum supports both patterns, so we keep both with clear separation.

## Current State (Main)
- `AuthController@login` starts a session and also returns a token.
- `AuthController@register` returns a token after account creation.
- SPA uses cookie/session auth via `/sanctum/csrf-cookie` + `/api/login`.
- `LogoutButton.vue` sends a Bearer token from `localStorage`, but the SPA does not store one.
- `tokenLogin()` / `tokenLogout()` exist but are not routed in `routes/api.php`.

## Plan (Do Later)

### 1) Make Browser Auth Explicit (Session/Cookies)
- Stop returning a token in `AuthController@login` and `register`.
- Ensure browser logout uses the same axios client as the rest of the SPA:
  - Call `/sanctum/csrf-cookie`, then `POST /api/logout`.
  - Remove localStorage token handling from the browser UI.
- Keep `/session-check` for SPA state hydration.

### 2) Add Explicit Mobile Token Routes
- Add routes for:
  - `POST /token-login` -> `AuthController@tokenLogin`
  - `POST /token-logout` -> `AuthController@tokenLogout` (auth:sanctum with token)
- Make sure these are documented as mobile-only.
- Return only token auth payloads from these endpoints.

### 3) Update Client Behaviors
- **Browser SPA**: cookie auth only; no token storage.
- **Mobile**: store token in secure OS storage (Keychain/Keystore), send `Authorization: Bearer <token>`.

### 4) Security Notes
- Keep CSRF + cookies for browser.
- Use short-lived token expiration for mobile, or add refresh/rotation if needed.
- Consider limiting token scopes for mobile if you add multiple device support.

## Success Criteria
- SPA works without any token storage.
- Mobile can log in and log out using token-only endpoints.
- No endpoint returns both token + session unless explicitly required.
