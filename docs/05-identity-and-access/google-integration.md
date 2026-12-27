# Google Sign-In (OIDC)

Status: **Proposed**. Endpoints **Verified** from `https://accounts.google.com/.well-known/openid-configuration` (2026-12-27).

| Item | Value |
|---|---|
| Issuer | `https://accounts.google.com` |
| Authorization | `https://accounts.google.com/o/oauth2/v2/auth` |
| Token | `https://oauth2.googleapis.com/token` |
| UserInfo | `https://openidconnect.googleapis.com/v1/userinfo` |
| JWKS | `https://www.googleapis.com/oauth2/v3/certs` |
| Revocation | `https://oauth2.googleapis.com/revoke` |
| Signing | RS256 |
| PKCE | `S256` (and `plain` — we only use S256) |
| Scopes | `openid email profile` |
| Claims | `sub, email, email_verified, name, given_name, family_name, picture, iss, aud, exp, iat` |

## Rules
- AUTH-GOOGLE-001 Authorization Code + PKCE S256, per-attempt `state` and `nonce`.
- AUTH-GOOGLE-002 Validate ID Token: signature (JWKS by `kid`), `iss` equals `https://accounts.google.com`, `aud == client_id`, `exp`, `iat`, `nonce`.
- AUTH-GOOGLE-003 External key is `(https://accounts.google.com, sub)`. Email is never the key.
- AUTH-GOOGLE-004 Treat `email` as verified only when `email_verified=true`. Google email may change; `sub` is stable.
- AUTH-GOOGLE-005 Scopes limited to identity. **Gmail/Calendar access is a separate integration** with separate consent (see [integrations](../11-integrations/integration-architecture.md)); signing in with Google never grants mailbox access.
- AUTH-GOOGLE-006 Google Workspace `hd` claim, if present, is a hint only. It never grants organization membership; organization SSO is configured separately ([organization-sso](organization-sso.md)).
- AUTH-GOOGLE-007 Redirect URIs must be pre-registered in Google Cloud Console and exactly match.

## Behaviour
1. `POST /v1/auth/providers/google/start` → authorization URL.
2. Callback validates, resolves identity:
   - Existing `(iss, sub)` link → sign in that user.
   - New identity, no logged-in user → if the verified email matches an existing internal account, **do not merge**: return a generic "continue by signing in to your existing account, then link Google in Security settings" outcome (account-linking conflict flow). If no match, create a new user (if registration is allowed) with the verified email.
   - Logged-in user in `link` transaction → link flow ([account-linking](account-linking.md)).
3. Discard Google tokens after validation (no mailbox scope requested).

## Tests
Invalid issuer/audience/signature/nonce/state; `email_verified=false`; email collision with existing password account (must not merge); same `sub` with changed email; revoked Google consent; Google outage.
