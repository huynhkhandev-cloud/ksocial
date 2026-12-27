# ADR-017: Hosted mail and calendar through an adopted engine

- **Status:** Proposed (owner approval needed)
- **Date:** 2026-12-27

## Context
The owner wants KSocial to replace Outlook and Exchange for the company. Earlier documents excluded hosted mailboxes. Hosting mail needs SMTP, IMAP or JMAP, spam defence, sender reputation, CalDAV and CardDAV. The backend language is pre-alpha ([ADR-002](adr-002-backend-language-and-database-feasibility.md)).

## Decision
Adopt an existing mail and collaboration server, with Stalwart as the leading candidate, and make KSocial its control plane (identity, domains, aliases, shared mailboxes, quotas, retention) and user interface (JMAP client). Do not write an MTA or IMAP server in Blood. The candidate must pass the evaluation in [hosted mail and calendar](../../20-replacement/hosted-mail-and-calendar.md) before this ADR is accepted; otherwise fall back to Postfix + Dovecot + Rspamd + a CalDAV server, or a managed provider.

## Alternatives
Build in Blood (years of work, unaudited crypto); Postfix stack (more parts, no JMAP); managed provider (data location and cost).

## Advantages
Months instead of years; protocols already interoperable with Apple, Android and Thunderbird; sender-authentication features built in.

## Disadvantages
Dependence on an external project and its licence; tenant isolation and clustering unverified; Outlook desktop remains a degraded client.

## Consequences
Phase 5 in the roadmap grows from "external mailbox integration" to "hosted mail"; deliverability becomes an operational responsibility with 24x7 expectations; migration tooling is required.

## References
[Parity matrix](../../20-replacement/parity-matrix.md), [research log](../../20-replacement/research-log.md)
