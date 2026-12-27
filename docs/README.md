# KSocial Documentation

Everything here is **target-state (Proposed)** unless a section is explicitly marked Verified. The repository now contains a Blood API, a React app and console (see the root README for what works); most documented capability is still unbuilt. For the goal of replacing Microsoft Teams and Outlook completely, start with the [replacement program](20-replacement/README.md).

> **Stack decision (ADR-002):** backend in Blood with PostgreSQL (MongoDB dropped because Blood has no driver). Blood is pre-alpha and self-declared not production-ready, and its crypto/TLS/JWT are unaudited; residual risks R1–R5 are in [ADR-002](18-decisions/adr/adr-002-backend-language-and-database-feasibility.md) and the [Blood assessment](06-backend/blood-language-assessment.md). Read both first.

## Map
| Area | Documents |
|---|---|
| Overview | [Vision & glossary](00-overview/product-vision-and-glossary.md) |
| Discovery | [Repository assessment](01-discovery/repository-assessment.md) · [Gap analysis](01-discovery/architecture-gap-analysis.md) · [Research references](01-discovery/research-references.md) |
| Business & requirements | [Use cases & business rules](02-business-analysis/use-cases.md) · [Requirements, permissions, traceability](03-product-requirements/requirements-and-traceability.md) · [Non-functional requirements](03-product-requirements/non-functional-requirements.md) |
| Architecture | [Overview](04-architecture/architecture-overview.md) · [Multi-tenancy](04-architecture/multi-tenancy.md) |
| Identity & access | [Architecture](05-identity-and-access/identity-architecture.md) · [Unified identity](05-identity-and-access/unified-identity-model.md) · [Account linking](05-identity-and-access/account-linking.md) · [Google](05-identity-and-access/google-integration.md) · [KAuth](05-identity-and-access/kauth-integration.md) · [Organization SSO](05-identity-and-access/organization-sso.md) · [Sessions](05-identity-and-access/session-management.md) · [Credentials](05-identity-and-access/credential-management.md) · [Data model](05-identity-and-access/identity-data-model.md) · [API](05-identity-and-access/authentication-api.md) · [Threat model](05-identity-and-access/authentication-threat-model.md) |
| Backend / Frontend / DB | [Blood assessment](06-backend/blood-language-assessment.md) · [Backend](06-backend/backend-architecture.md) · [Frontend](07-frontend/frontend-architecture.md) · [PostgreSQL](08-database/postgresql-architecture.md) |
| Integrations & realtime | [Integrations (SePay, AI, email)](11-integrations/integration-architecture.md) · [Realtime & meetings](12-realtime/realtime-architecture.md) |
| Testing, operations, standards | [Strategy](14-testing/testing-strategy.md) · [Authentication tests](14-testing/authentication-testing.md) · [DevOps & operations](15-devops/devops-and-operations.md) · [Development standards](16-development-standards/development-standards.md) |
| Roadmap & decisions | [Roadmap](17-roadmap/implementation-roadmap.md) · [ADRs](18-decisions/README.md) |
| Teams and Outlook replacement | [Program overview](20-replacement/README.md) · [Parity matrix](20-replacement/parity-matrix.md) · [Hosted mail & calendar](20-replacement/hosted-mail-and-calendar.md) · [Meetings & telephony](20-replacement/meetings-calling-and-telephony.md) · [Compliance & residency](20-replacement/compliance-and-data-residency.md) · [Documents](20-replacement/documents-and-office-editing.md) · [Migration](20-replacement/migration-and-cutover.md) · [Operations](20-replacement/deployment-and-operations.md) · [Research log](20-replacement/research-log.md) |
| Validation | [Validation & quality report](19-validation/documentation-validation-report.md) |

Deliberately not created (no content to justify them yet): per-feature specs for messaging/email/calendar/files, personas, a separate `/console` structure doc (covered in the frontend document), and `docs/development.md` (created when runnable code exists). See the quality report.
