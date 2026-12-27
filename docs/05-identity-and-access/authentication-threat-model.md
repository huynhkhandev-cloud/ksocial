# Authentication Threat Model

Status: **Proposed**; review with a security specialist before implementation. References: OWASP ASVS, OAuth 2.0 Security BCP, OIDC Core.

| Threat | Attack surface | Impact | Prevention | Detection | Recovery |
|---|---|---|---|---|---|
| Account takeover via email-match merge | Link/login conflict | Full account access | No auto-merge; link requires proof of both identities (AUTH-LINK-001/004) | Conflict audit events | Revoke sessions, restore links from audit |
| Credential stuffing / brute force | `/auth/login` | Account compromise | Argon2id, breached-password check, rate limits, throttling, MFA (future) | Login-attempt anomaly alerts | Forced reset, session revoke |
| Login CSRF | Callback | Victim logged into attacker account | State bound to browser via cookie + one-time transaction | `state_mismatch` rate | Revoke session |
| Authorization-code replay/injection | Callback | Session theft | Single-use tx, PKCE S256, code exchange server-side | Tx reuse attempts | Revoke |
| Token substitution / mix-up (provider substitution) | Multi-provider callbacks | Identity spoof | Tx bound to provider; check `iss` param (RFC 9207) and ID token `iss`/`aud` | Issuer mismatch events | Disable provider |
| Forged/unsigned ID token | Callback | Impersonation | JWKS verification, algorithm allow-list, reject `none`/HS* | Signature failures | Rotate keys, disable provider |
| Open redirect | `returnTo`, redirect URIs | Phishing | Exact redirect URI; relative same-site `returnTo` allow-list | Rejected redirects | Patch |
| SSRF via org-supplied issuer | Org SSO config/discovery | Internal network access | HTTPS only; block private/metadata IPs; timeouts; size limits | Egress logs | Disable provider |
| Account linking takeover | Link endpoints | Attacker links identity to victim | Step-up auth; callback user == tx user; fresh provider auth | Link audit | Unlink + revoke |
| External identity collision | Same email, different providers | Wrong-user login | Key `(iss,sub)`; unique index | Conflict events | Support workflow |
| Tenant impersonation / cross-tenant access | Org ids in requests | Data breach | Server-side membership authorization; org-scoped queries; never trust client tenant id | Authorization denial metrics | Incident response, audit |
| Domain-match auto-join | JIT provisioning | Unauthorized membership | Verified domain ≠ membership; JIT opt-in with default minimal role | Membership audit | Remove members |
| Session theft | Cookie/XSS | Takeover | HttpOnly `__Host-` cookies, CSP, short access tokens | Session anomaly | Revoke |
| Refresh token reuse | `/auth/refresh` | Persistent access | Rotation + family revocation | `auth.refresh_reuse` | Family revoked, notify |
| Privilege escalation | Role/permission APIs | Admin access | Deny-by-default, separation of platform vs org roles, audited admin actions | Role change audit | Rollback |
| Provider compromise (KAuth/Google/org IdP) | Trust boundary | Fraudulent logins | Per-provider disable switch, no implicit privileges, MFA/step-up for sensitive ops, assurance (`acr`) recorded | Spike in new-identity logins | Disable provider, revoke its sessions |
| User enumeration | Register/forgot/discover | Privacy | Uniform responses and timing | — | — |
| Client-secret leak | Config/logs | Provider abuse | Server-only, encrypted, redacted logging, rotation | Secret scanning | Rotate |

Privacy/compliance (GDPR, Vietnam personal-data rules): identity data inventory, retention, export and deletion paths are required; **legal validation has not been performed** and no compliance is claimed.
