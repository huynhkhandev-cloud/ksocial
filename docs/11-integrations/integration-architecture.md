# Integration Architecture

Status: **Proposed.** Each integration is an adapter behind a port owned by one module. Credentials per integration, separate consent per integration.

## Principle: authentication ≠ service connection
| Concept | Example | Scopes | Where in UI |
|---|---|---|---|
| Sign-in provider | Google OIDC, KAuth | `openid email profile` only | Account Security → Sign-in methods |
| Connected service | Gmail, Google Calendar, Microsoft 365 | Provider-specific mail/calendar scopes, separate OAuth consent, tokens envelope-encrypted, revocable | Settings → Connected apps |
Signing in with Google never authorizes Gmail; linking KAuth never authorizes other KWork resources (AUTH-KAUTH-006).

## Email (INT-MAIL)
Distinguish: (1) internal messaging, (2) transactional email (**decision 2026-12-27: Cloudflare Email Service / Email Sending**, see below; SPF/DKIM/DMARC on our sending domain), (3) external mailbox integration (Gmail/Graph/IMAP sync), (4) hosted mailboxes — **in scope since 2026-12-27** (owner goal: replace Outlook and Exchange). Delivered by an adopted mail engine, not by this integration layer: see [hosted mail and calendar](../20-replacement/hosted-mail-and-calendar.md) and [ADR-017](../18-decisions/adr/adr-017-hosted-mail-and-calendar-engine.md).

### Transactional email via Cloudflare (Verified from developers.cloudflare.com/email-service, 2026-12-27)
- Email Sending is **Beta**. It can send through a Workers binding, a REST API or authenticated SMTP. The backend uses the REST API: `POST https://api.cloudflare.com/client/v4/accounts/{account_id}/email/sending/send` with `Authorization: Bearer <API_TOKEN>` and a JSON body (`to`, `from`, `subject`, `html`, `text`; optional `cc`, `bcc`, `replyTo`, `attachments`, `headers`). Messages are limited to 25 MiB including attachments.
- **Plan limit:** on the Workers Free plan it sends only to destination addresses verified in the Cloudflare account; sending to arbitrary users needs the Workers Paid plan. Real sign-up verification emails therefore require a paid plan.
- Email Routing (inbound) is a separate product and is not used for account email.
- Used for: email verification and password reset (AUTH-FR-001, AUTH-FR-004), security notifications (AUTH-LINK-008). Sent from the outbox worker with retries; failures never reveal whether an address exists.
- Config (server-side only): `CLOUDFLARE_ACCOUNT_ID`, `CLOUDFLARE_EMAIL_API_TOKEN`, `MAIL_FROM` (a sender on a domain verified in Cloudflare). Implemented as `api/src/mail/cloudflare.blood` (body builder, templates, send function, stub tests); not yet wired to registration because verification tokens and the PostgreSQL adapter do not exist yet.
- **Unresolved:** sender-domain onboarding steps, rate limits, and deliverability setup (SPF, DKIM, DMARC) were not reviewed.

## SePay payments (Verified from https://docs.sepay.vn/tich-hop-webhooks.html, 2026-12-27)
SePay forwards bank-transfer transactions via webhook. Payload fields: `id, gateway, transactionDate, accountNumber, subAccount, code, content, transferType (in|out), description, transferAmount, accumulated, referenceCode`. Webhook auth options: HMAC-SHA256, API Key (`Authorization: Apikey <key>`), OAuth 2.0, or none. Success = HTTP 200/201 **and** body `{"success": true}` (OAuth mode: status only, 201). Timeout 30 s (OAuth 8 s). Duplicates possible → dedupe on `id`. Auto-retry only on connection failure/timeout or, if enabled, non-2xx; max 7 retries at 1,1,2,3,5,8,13 min. Published sender IP list exists (allow-list as defense in depth, not authentication).

Requirements:
- BILLING-FR-001 Only a verified webhook (HMAC or API key checked in constant time) may mark a payment paid. Frontend redirects are never proof.
- BILLING-FR-002 Idempotency: unique constraint on SePay `id` (`billing.webhook_events`); processing is transactional with the invoice state change.
- BILLING-FR-003 Match transfer to invoice by payment `code`/content + amount; mismatches (under/over/unknown) go to a reconciliation queue, never silently accepted.
- BILLING-FR-004 Nightly reconciliation against SePay transaction API (**Unresolved**: API details not reviewed) to heal missed webhooks.
- BILLING-FR-005 Subscription state machine: `trialing → active → past_due → canceled|expired`; upgrade immediate with proration policy, downgrade at period end (**product decision needed**).
- BILLING-FR-006 Refunds are manual bank transfers recorded as audit entries (SePay is a notification service; refund capability **Unresolved**).
- Not verified: card payments, payment-gateway checkout flow, signature header name/format for HMAC — read SePay "Xác thực webhook" page before implementation.

## AI providers
Port `LlmProvider { complete, stream, embed, countTokens? }` with adapters for OpenAI-compatible HTTP APIs (only where the provider documents compatibility). Registry stores provider, model id, capabilities, context limit, price per input/output/cached token, status. Usage events: `{tenantId, userId, model, inputTokens, outputTokens, cachedTokens, costEstimate, requestId}` → metering → quotas (user/org/plan) enforced **before** call (reservation) and reconciled **after**. Retries with idempotent request ids; failover to secondary model on 5xx/timeouts only for compatible capability. RAG: retrieval is performed with the caller's permissions (search module permission filter); never index-then-filter-client-side. Provider keys server-side, encrypted. (AI-FR-001…)

## Storage & calendar
Object storage via port (S3-compatible); signed URLs; virus scan job. Calendar external sync via provider adapters with incremental sync tokens. Both **Unresolved** in detail.
