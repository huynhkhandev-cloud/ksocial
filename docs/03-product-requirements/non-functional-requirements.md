# Non-Functional Requirements

Status: **Proposed; scale and SLA figures approved by the product owner on 2026-12-27** (recommendation accepted in chat). They are planning assumptions, not measurements: no traffic data exists and none has been load-tested. Each target is written to be testable.

## Scale tiers (approved planning assumptions)
| Tier | Registered users | Peak concurrent connections | Messages/day | Infrastructure |
|---|---|---|---|---|
| Pilot (0–6 months) | 2,000 | 300 | 50,000 | 1 API, 1 PostgreSQL, 1 Redis-compatible store |
| Launch | 20,000 | 3,000 | 1,000,000 | 2 API instances, PostgreSQL primary + replica, separate worker |
| Growth | 200,000 | 30,000 | 10,000,000 | Separate realtime gateway, multiple instances |
Concurrency is assumed at 10–15% of registered users (chat apps stay open). Growth is a design ceiling, not a delivery target. Moving between tiers must need only more instances and splitting the realtime gateway, with no schema or module rewrite. Review the tiers when real usage data exists.

## Availability and recovery by tier
| Tier | Availability (monthly) | Approx. downtime/month | RPO | RTO |
|---|---|---|---|---|
| Pilot | 99.0% | ~7 h | ≤ 15 min | ≤ 8 h |
| Launch | 99.5% | ~3.6 h | ≤ 15 min | ≤ 4 h |
| Enterprise (contractual, later) | 99.9% | ~43 min | ≤ 5 min | ≤ 1 h; requires automatic DB failover and multi-instance everything |
99.9% is not promised to anyone until the HA design exists and has been drilled.

## Targets
| ID | Area | Requirement (starting value) | How verified |
|---|---|---|---|
| NFR-PERF-001 | API latency | p95 < 300 ms and p99 < 800 ms for non-AI REST calls at Launch-tier load | Load test |
| NFR-PERF-002 | Login | Password verify tuned to ~250–500 ms server time (Argon2id parameter benchmark); login endpoint p95 < 1 s | Benchmark in Phase 0/1 |
| NFR-PERF-003 | Realtime | Message fan-out p95 < 500 ms within one region | Gateway load test |
| NFR-PERF-004 | Search | p95 < 500 ms for permission-filtered search | Load test |
| NFR-PERF-005 | Frontend | LCP < 2.5 s, INP < 200 ms, CLS < 0.1; JS ≤ 300 KB gzip for app pages | Lighthouse in CI |
| NFR-REL-001 | Availability | Per tier table above (Launch: 99.5% monthly), measured excluding announced maintenance | Monitoring |
| NFR-REL-002 | Recovery | RPO ≤ 15 min for Pilot and Launch; RTO ≤ 8 h (Pilot) / ≤ 4 h (Launch) for PostgreSQL | Restore drill each quarter |
| NFR-REL-003 | Degradation | Provider outage (Google, KAuth, SePay, AI) must not break other login or product paths | Fault-injection tests |
| NFR-REL-004 | Jobs | Outbox events delivered at least once; consumers idempotent; failed jobs go to dead-letter after N retries with alert | Integration tests |
| NFR-SEC-001 | Transport | HTTPS everywhere; HSTS; TLS terminated at a reverse proxy | Config scan |
| NFR-SEC-002 | Secrets | No secrets in repo/logs/API responses; rotation procedure documented | Secret scanning, log scan test (T-SEC-001) |
| NFR-SEC-003 | Dependencies | No known critical vulnerabilities at release; Blood compiler version pinned | CI scan |
| NFR-SEC-004 | Auth abuse | Rate limits on login, register, reset, discover, callbacks | Negative tests |
| NFR-SEC-005 | Audit | Security-relevant actions logged, append-only, retained per policy | Tests + review |
| NFR-PRIV-001 | Privacy | Data inventory, export and deletion path for personal data before launch; legal review pending | Legal sign-off |
| NFR-MNT-001 | Modularity | Dependency-rule violations fail CI | Architecture tests |
| NFR-MNT-002 | Quality | ≥ 80% coverage on domain and application layers; identity higher | Coverage gate |
| NFR-OBS-001 | Observability | Structured logs with correlation id; RED metrics per endpoint; traces across API → DB → providers (OpenTelemetry) | Dashboards exist before launch |
| NFR-A11Y-001 | Accessibility | WCAG 2.2 AA for auth and account pages | Automated + manual checks |
| NFR-I18N-001 | Localization | Vietnamese and English UI; UTC storage | Review |
| NFR-CAP-001 | Storage growth | Capacity review when DB or object storage passes 70% of provisioned size | Alerts |

## Blood capacity gates (to be run in the Phase 0 spike)
Blood has no published performance data, so the targets above are accepted only if these gates pass on a single production-like instance:
| ID | Gate | Pass criterion |
|---|---|---|
| NFR-GATE-001 | WebSocket capacity | Holds ≥ 6,000 concurrent connections (2× the Launch tier) with p95 message fan-out < 500 ms |
| NFR-GATE-002 | API throughput | Sustains 200 requests/s mixed read/write including PostgreSQL queries via `pkg/pg`, p95 < 300 ms |
| NFR-GATE-003 | Password hashing | Argon2id verify completes in 250–500 ms and does not block unrelated requests |
If a gate fails: either lower the per-instance target and add instances (update the tier table), or reopen ADR-002. Record results in the spike report.

## Notes
- Availability above 99.5% needs multi-instance deployment and a PostgreSQL failover design; not in scope of Launch.
- Everything here is a planning assumption until measured.
