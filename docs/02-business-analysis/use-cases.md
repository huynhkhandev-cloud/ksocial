# Use Cases and Business Rules

Status: **Proposed.** Identity use cases are detailed; other domains are summarized and marked Partial. Actor terms are in the [glossary](../00-overview/product-vision-and-glossary.md). Requirement IDs link to [requirements](../03-product-requirements/requirements-and-traceability.md).

## Actors
Individual user · Organization member · Organization admin/owner · Invited guest · Platform admin (console) · External IdP (Google, KAuth, org IdP) · SePay · AI provider.

## Identity use cases

| ID | Use case | Actor | Main flow | Alternate / error flows | Reqs |
|---|---|---|---|---|---|
| UC-AUTH-001 | Register with email and password | Visitor | Submit email, password → neutral "check your email" → open verification link → account active | Email exists: same neutral response, notification sent to the owner; weak/breached password: 400 | AUTH-FR-001…005 |
| UC-AUTH-002 | Sign in with password | User | Submit credentials → session | Wrong credentials: generic error; throttled: 423/429; org requires SSO: redirect to SSO | AUTH-FR-006…009 |
| UC-AUTH-003 | Sign in with Google | Visitor/User | Start → Google → callback → session | Email matches existing account: conflict page, no merge; `email_verified=false`: cannot create account | AUTH-GOOGLE-* |
| UC-AUTH-004 | Sign in with KAuth | Visitor/User | Start → KAuth → callback → session | KAuth outage: show other methods; unknown `kid`: one JWKS refresh | AUTH-KAUTH-* |
| UC-AUTH-005 | Sign in with organization SSO | Member | Enter email → discover → org IdP → callback → session scoped to org policy | IdP disabled; user not a member and JIT off: no membership, neutral message | AUTH-SSO-* |
| UC-AUTH-006 | Link a provider | Signed-in user | Security page → step-up → provider auth → linked | Identity linked elsewhere: 409; no recent auth: re-auth | AUTH-LINK-* |
| UC-AUTH-007 | Unlink a provider | Signed-in user | Step-up → confirm → unlinked, notification | Last method or org-required: rejected | AUTH-LINK-007 |
| UC-AUTH-008 | Recover password | User | Request → email token → set new password → other sessions revoked | Expired/used token | AUTH-FR-004, 005, 008 |
| UC-AUTH-009 | Manage sessions | User | List → revoke one/all others | Refresh reuse detected: family revoked, notification | AUTH-SESSION-003 |
| UC-AUTH-010 | Resolve account conflict | User / Platform admin | User signs into the owning account and links; otherwise dual-approved support workflow | Never auto-merge | AUTH-LINK-005 |

## Organization and platform use cases
| ID | Use case | Actor | Summary |
|---|---|---|---|
| UC-ORG-001 | Create organization | User | Creator becomes owner; tenant provisioned; default plan assigned |
| UC-ORG-002 | Invite member | Admin | Invitation with role and expiry; acceptance requires authentication and email control |
| UC-ORG-003 | Configure organization SSO | Admin with `org:manage_sso` | Provide issuer/client; test; activate; set policy (see [organization-sso](../05-identity-and-access/organization-sso.md)) |
| UC-ORG-004 | Verify domain | Admin | DNS TXT challenge; grants login discovery only, never membership |
| UC-ORG-005 | Switch organization | Member | Change active tenant context after membership check |
| UC-ADM-001 | Enable/disable global provider | Platform admin | Audited; disabling revokes sessions created through it if chosen |
| UC-ADM-002 | Review security events | Platform admin | Read-only, permissioned, audited; no access to credentials or provider tokens |
| UC-ADM-003 | Manage plans and feature flags | Platform admin | Versioned plan changes apply at next renewal unless stated |

## Other domains (Partial)
| ID | Use case | Notes |
|---|---|---|
| UC-MSG-001 | Send/edit/delete message, react | Membership checked on every publish; see [realtime](../12-realtime/realtime-architecture.md) |
| UC-MSG-002 | Read receipts, typing, presence | Ephemeral except `last_read_seq` |
| UC-MEET-001 | Schedule and join meeting | Short-lived meeting token minted after authorization |
| UC-MAIL-001 | Connect external mailbox | Separate consent from sign-in; revocable |
| UC-BILL-001 | Subscribe and pay via SePay | Webhook is the only proof of payment |
| UC-AI-001 | Ask assistant with organization knowledge | Retrieval uses the caller's permissions; quota checked before call |

## Business rules
| ID | Rule |
|---|---|
| BR-001 | Authentication never implies membership, role, entitlement or admin access. |
| BR-002 | Email domain match never creates membership. |
| BR-003 | An external identity belongs to exactly one internal user. |
| BR-004 | Every account keeps at least one usable sign-in method. |
| BR-005 | Tenant ids supplied by clients are verified against membership on every request. |
| BR-006 | Platform admins have no default access to tenant content or credentials. |
| BR-007 | A payment is paid only after a verified, deduplicated SePay event matches an invoice by code and amount. |
| BR-008 | An organization always retains at least one owner. |
| BR-009 | AI features never return content the caller cannot read through normal APIs. |
| BR-010 | Quotas are enforced before a metered action and reconciled afterwards. |

Open product decisions affecting these rules: upgrade/downgrade proration, JIT default, session lifetimes, retention, recording consent (see [validation report](../19-validation/documentation-validation-report.md)).
