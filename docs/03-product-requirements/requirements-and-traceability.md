# Requirements, Permissions and Traceability

Status: identity requirements are specified in detail in `05-identity-and-access/`; other domains are listed at feature level only (**Partial**). IDs are stable and never reused.

## Requirement index
| ID | Requirement | Spec |
|---|---|---|
| AUTH-FR-001…010 | Email/password registration, hashing, tokens, throttling | [credential-management](../05-identity-and-access/credential-management.md) |
| AUTH-OIDC-001…010 | OIDC validation rules | [identity-architecture](../05-identity-and-access/identity-architecture.md) |
| AUTH-GOOGLE-001…007 | Google sign-in | [google-integration](../05-identity-and-access/google-integration.md) |
| AUTH-KAUTH-001…006 | KAuth sign-in | [kauth-integration](../05-identity-and-access/kauth-integration.md) |
| AUTH-ID-001…007 | Unified identity | [unified-identity-model](../05-identity-and-access/unified-identity-model.md) |
| AUTH-LINK-001…008 | Account linking | [account-linking](../05-identity-and-access/account-linking.md) |
| AUTH-SESSION-001…007 | Sessions | [session-management](../05-identity-and-access/session-management.md) |
| AUTH-SSO-001…007 | Organization SSO | [organization-sso](../05-identity-and-access/organization-sso.md) |
| ORG-FR-001 | Tenant ids never trusted from client | [multi-tenancy](../04-architecture/multi-tenancy.md) |
| MSG-FR-001…003, MEETING-FR-001…003 | Messaging, meetings | [realtime](../12-realtime/realtime-architecture.md) |
| BILLING-FR-001…006 | Payments/subscriptions | [integrations](../11-integrations/integration-architecture.md) |
| AI-FR-001… | AI platform | [integrations](../11-integrations/integration-architecture.md) |
| UC-*, BR-001…010 | Use cases and business rules | [use-cases](../02-business-analysis/use-cases.md) |
| NFR-PERF/REL/SEC/PRIV/MNT/OBS/A11Y/I18N/CAP-* | Non-functional targets (starting values) | [non-functional-requirements](non-functional-requirements.md) |
| EMAIL-FR-*, ADMIN-FR-*, USER-FR-* | Reserved; not yet specified | — |

## Permissions matrix (initial, Proposed)
| Capability | Member | Org admin | Org owner | Platform admin |
|---|---|---|---|---|
| Use messaging/meetings | ✔ | ✔ | ✔ | ✖ (no tenant data by default) |
| Manage members/invitations | ✖ | ✔ | ✔ | ✖ |
| Configure org SSO (`org:manage_sso`) | ✖ | if granted | ✔ | ✖ |
| Billing/subscription | ✖ | if granted | ✔ | view via console, audited |
| Global providers, feature flags, plans | ✖ | ✖ | ✖ | ✔ (explicit permission, audited) |
| View user credentials / provider tokens | ✖ | ✖ | ✖ | **never** |
Roles are data, enforced server-side; deny by default.

## Traceability (identity chain)
| Business objective | Requirements | Method / Provider | Module → Table | API | Frontend | Tests |
|---|---|---|---|---|---|---|
| Users can sign in securely | AUTH-FR-*, AUTH-SESSION-* | Password | identity → users, user_credentials, sessions (PostgreSQL) | #1–7 | features/auth | T-AUTH-001…004 |
| Social/central login | AUTH-OIDC-*, AUTH-GOOGLE-*, AUTH-KAUTH-* | Google, KAuth | identity → external_identities, authentication_transactions | #8, 10, 11 | features/auth | T-OIDC-001…009 |
| One account, many methods | AUTH-ID-*, AUTH-LINK-* | All | identity → external_identities, account_linking_requests | #14–17 | features/account-security | T-ID-*, T-LINK-* |
| Enterprise SSO | AUTH-SSO-* | Org OIDC | organizations → organization_identity_providers | #9, 12, 13 | features/organizations | T-SSO-* |
| Tenant safety | ORG-FR-001 | — | organizations → memberships | all | route guards | T-AZ-* |
Full chain per row continues to: implementation task (**not yet created**; to be derived in Phase 1 planning).
