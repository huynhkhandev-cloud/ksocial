# ADR-016: Payment integration (SePay)

- **Status:** Proposed
- **Date:** 2026-12-27

## Context
Vietnam bank-transfer payments.

## Decision
Verified webhook is sole source of truth; idempotent by SePay id; reconciliation job.

## Alternatives
Trust redirect pages.

## Advantages
Correct financial state.

## Disadvantages
Manual refunds; limited to bank transfer.

## Consequences
Read signature docs before building.

## References
[integration-architecture.md](../../11-integrations/integration-architecture.md)
