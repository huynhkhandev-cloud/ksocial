# Testing Strategy

Status: **Proposed.**

| Level | Scope | Notes |
|---|---|---|
| Domain unit | Pure entities/services | Fast, no I/O; property-based where valuable |
| Application | Use cases with in-memory ports/fakes | Authorization and tenant rules asserted here |
| Integration | Real DB, real Redis, fake external providers | Containerized; index/uniqueness/TTL behaviour |
| API contract | OpenAPI conformance, error contract | Generated clients used by frontends |
| Provider contract | Discovery/JWKS shape for Google, KAuth | Scheduled job; detects upstream drift |
| Architecture | Dependency rules (no cross-module DB access, domain purity) | Fails CI |
| Security | Negative auth tests ([authentication-testing](authentication-testing.md)), dependency/secret scans, SAST | Required for identity changes |
| Frontend | Component, feature, e2e (Playwright), a11y, visual at 320/768/1024/1440 | |
| Platform | Payment webhook idempotency, AI metering reconciliation, realtime load, backup restore drills | |

Coverage target 80% on domain+application (global rule); identity module expected higher. TDD for non-trivial logic. CI gates: lint, typecheck/compile, unit, integration, arch tests, secret scan.
