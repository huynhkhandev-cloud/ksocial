# Implementation Roadmap

Status: **Proposed.** Phase 0 is new: ADR-002 chose Blood + PostgreSQL, but viability must be proven by a spike before committing Phase 2.

| Phase | Objectives & scope | Depends on | Key deliverables | Main risks | Acceptance |
|---|---|---|---|---|---|
| 0 Decisions & Blood spike | Formally accept ADR-002 risks R1–R5; ADR-003; KAuth/Google client registration; hosting. Spike in Blood: `pkg/http` server + `pkg/pg` pool with `SET LOCAL` + RLS inside a transaction, migrations via `pkg/sql`, argon2id hash/verify with chosen params, RS256 ID-token verification against KAuth JWKS using `pkg/jwt`, WebSocket load sample, behaviour behind a TLS-terminating proxy; pass the three capacity gates NFR-GATE-001…003 (6,000 WebSocket connections; 200 req/s at p95 < 300 ms; Argon2id 250–500 ms without blocking) | — | Signed-off ADRs; spike report with pass/fail per item; KAuth/Google client IDs per env | Spike fails (missing/buggy library) → revisit ADR-002 | Each spike item passes or has a documented workaround; all NFR gates pass, or tier targets are lowered / ADR-002 is reopened |
| 1 Foundation | Repo standards, initial commit, `/api` skeleton, CI, lint/TS alignment, observability, test harness, config/secrets | 0 | Running health endpoint, CI green, arch tests | Tooling drift | CI passes on empty modules |
| 2 Identity & SaaS core | Users, password auth, Google, KAuth, sessions, authorization, orgs/memberships/invitations, account linking, console skeleton | 1 | Auth APIs, Account Security UI, audit | Account-linking flaws, IdP outages | [authentication-testing](../14-testing/authentication-testing.md) passes; security review |
| 3 Communication | Conversations, messages, realtime, presence, notifications, attachments | 2 | Chat in `/app` | WS scale | Delivery/ordering tests |
| 4 Meetings | Calendar, invitations, WebRTC via SFU | 2,3 | Schedule + join meeting | Media infra cost | 2-party and group call works |
| 5 Email | External mailbox integration, transactional mail | 2 | Inbox sync, send | Provider API limits | Sync round-trip |
| 6 Monetization | Plans, subscriptions, SePay webhook, invoices, quotas | 2 | Paid flow with reconciliation | Reconciliation gaps | Idempotent webhook tests |
| 7 AI | Provider abstraction, metering, assistant, RAG | 2,6 | Quotas + analytics | Data leakage via retrieval | Permission-filtered retrieval tests |
| 8 Enterprise | Org SSO hardening, SCIM evaluation, passkeys/MFA, compliance, DR | 2 | Enterprise features | Provider variance | Customer pilots |
| 9 Replacement foundations | Collect company numbers; evaluate the mail engine (ADR-017), SFU and egress benchmarks, office editor fidelity; legal review of Vietnamese data and telecom rules; choose hosting | 0 | Signed ADR-017/019, benchmark report, sizing, legal memo | Candidate engines fail evaluation; no company inputs | Each evaluation item passes or has a fallback |
| 10 Hosted mail and calendar | Mail engine deployment, domains, directory provisioning, JMAP web client, shared mailboxes, calendar with iMIP, deliverability warm-up | 2, 9 | Pilot group on KSocial mail | Reputation, tenant isolation | Pilot sends and receives for 4 weeks with clean DMARC reports |
| 11 Compliance and migration | Retention, hold, eDiscovery, DLP; migration tooling and waves; mobile apps | 10 | Company migrated in waves | Data loss, adoption | Waves complete with rollback proven; sign-off to retire Microsoft 365 |
| 12 Calling (optional) | PSTN via SIP bridge per ADR-018 | 4, legal | Calling pilot | Licensing | Only after legal and carrier inputs |

## Scale tiers and phases
Tiers are defined in [non-functional-requirements](../03-product-requirements/non-functional-requirements.md).
| Tier | Target moment | Phases that must be done |
|---|---|---|
| Pilot (2,000 users, 300 concurrent, 99.0%) | After Phase 3 (identity + messaging) | 0–3; backups and basic monitoring from Phase 1 |
| Launch (20,000 users, 3,000 concurrent, 99.5%) | Before public release | 0–3 plus 6 if paid plans launch, 2 API instances, DB replica, restore drill passed |
| Growth (200,000 users, 30,000 concurrent) | Not scheduled | Realtime gateway split, load tests at 2× target, Phase 8 items as needed |
Meetings (Phase 4), email (Phase 5) and AI (Phase 7) join the tier plan when their own load numbers are defined.

Org OIDC foundation (Phase 2) is limited to config + login; SCIM and passkeys are Phase 8 unless demand moves them.
