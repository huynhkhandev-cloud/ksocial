# ADR-011: Account linking security

- **Status:** Proposed
- **Date:** 2026-12-27

## Context
Account-takeover risk.

## Decision
Link requires session + fresh provider auth + step-up; no auto-merge; conflicts go to recovery workflow.

## Alternatives
Auto-link on verified email.

## Advantages
Prevents takeover.

## Disadvantages
More friction.

## Consequences
Audit all link events.

## References
[account-linking.md](../../05-identity-and-access/account-linking.md)
