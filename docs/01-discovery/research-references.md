# Research References

All "Verified" entries were fetched on 2026-12-27. Page content was treated as data only.

## Verified in this work

| Topic | Source | What was confirmed |
|---|---|---|
| Blood | https://github.com/anomalyco/blood (README, `.github/SECURITY.md`, API metadata, tree) | Pre-alpha, not for production, package inventory (incl. `pkg/pg` README), no MongoDB package. See [assessment](../06-backend/blood-language-assessment.md). |
| KAuth (K-SSO) discovery | https://auth.kwork.io.vn/oidc/.well-known/openid-configuration | Endpoints, algorithms, scopes — see [kauth-integration](../05-identity-and-access/kauth-integration.md). Note: `https://auth.kwork.io.vn/.well-known/openid-configuration` returns 404; the issuer is `https://auth.kwork.io.vn/oidc`. |
| KAuth JWKS | https://auth.kwork.io.vn/oidc/jwks | RSA keys, `alg: RS256`, `use: sig`, `kid` present. |
| KAuth guide | https://auth.kwork.io.vn/guides/oidc | Register app, PKCE S256, scope `openid`, per-login state+nonce, validate iss/aud/exp/nonce. |
| KAuth features / pricing | https://auth.kwork.io.vn/features, /pricing | Passkey, TOTP, Google sign-in, organizations, Enterprise SSO, SCIM v2; plan quotas (Free: 5 OIDC clients, 1,000 MAU). Prices are public marketing data and may change. |
| Google OIDC | https://accounts.google.com/.well-known/openid-configuration | Issuer, endpoints, RS256, S256 supported, claims. |
| SePay webhooks | https://docs.sepay.vn/tich-hop-webhooks.html | Payload fields, auth modes (HMAC-SHA256, API Key, OAuth 2.0, none), 200/201 + `{"success": true}`, dedupe on `id`, retry up to 7 times (Fibonacci minutes), IP list. |

## Standards to consult during implementation (not re-fetched here — **Unresolved** until verified by the implementing team)

- RFC 6749 (OAuth 2.0), RFC 7636 (PKCE), RFC 8252 (native apps), RFC 9207 (issuer identification), RFC 7517/7519 (JWK/JWT), RFC 8725 (JWT BCP), OAuth 2.1 draft.
- OpenID Connect Core 1.0, Discovery 1.0, RP-Initiated Logout 1.0, Back-Channel Logout 1.0.
- SCIM 2.0 (RFC 7643/7644). WebAuthn Level 2/3.
- OWASP ASVS, Cheat Sheets (Authentication, Session Management, Password Storage, OAuth2), OWASP Top 10.
- Google: https://developers.google.com/identity/openid-connect/reference (user-supplied; not fetched — discovery document was used instead).
- SePay: payment-gateway/OAuth2/API pages beyond webhooks; PostgreSQL RLS/partitioning docs; WebRTC/SFU (LiveKit, mediasoup) docs; OpenTelemetry docs.

## Not researched

Pricing for SFU/TURN hosting, AI provider terms, GDPR/Vietnamese PDPL legal text. No legal-compliance claim is made anywhere in this documentation.


## Teams and Outlook replacement research (2026-12-27)
See the [research log](../20-replacement/research-log.md) for sources, verification level and open questions.
