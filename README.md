<div align="center">

# KSocial

**Enterprise communication and collaboration, built for organizations that need one place for teams, mail and meetings.**

[Documentation](docs/README.md) · [Architecture](docs/04-architecture/architecture-overview.md) · [Roadmap](docs/17-roadmap/implementation-roadmap.md) · [Decisions](docs/18-decisions/README.md)

![status](https://img.shields.io/badge/status-pre--alpha-orange) ![api](https://img.shields.io/badge/API-Blood-black) ![db](https://img.shields.io/badge/database-PostgreSQL-336791) ![web](https://img.shields.io/badge/web-React%2019-61dafb)

</div>

## Overview

KSocial is a multi-tenant SaaS platform for team messaging, shared workspaces and, later, mail integration and meetings. It is designed around a **unified identity**: one person can sign in with email and password, Google, KAuth (K-SSO) or their organization's own OIDC provider, and every method resolves to the same user without ever merging accounts by email address alone.

> **Status: pre-alpha.** Sign-in, sessions and the application shell work end to end in memory. Persistence, provider callbacks, messaging and everything else on the roadmap are not built yet. See [What works today](#what-works-today).

**Goal:** replace Microsoft Teams and Outlook for a company. What that requires, and what is still missing, is in the [replacement program](docs/20-replacement/README.md).

## What works today

| Area | State |
| --- | --- |
| Email + password registration and login | Working, in-memory store. Argon2id hashing, neutral registration responses, timing-equalized login |
| Session cookie | Working. `__Host-` prefixed, `HttpOnly`, `Secure`, `SameSite=Lax`; only a hash of the token is stored |
| OIDC start (Google, KAuth) | Working. Authorization Code + PKCE S256, state and nonce |
| OIDC callback (code exchange, JWKS signature check) | **Not implemented** (returns `501`). Claim validation and identity resolution rules are implemented and tested |
| PostgreSQL adapter | **Not implemented.** The schema is in [`api/migrations`](api/migrations) and verified against PostgreSQL 16; the API still uses an in-memory store |
| Transactional email (Cloudflare Email Sending) | Message builders and sender implemented; not yet wired to registration |
| Web app and admin console | Sign-in, session guard, shell and theme switch. Feature pages are placeholders |
| Messaging, mail, meetings, billing, AI | Planned |

## Repository layout

```text
api/                Blood backend (modular monolith, Clean Architecture)
app/                End-user web app (React 19, Vite, Tailwind 4)
console/            Administration console
packages/design/    Shared UI core (ktask-design glass language), customize here
packages/client/    Typed API client shared by app and console
docs/               Product, architecture, security, ADRs and roadmap
scripts/verify.mjs  The gate that runs before every push
```

## Technology

- **Backend:** [Blood](https://github.com/anomalyco/blood) 0.0.22. Blood is pre-alpha and its crypto, TLS and JWT libraries are unaudited; the decision and its gates are recorded in [ADR-002](docs/18-decisions/README.md) and the [Phase 0 plan](docs/17-roadmap/implementation-roadmap.md).
- **Database:** PostgreSQL 16 with row-level security for tenancy.
- **Frontend:** React 19, TypeScript, Vite, Tailwind CSS 4, Motion. Fonts: Be Vietnam Pro.
- **Tooling:** npm workspaces, ESLint, Vitest, Husky.

## Security principles

- Identities are keyed by `(issuer, subject)`; accounts are never auto-merged by email.
- Organization membership is never granted from an email domain.
- The browser never holds provider tokens; the platform issues its own sessions.
- Passwords are hashed with Argon2id and never logged. Secrets live in environment variables, never in the repository or the frontend.
- Open redirects are rejected; OIDC state, nonce and PKCE verifier are single-use.

Details: [authentication threat model](docs/05-identity-and-access/authentication-threat-model.md).

## Getting started

Setup, running, testing and troubleshooting live in **[docs/development.md](docs/development.md)**.

## Quality gate

Husky runs `scripts/verify.mjs` before every `git push`: `blood check` and `blood test` for the API, then lint, typecheck, tests and production builds for `app` and `console`. A pre-commit hook blocks `.env` files and private keys.

## Contributing

Conventional commits (`feat`, `fix`, `docs`, `refactor`, `test`, `chore`). Read the [development standards](docs/16-development-standards/development-standards.md) first.

## License

No license has been chosen yet. All rights reserved until one is added.
