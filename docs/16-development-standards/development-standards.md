# Development Standards

Status: **Proposed.** Language-specific style for Blood must be taken from the compiler's own formatter and guide once the team has used them (Phase 0/1); nothing below invents Blood syntax or tools.

## Repository and branching
- Monorepo directories: `api/`, `app/`, `console/`, `docs/`. Make an initial commit of the current scaffolds before any feature work (GAP-005).
- Trunk-based with short-lived branches: `feat/<area>-<summary>`, `fix/…`, `docs/…`, `chore/…`. Rebase or squash-merge; main is always releasable.
- Commit messages: `<type>: <description>` with types feat, fix, refactor, docs, test, chore, perf, ci; body explains why.
- Pull requests: one concern per PR, linked requirement IDs, test plan, screenshots for UI, migration notes when schema changes. Security-sensitive PRs (auth, authorization, crypto, payments, tenant access) require a second reviewer who has read the relevant threat-model section.

## Code review checklist
Readable and well-named; functions small and files focused (aim ≤ 400 lines, hard limit 800); nesting ≤ 4 levels; errors handled explicitly; no secrets or debug output; tests for new behaviour; no cross-module data access; tenant filter present on tenant data; authorization enforced server-side; logging free of sensitive data. Severity: critical/high block merge.

## Architecture rules (enforced in CI)
1. Dependency direction: http → application → domain; infrastructure implements ports.
2. A module may import another module only through its public interface or events.
3. No business logic in HTTP handlers or in shared/kernel code.
4. No module reads or writes another module's tables.
5. Prefer immutable data and pure functions in the domain layer.

## Naming
| Item | Convention |
|---|---|
| Requirement IDs | `<AREA>-<TYPE>-NNN`, never reused |
| Use cases / rules / NFRs | `UC-…`, `BR-…`, `NFR-…` |
| API paths | plural nouns, kebab-case, versioned `/v1` |
| JSON fields | camelCase |
| Database | snake_case tables and columns, schema per module, `*_at` timestamps, `*_id` references |
| Events | `<module>.<entity>_<past_tense>.v<N>` |
| TypeScript | PascalCase components/types, camelCase values, `use` prefix for hooks, constants UPPER_SNAKE_CASE |
| Error codes | lowercase snake_case, stable, documented |

## API conventions
Resource-oriented REST; JSON; cursor pagination (`limit`, `cursor`); filtering and sorting via explicit query parameters; `Idempotency-Key` on non-idempotent creates that can be retried; `X-Correlation-Id` echoed; error envelope `{ "error": { code, message, correlationId, details } }`; no stack traces or internal ids of other tenants; OpenAPI is the contract and generates frontend types; breaking change = new major version.

## Database conventions
Migrations are versioned, reviewed, reversible where possible, and tested against a production-sized copy for locking behaviour; indexes created `concurrently` for large tables; no `select *` in repositories; every query runs inside a tenant-aware context for tenant tables ([multi-tenancy](../04-architecture/multi-tenancy.md)).

## Identity conventions
External identity key is always `(issuer, subject)`; email is never a key; never log or return tokens, secrets or hashes; validation of tokens only through the shared OIDC verifier; any new provider is configuration plus a claim mapper; new sensitive action must declare whether it needs step-up.

## Frontend conventions
Feature folders with an `index` public surface; server state through a query cache; URL as state for filters and tabs; no tokens in `localStorage`; no business logic in shared UI; accessible by default (labels, focus, keyboard); use design tokens, no hardcoded colors or spacing; animate transform/opacity only; same linter and TypeScript major in `/app` and `/console`.

## Testing standards
Arrange-Act-Assert; descriptive names; deterministic (no sleeps; inject clock and randomness); tests first for non-trivial logic; fix the implementation, not the test, unless the test is wrong; coverage gates per [testing-strategy](../14-testing/testing-strategy.md).

## Security hygiene
Secret scanning pre-commit and in CI; dependencies pinned and reviewed; Blood compiler version pinned per project; no `allow_ffi`-style escape hatches without a recorded justification; threat-model update required when adding an authentication path.

## Documentation standards
English, Markdown, one topic per file, relative links, status line at top (`Proposed`/`Implemented`), explicit **Verified / Inferred / Proposed / Unresolved** labels for claims, ADR for every significant decision, update docs in the same PR as behaviour changes. Technical run/setup instructions go in `docs/development.md` (not in `README.md`); that file is created when the first runnable code exists.
