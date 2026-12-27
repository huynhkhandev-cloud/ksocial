# Account Linking & Provider Management

Status: **Proposed**.

## Flow (`purpose=link`)
```mermaid
sequenceDiagram
  participant U as Signed-in user (/app Security)
  participant A as API
  participant P as Provider
  U->>A: POST /v1/me/identities/{provider}/link/start (requires recent auth)
  A->>A: step-up check (auth_time within 10 min or re-auth)
  A->>A: create tx {purpose=link, userId, state, nonce, verifier}
  A-->>U: authorization URL
  U->>P: authenticate (fresh login, prompt=login where supported)
  P-->>U: callback
  U->>A: callback
  A->>A: consume tx; validate ID token; session.userId must == tx.userId
  A->>A: lookup (iss, sub)
  alt already linked to other user
    A-->>U: 409 identity_already_linked (audit; no details of other account)
  else free
    A->>A: insert ExternalIdentity (unique iss+sub); audit
    A-->>U: updated provider list
  end
```

## Rules
- AUTH-LINK-001 Linking requires an authenticated session **and** completing a fresh authentication with the new provider (proof of both).
- AUTH-LINK-002 Step-up: sensitive actions (link, unlink, change password/email, create MFA, revoke all sessions) require authentication within the last 10 minutes (`authTime`), else re-auth.
- AUTH-LINK-003 The callback's session user must equal the transaction's `userId` (prevents cross-account callback injection).
- AUTH-LINK-004 Matching email never triggers automatic linking or merging.
- AUTH-LINK-005 If the identity belongs to another user: 409, audit event, no disclosure. Recovery: user signs in to the owning account and unlinks, or contacts support (requires verified proof of control of both; handled by platform admin with dual approval and audit). No automatic data merge, ever.
- AUTH-LINK-006 Link transactions are single-use, expire in ≤ 10 min, and are bound to the initiating session.
- AUTH-LINK-007 Unlink: reject if it would leave zero usable methods ("usable" = verified password credential, or a linked provider that is active and not policy-disabled). Reject if an org policy requires that provider for a membership of this user. Revoke sessions that were created with the unlinked provider if requested by policy.
- AUTH-LINK-008 Every link/unlink/conflict emits `AuthenticationAuditEvent` and a security notification email to the primary address.

## UI separation
Security page sections: *Sign-in methods* (password, Google, KAuth), *Organization-required SSO* (read-only, managed by org), *Sessions*, *Recent security activity*. Mail/calendar/file integrations live under **Connected apps**, a different section, with different OAuth scopes and consent ([integration-architecture](../11-integrations/integration-architecture.md)).

## Error codes
`identity_already_linked`, `recent_auth_required`, `last_auth_method`, `provider_required_by_org`, `link_transaction_invalid`, `provider_disabled`.
