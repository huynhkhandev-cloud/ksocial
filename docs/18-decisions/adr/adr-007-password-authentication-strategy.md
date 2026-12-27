# ADR-007: Password authentication strategy

- **Status:** Proposed
- **Date:** 2026-12-27

## Context
Email+password required.

## Decision
Argon2id, breached-password check, hashed single-use tokens, throttling.

## Alternatives
bcrypt/scrypt/PBKDF2.

## Advantages
Current OWASP guidance.

## Disadvantages
Implementation availability depends on ADR-002.

## Consequences
Tune parameters by benchmark.

## References
[credential-management.md](../../05-identity-and-access/credential-management.md)
