# ADR-010: Organization OIDC strategy

- **Status:** Proposed
- **Date:** 2026-12-27

## Context
Enterprise SSO per organization.

## Decision
Org-owned OIDC config, verified domains, opt-in JIT, SSRF-safe discovery.

## Alternatives
SAML first; global IdP only.

## Advantages
Covers Entra/Okta/Keycloak/Auth0.

## Disadvantages
Provider variance, SSRF surface.

## Consequences
SCIM deferred to Phase 8.

## References
[organization-sso.md](../../05-identity-and-access/organization-sso.md)
