# Session Management

Status: **Proposed** (ADR-012). External provider tokens are never platform session tokens.

## Strategy
- **Browser apps (`/app`, `/console`):** server-managed session via `__Host-` prefixed cookie: `Secure; HttpOnly; SameSite=Lax` (`Strict` for `/console`), opaque random session id (≥ 256 bits). Short-lived access credential rotated by refresh. CSRF defence: SameSite + double-submit/Origin check on state-changing requests.
- **Access token:** short-lived (≈ 10–15 min), signed, audience-specific (`app` vs `console`), contains `sub=userId`, `sid`, `authTime`, `amr`; no roles/permissions embedded as authority (authorization is evaluated server-side from current data).
- **Refresh token:** opaque, stored hashed; rotating with **token families**; reuse of a rotated token revokes the whole family and raises a security event.
- Lifetimes (starting values, **Unresolved** pending product decision): idle 30 days / absolute 90 days for `/app`; idle 30 min / absolute 8 h for `/console`.

## Requirements
- AUTH-SESSION-001 Session created only after resolution + status + policy checks.
- AUTH-SESSION-002 Refresh rotation with reuse detection (family revocation).
- AUTH-SESSION-003 User can list sessions (device, coarse location, last seen, auth method) and revoke one or all others.
- AUTH-SESSION-004 Password change, MFA reset, unlink provider, account suspension revoke relevant sessions.
- AUTH-SESSION-005 Session fixation prevented: new id on login and on privilege change.
- AUTH-SESSION-006 Suspicious events (impossible travel heuristics, family reuse) → revoke + notify; no hard geo-blocking by default.
- AUTH-SESSION-007 Console sessions require MFA (platform policy).

## Logout semantics
| Action | Effect |
|---|---|
| Application logout | Revoke current session + refresh family; clear cookie |
| Revoke all sessions | Revoke all families for user |
| External provider logout | Optional redirect to provider end-session endpoint (KAuth advertises one). Not default |
| Single Logout / back-channel | **Not promised.** Needs provider support (KAuth does not advertise back-channel logout) and an explicit later ADR |
