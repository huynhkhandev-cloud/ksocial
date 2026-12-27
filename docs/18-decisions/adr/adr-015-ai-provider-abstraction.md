# ADR-015: AI provider abstraction

- **Status:** Proposed
- **Date:** 2026-12-27

## Context
Multiple models, metering.

## Decision
LlmProvider port; OpenAI-compatible adapter where documented; pre/post usage metering; permission-filtered RAG.

## Alternatives
Direct vendor SDK calls.

## Advantages
Swap providers, quotas.

## Disadvantages
Lowest-common-denominator features.

## Consequences
Cost data must be maintained.

## References
[integration-architecture.md](../../11-integrations/integration-architecture.md)
