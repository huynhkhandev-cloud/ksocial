# Architecture Gap Analysis

Each gap: current state → problem → root cause → impact → recommendation → migration → priority.

## GAP-001 — Backend language maturity and missing libraries (resolved in part by ADR-002)
- **Current (Verified):** `/api` absent. Blood is the mandated language. Blood is declared "early pre-alpha… no backward compatibility before 1.0"; its cryptography and TLS are "unaudited. Do not use them in production" (Blood `README.md`, `.github/SECURITY.md`, checked 2026-12-27, release v0.0.25).
- **Problem:** No MongoDB driver exists in the Blood repository tree (searched 8,519 paths; no `mongo`/`bson` match) — the original MongoDB mandate was therefore dropped (ADR-002). No OAuth/OIDC client, no SMTP, no WebRTC package. Available: `pkg/http` (incl. WebSocket), `pkg/jwt`, `pkg/pg`, `pkg/redis`, `pkg/sql`, `pkg/otel`, `pkg/ratelimit`, `pkg/schedule`, `std.crypto` (argon2, scrypt, pbkdf2, hmac, AES-GCM, ChaCha20-Poly1305).
- **Root cause:** Language is days old (repo created 2026-12-12) and still pre-1.0.
- **Impact:** High. Identity code is security-critical and depends on unaudited crypto, JWT and TLS.
- **Decision (2026-12-27):** Blood retained; PostgreSQL replaces MongoDB (ADR-002). This removes the driver gap via `pkg/pg` (SCRAM-SHA-256, transactions, JSONB/UUID, COPY, LISTEN/NOTIFY). Still open: unaudited crypto/TLS/JWT, no OIDC client/SMTP/SCIM libraries, pre-1.0 breakage (risks R1–R5).
- **Migration:** Keep domain/application layers behind ports so infrastructure can change.
- **Priority:** P0 — a Blood spike (see roadmap Phase 0) must confirm viability before Phase 2.

## GAP-002 — No identity foundation
- Current: none. Recommendation: unified identity model ([unified-identity-model](../05-identity-and-access/unified-identity-model.md)). Priority P0.

## GAP-003 — No test, CI/CD, or environment baseline
- Current: no tests, pipelines, `.env.example`, or Docker. Recommendation: Phase 1 foundation ([roadmap](../17-roadmap/implementation-roadmap.md)). Priority P1.

## GAP-004 — `/app` and `/console` are duplicated, divergent scaffolds
- Current: identical `src/`; different linter (ESLint vs oxlint) and TypeScript major (6.x vs 7.x).
- Problem: duplicated responsibility with no shared code strategy; tooling drift.
- Recommendation: pick one linter/TS version for both; share design tokens and API client types via a workspace package only when real duplication appears (YAGNI). Priority P2.

## GAP-005 — Repository has no commits
- Impact: no history, no baseline for review. Recommendation: make initial commit before documentation PR. Priority P2.

## GAP-006 — Security-sensitive TypeScript tooling versions are unusually new
- `typescript ~7.1.2`, `eslint ^10`, `vite ^8` were resolved from the manifest only; compatibility with plugins (`babel-plugin-react-compiler`, `@rolldown/plugin-babel`) is **Unresolved** until `npm install && npm run build` is run. Not executed in this work (no source changes allowed).
