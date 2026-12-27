# Authentication API (Proposed)

None of these endpoints exist. Base path `/v1`. JSON. Errors use the envelope in [error contract](#error-contract). All state-changing endpoints require `X-Correlation-Id` (generated if missing), CSRF protection (Origin check), and are rate-limited. Responses never contain secrets, hashes, refresh tokens or provider tokens.

| # | Method & Path | Auth | Purpose | Key errors | Audit |
|---|---|---|---|---|---|
| 1 | `POST /auth/register` | none | Create pending account `{email,password,displayName}` → `202` (identical response if email exists) | 400 weak_password, 429 | `auth.register` |
| 2 | `POST /auth/email/verify` | none | Consume verification token `{token}` | 400 token_invalid | `auth.email_verified` |
| 3 | `POST /auth/login` | none | `{email,password}` → session | 401 invalid_credentials, 423 throttled, 403 org_policy | `auth.login.*` |
| 4 | `POST /auth/logout` | session | Revoke current session | — | `auth.logout` |
| 5 | `POST /auth/refresh` | refresh cookie | Rotate | 401 refresh_invalid / reuse→family revoked | `auth.refresh`, `auth.refresh_reuse` |
| 6 | `POST /auth/password/forgot` | none | Always `202` | 429 | `auth.pwd_reset_requested` |
| 7 | `POST /auth/password/reset` | none | `{token,newPassword}` | 400 | `auth.pwd_reset` |
| 8 | `GET /auth/providers` | none | Enabled global providers (+ org hint via discover) | — | — |
| 9 | `POST /auth/discover` | none | `{email}` → uniform methods/org-SSO hint | 429 | — |
| 10 | `POST /auth/providers/{google\|kauth}/start` | none | `{returnTo}` → `{authorizationUrl}` | 404 provider_disabled | `auth.oidc.start` |
| 11 | `GET /auth/providers/{google\|kauth}/callback` | none (tx cookie) | Complete; redirects to app | `tx_invalid`, `state_mismatch`, `token_invalid`, `identity_conflict` | `auth.login.*` |
| 12 | `POST /auth/orgs/{orgSlug}/sso/start` | none | Org OIDC start | 404 | `auth.sso.start` |
| 13 | `GET /auth/orgs/{orgSlug}/sso/callback` | none | Org callback | as 11 | `auth.sso.login.*` |
| 14 | `GET /me/identities` | session | Linked providers + restrictions | — | — |
| 15 | `POST /me/identities/{provider}/link/start` | session + recent auth | Begin link | 401 recent_auth_required | `auth.link.start` |
| 16 | `GET /me/identities/{provider}/link/callback` | session | Complete link | 409 identity_already_linked | `auth.link.*` |
| 17 | `DELETE /me/identities/{identityId}` | session + recent auth | Unlink | 409 last_auth_method / provider_required_by_org | `auth.unlink` |
| 18 | `GET /me/sessions` | session | List sessions | — | — |
| 19 | `DELETE /me/sessions/{sessionId}` / `POST /me/sessions/revoke-others` | session + recent auth | Revoke | 404 | `auth.session.revoke` |
| 20 | `POST /me/password` | session + recent auth | Change/set password | 400 | `auth.pwd_change` |
| 21 | `GET /me/security-activity` | session | Paginated own audit events | — | — |

Org admin (`/orgs/{orgId}/sso/...`, permission `org:manage_sso`) and console (`/console/v1/identity/...`, platform permissions) endpoints are specified when those modules are built; they follow the same envelope and audit rules. Tenant ids in paths are always authorized against the caller's membership (never trusted).

## Request validation (selected)
`email`: RFC-5322-practical, ≤ 254, normalized lowercase; `password`: 12–256 chars; `returnTo`: relative path from allow-list; `token`: 43–64 url-safe chars.

## Error contract
```json
{ "error": { "code": "identity_already_linked", "message": "…", "correlationId": "…", "details": [] } }
```
Status mapping: 400 validation, 401 unauthenticated, 403 forbidden/policy, 404, 409 conflict, 423/429 throttle. Messages never reveal whether an email exists.

## Pagination / idempotency
Cursor pagination (`?limit=&cursor=`) for lists. `Idempotency-Key` header for registration and payment-related POSTs.
