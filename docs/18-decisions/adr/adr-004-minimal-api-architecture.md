# ADR-004: Minimal API architecture

- **Status:** Proposed
- **Date:** 2026-12-27

## Context
Thin handlers required by brief.

## Decision
Handlers only authenticate/validate/call use case/map response.

## Alternatives
Controller-heavy MVC style.

## Advantages
Clear boundaries, testable use cases.

## Disadvantages
More files.

## Consequences
Lint rule: no persistence in http layer.

## References
[backend-architecture.md](../../06-backend/backend-architecture.md)
