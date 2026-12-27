# ADR-013: Real-time infrastructure

- **Status:** Proposed
- **Date:** 2026-12-27

## Context
Chat/presence.

## Decision
WebSocket gateway + pub/sub; SSE fallback.

## Alternatives
Polling; third-party chat SaaS.

## Advantages
Control, latency.

## Disadvantages
Operate gateway.

## Consequences
Load test chosen runtime.

## References
[realtime-architecture.md](../../12-realtime/realtime-architecture.md)
