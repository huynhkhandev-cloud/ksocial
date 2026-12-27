# KAuth (K-SSO) Integration

Status: **Proposed**. Nothing here is implemented. Endpoint data is **Verified** from live discovery metadata on 2026-12-27; re-verify at implementation time and on every deploy (cache TTL, see below).

## 1. Naming
Public site brands it "Tài khoản KWork (K-SSO)". This documentation uses **KAuth** per the product brief and treats it as an external OIDC provider and trust boundary (AUTH-KAUTH-001).

## 2. Verified provider contract

| Item | Value |
|---|---|
| Issuer | `https://auth.kwork.io.vn/oidc` |
| Discovery | `https://auth.kwork.io.vn/oidc/.well-known/openid-configuration` |
| Authorization | `https://auth.kwork.io.vn/oidc/auth` |
| Token | `https://auth.kwork.io.vn/oidc/token` |
| UserInfo | `https://auth.kwork.io.vn/oidc/me` |
| JWKS | `https://auth.kwork.io.vn/oidc/jwks` (RSA, RS256, `kid`) |
| End session | `https://auth.kwork.io.vn/oidc/session/end` |
| Introspection / Revocation | `/oidc/token/introspection`, `/oidc/token/revocation` |
| Response types / modes | `code`; `query`, `fragment`, `form_post` |
| Grants | `authorization_code`, `refresh_token` |
| PKCE | `S256` only |
| ID Token alg | `RS256` only |
| Client auth at token endpoint | `client_secret_basic`, `client_secret_post` |
| Scopes | `openid`, `profile`, `email`, `offline_access` |
| Subject type | `public` |
| Claims | `sub, amr, acr, auth_time, name, email, email_verified, sid, iss` |
| ACR values | `urn:k-sso:acr:password`, `urn:k-sso:acr:mfa`, `urn:k-sso:acr:federated` |
| RFC 9207 | `authorization_response_iss_parameter_supported: true` |

### Requires confirmation (Unresolved)
- Access-token format (JWT vs opaque) and lifetimes; refresh-token rotation policy.
- Whether `post_logout_redirect_uri` is supported/required and back-channel logout availability (only `end_session_endpoint` is advertised; no `backchannel_logout_supported`).
- Any organization claim (none advertised) — **do not** assume one.
- Rate limits, SLA, availability guarantees, client-secret rotation procedure.
- Redirect URI rules (guide says: exact match incl. port and path).
- Quota consequences: Free plan = 5 OIDC clients, 1,000 MAU per public pricing page; MAU of this product's KAuth logins counts against the owning workspace's plan.

## 3. Trust model
KAuth authenticates a person; it does not authorize anything in this platform. A KAuth login never grants organization membership, roles, admin access or entitlements (AUTH-KAUTH-002). KAuth's user database is not our user database. KAuth tokens are never used as platform session tokens (ADR-012).

External identity key: `(issuer = https://auth.kwork.io.vn/oidc, sub)`. Email is an attribute, not a key. KAuth may itself federate Google; our system sees only KAuth's `sub`, so a Google-via-KAuth login and a direct Google login are **different external identities** and are never auto-merged.

## 4. Flow (Authorization Code + PKCE S256)
1. Client requests `POST /v1/auth/providers/kauth/start` (see [authentication-api](authentication-api.md)).
2. Server creates a one-time `AuthenticationTransaction` (state, nonce, PKCE verifier, redirect binding, purpose=`login|link`, expiry ≤ 10 min) and returns the authorization URL: `response_type=code`, `client_id`, `redirect_uri`, `scope=openid profile email`, `state`, `nonce`, `code_challenge`, `code_challenge_method=S256`.
3. Browser authenticates at KAuth and returns to `GET /v1/auth/providers/kauth/callback?code&state&iss`.
4. Server: consume transaction atomically (single use) → check `iss` param equals configured issuer (RFC 9207) → exchange code at the token endpoint with verifier and client secret → validate ID Token (signature via JWKS with `kid`, `alg == RS256`, `iss`, `aud == client_id`, `exp`, `iat` skew ≤ 60 s, `nonce`) → optionally call UserInfo and require same `sub`.
5. Resolve external identity → internal user (see [unified-identity-model](unified-identity-model.md)) → policy checks → create internal session.
6. Discard KAuth access/refresh tokens unless a documented product need exists. `offline_access` is **not** requested for login-only use.

## 5. Claim mapping
| KAuth | Internal |
|---|---|
| `sub` | `externalIdentity.subject` |
| `email` + `email_verified` | candidate email; usable for display/verification only if `email_verified=true`; never used alone to link |
| `name` | display-name hint |
| `acr`/`amr` | recorded on the session as `authAssurance`; `mfa` may satisfy step-up (AUTH-KAUTH-005) |
| `sid` | stored to support future logout correlation |

## 6. Logout
Local logout revokes the platform session. Optional RP-initiated logout redirects to `end_session_endpoint` only if the user asks "sign out of KWork too" and parameter support is confirmed. No Single Logout is promised.

## 7. Configuration & secrets
`KAUTH_CLIENT_ID`, `KAUTH_CLIENT_SECRET` (server-side only, encrypted at rest if stored in DB, otherwise secret manager), redirect URIs per environment registered in KAuth. Metadata cached with TTL (≤ 1 h) and refreshed on unknown `kid` (rate-limited, max 1 refetch/min) to support key rotation.

## 8. Requirements
- AUTH-KAUTH-001 Treat KAuth as external trust boundary.
- AUTH-KAUTH-002 Successful login grants no membership/role.
- AUTH-KAUTH-003 Use only discovery-verified endpoints; configuration read from discovery.
- AUTH-KAUTH-004 Accept RS256 only; S256 PKCE mandatory.
- AUTH-KAUTH-005 `acr=…mfa` may satisfy step-up if policy allows.
- AUTH-KAUTH-006 Linking KAuth never authorizes access to unrelated KWork resources.

## 9. Test cases
Valid login; wrong issuer; wrong audience; bad signature; `alg=none`/HS256 rejected; expired token; wrong nonce; replayed state; missing/incorrect PKCE verifier; `iss` response parameter mismatch; unknown `kid` triggers one JWKS refresh; KAuth outage → graceful error with other login methods still available; unverified email does not link.
