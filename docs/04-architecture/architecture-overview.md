# Architecture Overview

Status: **Proposed**. Current state: only two React scaffolds exist ([assessment](../01-discovery/repository-assessment.md)).

## Strategy
Modular monolith first (ADR-001): one deployable `/api`, strict module boundaries, in-process application APIs and domain events, extraction later where load or team ownership justifies it. Language/DB choices are gated by ADR-002.

## Containers
```mermaid
flowchart TB
  subgraph Clients
    APP[/app React SPA/]
    CON[/console React SPA/]
  end
  subgraph Platform
    API[/api modular monolith/]
    RT[Realtime gateway WebSocket]
    JOBS[Background workers + outbox]
  end
  DB[(Primary DB)]
  CACHE[(Redis-compatible cache/pubsub)]
  OBJ[(Object storage)]
  SFU[SFU + TURN media infra]
  APP --> API
  CON --> API
  APP --> RT
  API --> DB
  API --> CACHE
  API --> OBJ
  JOBS --> DB
  RT --> CACHE
  APP -. media .-> SFU
  API --> EXT1[Google / KAuth / Org IdPs]
  API --> EXT2[SePay]
  API --> EXT3[AI providers]
  API --> EXT4[Email providers]
```
Realtime gateway can start inside `/api` and be split later. Media (WebRTC) is always separate infrastructure ([realtime](../12-realtime/realtime-architecture.md)).

## Modules and ownership (initial grouping)

| Module | Owns | Notes |
|---|---|---|
| `identity` | users, credentials, external identities, providers, transactions, sessions, security audit | auth only |
| `authorization` | roles, permissions, policy evaluation | no user records |
| `organizations` | organizations, tenants, memberships, invitations, org login policy, org IdP config | merges Tenants+Organizations (a tenant *is* an organization; individual accounts get a personal tenant) |
| `profiles` | user profile/preferences | |
| `messaging` | conversations, messages, reactions, receipts | |
| `presence` | ephemeral presence/typing (cache) | grouped with realtime gateway |
| `meetings` | calendar events, meetings, calls metadata | Calls+Meetings+Calendar grouped initially |
| `mail` | mail accounts, sync, drafts | Email integration, not hosting |
| `files` | files, document metadata | |
| `notifications` | in-app/push/email notifications | |
| `search` | indexes, permission-filtered queries | |
| `ai` | providers, models, assistant, RAG, usage | AI Platform + AI Usage grouped |
| `billing` | plans, subscriptions, invoices, payments, entitlements, quotas | Subscriptions+Billing+Payments grouped |
| `platform-admin` | console use cases, feature flags, config | orchestrates via other modules' APIs |
| `audit` | cross-domain audit log | identity keeps its own security log |

## Dependency rules
1. `api(http) → application → domain`; `infrastructure → application/domain` (implements ports). Domain depends on nothing outside itself.
2. Modules interact only through each other's **public application interface** or **domain/integration events**. No cross-module collection access (enforced by lint/arch tests).
3. `authorization` and `identity` are leaf-level dependencies for all modules; no cycles.
4. No generic `shared`/`common` folder for business logic. A `kernel` may contain only ids, result/error types, clock, and event contracts.

```mermaid
flowchart LR
  platform-admin --> organizations & billing & identity & ai & audit
  messaging --> authorization & organizations & notifications & files
  meetings --> authorization & organizations & notifications
  mail --> authorization & identity & notifications
  ai --> authorization & billing & search & files & messaging
  billing --> organizations
  organizations --> identity & authorization
  identity --> audit
```

## Extraction path
Order by likelihood: realtime gateway → notifications/mail workers → ai → files → billing → identity (last; shared by everything). Prerequisites: module has own data, outbox events, versioned contracts, no shared transactions.
