# Authentication Testing

Status: **Proposed.** No tests exist today. Tests run against fake OIDC providers (local issuer with controllable keys/claims) plus contract tests against real discovery documents.

| ID | Scenario | Expected |
|---|---|---|
| T-AUTH-001 | Register → verify email → login | Active session; unverified cannot login |
| T-AUTH-002 | Wrong password / unknown email | Same error and similar timing; attempt logged |
| T-AUTH-003 | Reset token reuse/expired/after newer token | Rejected |
| T-AUTH-004 | Concurrent logins/resets (race) | One token consumption wins; no duplicate users |
| T-OIDC-001 | Valid Google / KAuth / org login | Session for correct user |
| T-OIDC-002 | Invalid issuer, audience, signature | Rejected, audited |
| T-OIDC-003 | `alg=none`, HS256 with public key as secret | Rejected |
| T-OIDC-004 | Expired ID token, `iat` in far future | Rejected |
| T-OIDC-005 | Wrong nonce / state / replayed state / expired tx | Rejected |
| T-OIDC-006 | Wrong PKCE verifier | Token exchange fails |
| T-OIDC-007 | `iss` response param mismatch (mix-up) | Rejected |
| T-OIDC-008 | Unknown `kid` → one JWKS refresh; rotation works | Pass; refresh rate-limited |
| T-OIDC-009 | Provider disabled / provider outage | Clear error; other methods work |
| T-ID-001 | Known `(iss,sub)` | Existing user, even if email changed |
| T-ID-002 | New identity with email of existing user | Conflict outcome; **no merge**, no existence leak |
| T-ID-003 | Same `sub`, different issuer | Different identity |
| T-LINK-001 | Link flow success; second user links same identity | 409 |
| T-LINK-002 | Callback with different session user | Rejected |
| T-LINK-003 | Unlink last method; unlink org-required provider | Rejected |
| T-LINK-004 | Link without recent auth | `recent_auth_required` |
| T-SSO-001 | Org with enforced SSO: password login to org resources | Blocked/step-up |
| T-SSO-002 | Verified domain, user not invited, JIT off | No membership |
| T-SSO-003 | Org IdP issuer pointing to private IP / metadata IP | Rejected (SSRF) |
| T-SES-001 | Refresh reuse | Family revoked + notification |
| T-SES-002 | Revoked/suspended user's access token | Denied on next request (server-side check) |
| T-AZ-001 | Cross-tenant ID substitution | 403/404 |
| T-AZ-002 | Privilege escalation via role endpoints | Denied |
| T-SEC-001 | Logs/API responses scanned for secrets, hashes, tokens | None found |

Also: load test of login/callback; accessibility and e2e (Playwright) for login, link, unlink, sessions UI; mutation tests on token validation; fuzzing of JWT parsing.
