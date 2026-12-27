# Blood Language Assessment

Sources (all fetched 2026-12-27): `github.com/anomalyco/blood` (README, `.github/SECURITY.md`, GitHub API metadata, repository tree at branch `dev`), `blood-lang.org` (homepage URL only; not otherwise reviewed).

## 1. Facts (Verified)

| Item | Finding |
|---|---|
| Maturity | "Early pre-alpha… will change a lot, with no backward compatibility before 1.0." Latest releases v0.0.23–v0.0.25 (2026-12-25 → 12-27). Repo created 2026-12-12. MIT license. |
| Production warning | README: "Do not use them in production" (ownership checker has known gaps; crypto/TLS unaudited). |
| Targets | Native + WebAssembly. macOS 15+ arm64, Linux x86-64/arm64; Windows experimental. |
| Memory model | Compile-time ownership, no GC. Known gaps documented. |
| Concurrency | Structured concurrency (`race`, scopes, timeouts). |
| Testing | Built-in `test`, property-based tests, service substitution via `needs`/`provide`. |
| HTTP | `pkg/http` with `@derive(http.Api)` router/client generation; WebSocket server (`pkg/http/websocket.blood`) and client (`pkg/http/client/ws_client.blood`) exist. |
| Databases | `pkg/sql`, `pkg/bsqlite`, `pkg/pg` (PostgreSQL), `pkg/redis`, `pkg/kv`. **No MongoDB/BSON package found.** |
| Crypto | `std/crypto`: argon2, scrypt, pbkdf2, hmac, AES-GCM, ChaCha20-Poly1305. `pkg/jwt`. All "unaudited". |
| Observability | `pkg/otel`, `pkg/metrics`, `pkg/log`. |
| Misc | `pkg/ratelimit`, `pkg/schedule`, `pkg/mcp`, `pkg/grpc`, `pkg/quic`. |
| Not found | MongoDB driver, OAuth2/OIDC client, JWKS handling, SMTP/IMAP, WebRTC, SCIM, WebAuthn. |
| TLS guidance | Official guidance: terminate TLS in a reverse proxy (Caddy, nginx, HAProxy, Cloudflare) or link an audited native library. |

Absence claims come from a path search of the repository tree, not a source audit. They are **Inferred** until the team inspects package contents.

## 2. Requirement fit

| Requirement | Fit | Note |
|---|---|---|
| HTTP REST ("Minimal API") | Plausible | `http` package. |
| WebSocket realtime | Plausible | Exists; load behaviour unknown. |
| MongoDB | **Blocked** (no longer required) | No driver; dropped by ADR-002. |
| PostgreSQL | Available (`pkg/pg`, `pkg/sql`) | SCRAM-SHA-256, transactions/savepoints, JSONB/UUID/timestamptz, COPY, LISTEN/NOTIFY, pooling, migrations. IPv4-only dial; TLS is Blood's unaudited TLS 1.3. Maturity under load unverified. |
| Argon2id passwords | Available but unaudited | `std.crypto.argon2` — parameters/variant unverified. |
| ID Token (RS256) + JWKS validation | Partial | `pkg/jwt` exists; JWKS fetch, key rotation, claim policy must be built on unaudited code. |
| OIDC/OAuth client | Must build | Spec-heavy; high bug risk. |
| WebRTC | Not in backend | Use external SFU/media server regardless of language. |
| Email (SMTP/IMAP) | Must build or use HTTP provider | |
| Production readiness | **No** | Vendor says do not use in production. |

## 3. Decision (ADR-002, 2026-12-27)

The product owner chose **option B: Blood + PostgreSQL**. Residual risks R1–R5 (unaudited crypto/JWT/TLS, missing OIDC/SMTP/SCIM libraries, pre-1.0 breakage, ecosystem size, dropped MongoDB constraint) remain open. Options considered:

- **A. Blood + MongoDB, build the missing pieces.** Highest cost and risk; identity on unaudited crypto/JWT. Not recommended for security-critical identity.
- **B. Blood + PostgreSQL (`pkg/pg`) — SELECTED.** Removes driver gap; changes the "MongoDB required" constraint. Crypto/JWT risk remains.
- **C. Hybrid: security-critical Identity service on an audited, mature stack; remaining modules in Blood.** Violates "backend is Blood" for one module; contains risk.
- **D. Mature mainstream backend (e.g. TypeScript/Node, Go, or .NET) with MongoDB; Blood deferred until 1.0.** Violates language constraint; lowest delivery risk.
- **E. Delay backend start; prototype in Blood for non-critical modules to evaluate.**

The architecture is port-based (ports/adapters), with Blood-specific guidance only where verified. The directory tree in [backend-architecture](backend-architecture.md) is a proposal that does not depend on unverified Blood features.
