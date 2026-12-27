# ADR-009: KAuth OIDC integration

- **Status:** Proposed
- **Date:** 2026-12-27

## Context
Central KWork identity.

## Decision
Standard OIDC client against issuer https://auth.kwork.io.vn/oidc; treated as external trust boundary; no implicit privileges.

## Alternatives
Embed KAuth as user DB; use KAuth tokens as sessions.

## Advantages
Decoupled, replaceable.

## Disadvantages
Dependency on KAuth availability/quotas.

## Consequences
Open items in kauth-integration (logout, refresh, quotas).

## References
[kauth-integration.md](../../05-identity-and-access/kauth-integration.md)
