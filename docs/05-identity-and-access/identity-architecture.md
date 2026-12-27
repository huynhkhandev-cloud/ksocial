# Identity Architecture

Status: **Proposed**. Owner module: `identity` (authentication) and `authorization`. Nothing is implemented.

## 1. Principles
1. One internal user (`userId`, opaque, immutable) regardless of how they authenticate.
2. Authentication ("who?") and authorization ("what may they do?") are separate modules and separate decisions.
3. External tokens (Google, KAuth, org IdP) are inputs to identity resolution, never platform sessions (ADR-012).
4. All authorization is enforced server-side. Frontends only hide UI.
5. Providers are data + a protocol adapter; adding a provider must not change the user domain.

## 2. Context

```mermaid
flowchart LR
  U[User browser /app] -->|HTTPS| API[/api Identity module/]
  API -->|OIDC code+PKCE| G[Google]
  API -->|OIDC code+PKCE| K[KAuth auth.kwork.io.vn/oidc]
  API -->|OIDC code+PKCE| O[Org IdP: Entra/Okta/Keycloak...]
  API --> M[(PostgreSQL)]
  C[/console/] -->|HTTPS, separate audience| API
```

## 3. Provider abstraction
Ports owned by `identity` (domain/application layer; adapters in infrastructure):

| Port | Responsibility |
|---|---|
| `ProviderRegistry` | Resolve a provider config by `providerId` (global or org-scoped) |
| `AuthenticationProtocol` (`oidc`, later `saml`, `webauthn`, `password`) | `begin(tx)` → redirect/challenge; `complete(tx, callback)` → `VerifiedExternalIdentity` |
| `OidcMetadataCache` | Discovery + JWKS caching, rotation-aware refresh |
| `ClaimMapper` | Provider claims → `VerifiedExternalIdentity{issuer, subject, email?, emailVerified, displayName?, assurance}` |
| `IdentityResolver` | `VerifiedExternalIdentity` → internal user / conflict / new-user decision |
| `SessionIssuer` | Create platform session + tokens |
| `AuditSink` | Append authentication audit events |

`VerifiedExternalIdentity` is the only object crossing from protocol adapters into the domain. It contains no tokens.

## 4. Login pipeline (all methods)

```mermaid
sequenceDiagram
  participant B as Browser
  participant A as API (identity)
  participant P as Provider
  B->>A: start(provider, purpose, returnTo)
  A->>A: create one-time transaction (state, nonce, verifier, expiry)
  A-->>B: authorization URL
  B->>P: authenticate
  P-->>B: redirect with code, state, iss
  B->>A: callback
  A->>A: consume transaction atomically, validate redirect/returnTo
  A->>P: token exchange (server-side secret + verifier)
  A->>A: validate ID token (sig, iss, aud, exp, iat, nonce, alg)
  A->>A: map claims -> VerifiedExternalIdentity
  A->>A: resolve internal user; status + org policy checks
  A->>A: create session; audit
  A-->>B: platform session cookie
```

Password login enters the same pipeline at "resolve internal user" with a `VerifiedCredential` instead of an external identity.

## 5. OIDC validation checklist (AUTH-OIDC-001…)
- AUTH-OIDC-001 Authorization Code flow only; no implicit/hybrid.
- AUTH-OIDC-002 PKCE S256, verifier ≥ 43 chars from CSPRNG, stored only server-side in the transaction.
- AUTH-OIDC-003 `state` and `nonce` unique, CSPRNG, ≥ 128 bits, single-use, TTL ≤ 10 min, bound to browser (secure cookie binding id) and provider.
- AUTH-OIDC-004 Verify `iss` authorization-response parameter when the provider supports RFC 9207 (KAuth does).
- AUTH-OIDC-005 Algorithm allow-list per provider (default RS256); reject `none` and symmetric algorithms.
- AUTH-OIDC-006 Validate signature, `iss`, `aud` (must contain client id; if multiple, `azp` must equal client id), `exp`, `iat` (±60 s skew), `nonce`.
- AUTH-OIDC-007 JWKS cached; unknown `kid` triggers at most one refresh per minute per provider.
- AUTH-OIDC-008 Redirect URIs from configuration only; `returnTo` is validated against an allow-list of same-site relative paths (no open redirect).
- AUTH-OIDC-009 Client secrets never reach the browser, logs, or API responses.
- AUTH-OIDC-010 Token endpoint and metadata fetches use TLS, short timeouts, SSRF protections (block private/link-local ranges) — critical for org-supplied issuer URLs.

## 6. Authentication ≠ authorization
After authentication the `authorization` module resolves, per request: user status → active organization membership → workspace/team membership → roles → permissions → plan entitlements. Authentication outcome is carried only as `userId`, `sessionId`, `authAssurance` (amr/acr summary) and `authTime`. A valid Google/KAuth/org identity implies **no** membership, role, admin right or entitlement.

Permission model (proposed): `Permission = resource:action` (e.g. `org:manage_sso`), grouped in `Role`s scoped to `platform | organization | workspace | team`. Policy evaluation: deny by default; platform roles never implicitly grant tenant data access (support access requires explicit, time-boxed, audited grant).

## 7. Extension points
New OIDC provider = new `IdentityProvider` record + claim-mapping config. New protocol (SAML, WebAuthn, TOTP) = new `AuthenticationProtocol` adapter; `IdentityResolver`, sessions, audit unchanged. TOTP/WebAuthn are modelled as *credentials/factors* on the user (step-up and MFA), not as separate accounts.
