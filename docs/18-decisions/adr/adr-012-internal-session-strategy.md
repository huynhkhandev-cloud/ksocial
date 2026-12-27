# ADR-012: Internal session strategy

- **Status:** Proposed
- **Date:** 2026-12-27

## Context
External tokens must not be sessions.

## Decision
Platform sessions: opaque cookie + short signed access token + rotating refresh families.

## Alternatives
Use provider tokens; long-lived JWT only.

## Advantages
Revocable, provider-independent.

## Disadvantages
Session store needed.

## Consequences
Lifetimes are open product decisions.

## References
[session-management.md](../../05-identity-and-access/session-management.md)
