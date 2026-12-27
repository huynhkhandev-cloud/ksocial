# Frontend Architecture (`/app` and `/console`)

Status: **Proposed.** Current: both are untouched Vite + React 19 + TS scaffolds with a counter demo (Verified). No router, state, API client, or tests.

## Separation
`/app` = customer product (individual + organization admin of *their* org). `/console` = platform operator only, separate origin/cookie/audience, stricter session policy (AUTH-SESSION-007). Organization administration lives in `/app`; platform administration only in `/console`. Do not share session cookies between them.

## Proposed structure (both apps; feature-based)
```
src/
├── core/        # bootstrap, providers, router, config, error boundary, api client, auth session store
├── routes/      # route definitions + guards (auth, org context, permission)
├── features/
│   ├── auth/            # login, register, verify-email, forgot/reset, oidc callback, discovery
│   ├── account-security/ # linked sign-in methods, sessions, password, security activity
│   ├── organizations/   # org settings, members, SSO config (app only)
│   ├── messaging/ meetings/ mail/ calendar/ files/ notifications/ ai/ billing/ settings/   (app)
│   └── dashboard/ users/ tenants/ identity-providers/ audit-logs/ plans/ ai-models/ flags/   (console)
├── shared/
│   ├── ui/          # design-system primitives only (no business logic)
│   ├── hooks/ lib/ types/
└── tests/
```
Each feature owns its components, hooks, api calls, types and tests; features import others only via their `index` export. Server state: TanStack Query-style cache; client state minimal (URL as state for filters/tabs); forms with schema validation (shared contracts generated from OpenAPI). Library choices are proposals, not decisions (**Unresolved**).

## Auth UX (AUTH-UX-001…)
Pages: login (providers fetched from `GET /auth/providers`, never hardcoded), register, verify email, forgot/reset, OIDC callback landing, org-SSO entry (email → `/auth/discover`), Account Security (sections: Sign-in methods, Org-required SSO, Sessions, Security activity), conflict page ("sign in to your existing account to link"). Secrets/provider credentials never touch the browser. Tokens are not kept in `localStorage`; the session is cookie-based. Step-up modal for sensitive actions (re-auth). Accessibility: keyboard nav, focus management, labelled errors; reduced-motion respected.

## Quality
Typecheck + lint in CI; unify linter/TS versions across both apps (GAP-004); unit/component tests, e2e for auth flows (see [authentication-testing](../14-testing/authentication-testing.md)); breakpoints 320/768/1024/1440.
