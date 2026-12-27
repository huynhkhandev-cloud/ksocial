# ADR-006: Unified identity model

- **Status:** Proposed
- **Date:** 2026-12-27

## Context
Multiple login methods per person.

## Decision
One internal user; external identities keyed by (issuer, subject); no email-based merge.

## Alternatives
Account per provider; email-keyed identity.

## Advantages
Stable userId, safe linking.

## Disadvantages
Conflict workflow needed.

## Consequences
Unique index (issuer,subject).

## References
[unified-identity-model.md](../../05-identity-and-access/unified-identity-model.md)
