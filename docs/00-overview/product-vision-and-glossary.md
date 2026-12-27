# Product Vision and Glossary

## Vision
An enterprise communication and collaboration SaaS combining messaging, meetings, email/calendar integration, collaboration, AI assistance and subscription billing for individuals, teams and organizations. References for capabilities only: Teams, Outlook, Slack, Zoom, Google Workspace. Nothing is implemented yet ([assessment](../01-discovery/repository-assessment.md)).

Delivery is staged by [roadmap](../17-roadmap/implementation-roadmap.md); identity and SaaS core come first because every other module depends on them.

## Architecture principles
Domain boundaries first; modular monolith; explicit dependency direction; tenant isolation by construction; security by default; observable; no premature microservices; no unverified third-party claims; current vs target state always distinguished.

## Glossary
| Term | Meaning |
|---|---|
| User | Internal platform account with stable `userId` |
| External identity | Identity at a provider, keyed by `(issuer, subject)` |
| Provider | Global (Google, KAuth), organization OIDC, or user-linked sign-in source |
| KAuth / K-SSO | KWork central identity provider at `auth.kwork.io.vn`; external trust boundary |
| Tenant | Isolation unit; an organization, or a user's personal tenant |
| Organization | Tenant with members, policies, billing |
| Membership | User↔organization relation granting roles; never implied by authentication or email domain |
| Platform admin | Operator using `/console`; distinct from organization admin |
| Session | Platform-issued credential set; independent from provider tokens |
| Step-up | Re-authentication required for sensitive actions |
| Transaction | One-time authentication attempt record (state, nonce, PKCE) |
| JIT provisioning | Creating membership/user on first SSO login under an admin-enabled policy |
| SFU | Selective forwarding unit for WebRTC media |
| Outbox | Transactional table used to publish events reliably |
