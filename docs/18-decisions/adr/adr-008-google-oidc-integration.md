# ADR-008: Google OIDC integration

- **Status:** Proposed
- **Date:** 2026-12-27

## Context
Social login.

## Decision
Code+PKCE S256; key (iss,sub); identity scopes only.

## Alternatives
Google Identity Services one-tap only.

## Advantages
Standard flow reuse.

## Disadvantages
Server-side flow required.

## Consequences
Gmail is separate integration.

## References
[google-integration.md](../../05-identity-and-access/google-integration.md)
