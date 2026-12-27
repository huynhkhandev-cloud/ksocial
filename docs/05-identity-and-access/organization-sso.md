# Organization OIDC / Enterprise SSO

Status: **Proposed**. Owner: `organizations` module owns policy and provider config; `identity` owns the protocol and resolution.

## Provider ownership
| Provider type | Owner | Managed by |
|---|---|---|
| Global (Google, KAuth) | Platform | `/console` |
| Organization OIDC | One organization | Org admin in `/app` (plan-gated) |
| User-linked identity | One user | The user |

## Configuration (`OrganizationIdentityProvider`)
`issuer`, `clientId`, `clientSecret` (encrypted, write-only), endpoints (from discovery; manual override allowed but validated), `scopes` (default `openid profile email`), `claimMapping`, `allowedAlgorithms` (default RS256), `redirectUri` (platform-generated per org/provider), `status` (`draft|active|disabled`), `jitProvisioning`, `domains[]`.

Provider differences to document per IdP at implementation time (**Unresolved**, verify with each vendor's docs): Microsoft Entra (tenant-specific issuer, `tid`/`oid`, v2.0 endpoints, email may be absent), Google Workspace (`hd`), Okta (custom auth server issuer), Keycloak (realm issuer), Auth0 (tenant domain issuer). Never assume identical claims; always key on `(issuer, sub)`.

## Rules
- AUTH-SSO-001 Domain verification (DNS TXT challenge) is separate from membership. A verified domain only (a) enables org login discovery by email domain and (b) makes IdP-supplied emails for that domain trusted. It never creates membership.
- AUTH-SSO-002 Membership requires an invitation, an admin approval, or an explicit JIT policy that the org admin enabled (and which is limited to verified domains and a default least-privilege role).
- AUTH-SSO-003 "Test connection" runs discovery + a test login in a transaction flagged `purpose=test`; it never creates users/links.
- AUTH-SSO-004 Issuer/endpoint URLs are SSRF-protected: https only, no private/loopback/link-local/metadata IPs, DNS-rebinding-safe resolution, response size/time limits.
- AUTH-SSO-005 Activation requires a successful test and at least one owner who retains a non-SSO recovery path (break-glass) unless the plan explicitly allows SSO-only.
- AUTH-SSO-006 Client secrets: encrypted at rest (envelope encryption), never returned by any API (only `secretSet: true` and last-4 fingerprint), rotatable.

## Login policy (per organization)
`allowedMethods ⊆ {password, google, kauth, org_oidc}`, `enforceSso: bool`, `ssoFallback: none|owners_only`.

| Situation | Behaviour |
|---|---|
| Existing member, policy enforces SSO | Must complete org OIDC when accessing that org's resources; other methods still sign in to the global account but org context stays locked (step-up to org SSO) |
| New invited user | Invitation links to org; they authenticate with an allowed method; membership created from invitation, not from email domain |
| User in multiple orgs | Session is global; each org has its own policy evaluated when switching/accessing that org. Session records which org SSO assertions it holds |
| Org switches to enforce SSO | Existing sessions keep global access; access to org resources requires SSO within `ssoReauthWindow`; owners notified; fallback owners retained |
| External identity disabled at IdP | Next login fails; JIT-created membership suspended on next sync/login; SCIM (future) deprovisions proactively. Session lifetime bounds exposure; admins may revoke sessions |

## Account discovery
`POST /v1/auth/discover {email}` always returns the same response shape and timing: list of generally enabled methods, plus an org-SSO hint only when the email domain is a *verified* org domain whose policy allows disclosure. No existence leak for individual emails (AUTH-SSO-007).

## SCIM 2.0 (future, Phase 8)
Evaluate per customer demand. Not every IdP offers it. KAuth advertises SCIM v2 on its own platform (public feature page) but its use for this product's tenants is **Unresolved**.

## Audit events
`org.sso.provider.created|updated|activated|disabled|secret_rotated|test_run`, `org.sso.login.succeeded|failed`, `org.sso.policy.changed`, `org.domain.verified`.
