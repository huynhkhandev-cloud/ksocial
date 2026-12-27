# ADR-001: Modular monolith before microservices

- **Status:** Proposed
- **Date:** 2026-12-27

## Context
One deployable with enforced module boundaries; no team or load evidence for distribution; greenfield.

## Decision
Start as a modular monolith; extract modules only when load/ownership justifies (order in architecture-overview).

## Alternatives
Microservices from day one; classic layered monolith.

## Advantages
Simple ops, atomic local transactions, fast iteration, clear extraction seams.

## Disadvantages
Discipline needed to keep boundaries; single scaling unit initially.

## Consequences
Boundary/arch tests mandatory; outbox events from the start.

## References
[architecture-overview.md](../../04-architecture/architecture-overview.md)
