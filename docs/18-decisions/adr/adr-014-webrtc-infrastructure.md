# ADR-014: WebRTC infrastructure

- **Status:** Proposed
- **Date:** 2026-12-27

## Context
Calls/meetings.

## Decision
SFU + TURN as separate infrastructure; P2P only 1:1.

## Alternatives
Build media in API; mesh only.

## Advantages
Scales group calls.

## Disadvantages
Extra infra cost.

## Consequences
Pick LiveKit/mediasoup after evaluation.

## References
[realtime-architecture.md](../../12-realtime/realtime-architecture.md)
