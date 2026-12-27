# Repository Assessment

Assessment date: 2026-12-27. Method: direct inspection of the working tree at `ksocial-app/`.

Classification legend: **Verified** (confirmed from source/official docs), **Inferred**, **Proposed**, **Unresolved**.

## 1. Summary

| Area | Finding | Class |
|---|---|---|
| Git history | Branch `main` has **no commits**. `app/` and `console/` are untracked. | Verified |
| `/docs` | Empty before this work. No prior documentation to preserve. | Verified |
| `/api` | **Does not exist.** No backend code, no Blood project, no database models, no endpoints. | Verified |
| `/app` | Unmodified Vite + React 19 + TypeScript scaffold (counter demo). No routes, auth, state, API client, or tests. | Verified |
| `/console` | Same scaffold as `/app`; `src/` is byte-identical to `app/src/` (`diff -r` clean). | Verified |
| CI/CD, Docker, infra, env config | None present. | Verified |
| Tests | None present in any application. | Verified |
| Authentication / identity / tenancy | Nothing implemented. Everything in this docs set is **Proposed**. | Verified |

Conclusion: this is a greenfield project. No existing functionality was found, so none is documented as implemented. Every capability described in `/docs` is target-state.

## 2. Evidence

### 2.1 `/app`
- `package.json`: name `app`, React `^19.3.1`, Vite `^8.4.5`, TypeScript `~6.0.3`, ESLint 10, React Compiler via `babel-plugin-react-compiler` and `@rolldown/plugin-babel`.
- `src/`: `main.tsx`, `App.tsx` (122 lines, Vite demo with a click counter), CSS, template assets.
- Scripts: `dev`, `build` (`tsc -b && vite build`), `lint`, `preview`. No `test` script.
- Runtime dependencies: only `react`, `react-dom`. No router, data-fetching, state, form, or UI library.

### 2.2 `/console`
- Same dependency set, except lint is `oxlint` and TypeScript is `~7.1.2` (differs from `/app`'s `~6.0.3`).
- Inconsistency between the two apps (linter, TypeScript major) is recorded in the gap analysis (GAP-004).

### 2.3 `/api`
- Directory absent. The required language (Blood) and database (PostgreSQL, per ADR-002) cannot be validated against code.

## 3. Unknowns requiring stakeholder input

1. Formal acceptance of ADR-002 residual risks (Blood pre-alpha, unaudited crypto) — see [Blood assessment](../06-backend/blood-language-assessment.md).
2. Target deployment environment and hosting budget.
3. Whether a K-SSO (KAuth) application/client already exists for this product and which workspace owns it.
4. Whether SePay merchant/bank account is already provisioned.
5. Target scale numbers (users, concurrent connections) — none provided; NFRs use placeholders marked *Unresolved*.
