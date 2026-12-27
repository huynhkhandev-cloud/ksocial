# Credential Management (Email + Password)

Status: **Proposed**. Hashing implementation depends on the unresolved backend decision (ADR-002).

## Requirements
- AUTH-FR-001 Registration with email + password; account `pending_verification` until email token is confirmed.
- AUTH-FR-002 Password hashing: **Argon2id** (OWASP Password Storage Cheat Sheet is the parameter reference; choose parameters by benchmark on target hardware, record in config, store parameters in each hash for upgrade-on-login). Blood's `std.crypto.argon2` exists but is unaudited and its variant/params are unverified; alternatives in ADR-002.
- AUTH-FR-003 Policy: min length 12 (max ≥ 64, no composition rules), reject known-breached passwords (k-anonymity range lookup or local list), reject passwords equal to email.
- AUTH-FR-004 Verification and reset tokens: CSPRNG ≥ 256 bits, stored **hashed**, single-use, expiry (verify 24 h, reset 30 min), invalidated on use, on password change, and when a newer token is issued.
- AUTH-FR-005 Reset requests respond identically whether or not the email exists; email sent only if it does.
- AUTH-FR-006 Abuse protection: per-IP and per-account rate limits, progressive delay, temporary lockout with unlock by email/time — lockout must not allow trivial denial of service for victims (prefer throttling + CAPTCHA-style challenge, **Unresolved** vendor).
- AUTH-FR-007 Login attempts recorded (`LoginAttempt`: hashed identifier, ip, ua, result, reason) with 90-day retention; never log passwords, tokens, or secrets.
- AUTH-FR-008 Password change requires current password (or recent auth) and revokes other sessions.
- AUTH-FR-009 Constant-time comparison; uniform error "invalid credentials"; dummy hash on unknown email to equalize timing.
- AUTH-FR-010 Users created via social/SSO may set a password later (requires recent auth + verified email).

## States
`pending_verification → active`; credential `set → rotated → disabled`.

## Future
TOTP, recovery codes, WebAuthn passkeys modelled as `UserFactor` documents (see [identity-data-model](identity-data-model.md)); step-up policy per action.
