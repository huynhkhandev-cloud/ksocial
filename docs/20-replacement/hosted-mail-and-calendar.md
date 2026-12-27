# Hosted Mail, Calendar and Contacts

Status: **Proposed.** Replaces the earlier statement that hosted mailboxes are out of scope ([integration architecture](../11-integrations/integration-architecture.md)). Decision record: [ADR-017](../18-decisions/adr/adr-017-hosted-mail-and-calendar-engine.md).

## 1. What "hosted" means
KSocial would receive mail for the company's domains (MX), store it, let users read and send it, and protect the domain's sending reputation. That is a different job from the current Cloudflare integration, which only sends transactional mail from the platform ([integration architecture](../11-integrations/integration-architecture.md)). Both coexist: platform notifications keep using Cloudflare Email Sending; user mail uses the mail engine.

## 2. Build or adopt
Writing an MTA, IMAP/JMAP server and spam stack is multi-year work and the backend language is pre-alpha ([ADR-002](../18-decisions/adr/adr-002-backend-language-and-database-feasibility.md)). **Recommendation: adopt a mature mail and collaboration server and put KSocial in front of it as the control plane and user interface.**

| Option | Strengths | Weaknesses | Verdict |
|---|---|---|---|
| Stalwart (Rust) | One server for SMTP, IMAP, JMAP, POP3, CalDAV, CardDAV, WebDAV, ManageSieve; built-in SPF, DKIM, DMARC, ARC, DANE, MTA-STS, TLS reporting; spam and phishing filter; web admin ([project](https://stalw.art/), [repository](https://github.com/stalwartlabs/stalwart)) | Younger than Postfix and Dovecot; JMAP calendar and contacts status and license terms must be confirmed; Exchange protocol support is documented as disabled until an administrator enables it | **Recommended candidate**, subject to the evaluation below |
| Postfix + Dovecot + Rspamd + SOGo or Radicale | Decades of production use | Four to five systems to integrate and operate; no JMAP; calendar and contacts need separate servers | Fallback |
| Managed mail provider | No mail operations | Data location, cost per user, lock-in; may conflict with the "replace Microsoft" goal | Decision for the owner |

**Evaluation before commitment (add to Phase 0):** run Stalwart with 3 test domains; verify JMAP mail, calendar, contacts feature completeness; confirm license; test multi-tenant domain provisioning through its management API; test backup and restore; load test with the company's real mailbox sizes. Result recorded in ADR-017.

## 3. Architecture
```text
Internet SMTP (25) <-> Mail engine <-> Mail storage (engine-managed)
                         ^  JMAP / IMAP / CalDAV / CardDAV
KSocial API  --- management API (provision domains, users, aliases, quotas, rules) --->
KSocial web/mobile clients --- JMAP (via KSocial gateway: auth, tenant scoping) --->
```
- **KSocial owns identity and policy**: users, domains, aliases, shared mailboxes, quotas, retention. The engine is provisioned from it and is never the source of truth.
- **Authentication to the engine** uses short-lived delegated credentials issued by the KSocial gateway, never the user's password. Third-party mail clients (IMAP, CalDAV) use per-device app passwords or OAuth, revocable per session.
- **Multi-tenancy:** each organization's domains map to one engine tenant or principal group. Tenant isolation in the engine must be verified in the evaluation; if it is weak, run one engine instance per large tenant.
- The existing `mail` module (external mailbox sync, drafts, Cloudflare outbox) becomes the **external-account connector** only. It is not the hosted mailbox.

## 4. Protocols and standards
RFC numbers below are from author knowledge unless marked; confirm before implementation (see [research log](research-log.md)).

| Area | Standard | Use |
|---|---|---|
| Transport | SMTP RFC 5321; message format RFC 5322; MIME RFC 2045-2049 | Mail flow |
| Access | IMAP4rev2 RFC 9051; JMAP RFC 8620 and 8621; POP3 for legacy | Clients |
| Filtering | Sieve RFC 5228 | Rules, vacation |
| Calendar | iCalendar RFC 5545; CalDAV RFC 4791; iTIP RFC 5546; iMIP RFC 6047 | Events and invitations |
| Contacts | vCard RFC 6350; CardDAV RFC 6352 | Contacts |
| Sender authentication | SPF RFC 7208; DKIM RFC 6376; ARC RFC 8617; **DMARC RFC 9989** (May 2026, obsoletes RFC 7489; aggregate reporting RFC 9990) ([RFC 9989](https://www.rfc-editor.org/rfc/rfc9989.html)) | Deliverability and anti-spoofing |
| Transport security | MTA-STS RFC 8461; TLS-RPT RFC 8460; DANE for SMTP RFC 7672 | TLS enforcement |
| Bulk hygiene | One-click unsubscribe RFC 8058 | Newsletters sent by users |

## 5. DNS and deliverability (operations, not code)
For every company domain: MX; SPF; DKIM (rotating selectors, per-domain keys); DMARC starting at `p=none` with reports reviewed, then `quarantine`, then `reject`; MTA-STS and TLS-RPT; reverse DNS (PTR) for each sending IP matching the HELO name; dedicated sending IPs.

Mailbox providers enforce sender rules. Secondary sources report: Google and Yahoo require SPF, DKIM, DMARC, one-click unsubscribe and low spam-complaint rates (0.3% threshold) from February 2024; Microsoft began enforcing similar rules for senders of more than 5,000 messages a day to Outlook.com on 2025-05-05 with rejections such as `550 5.7.515` ([summary](https://powerdmarc.com/bulk-email-sender-requirements/)). These are vendor blogs and must be rechecked against each provider's own documentation. Practical plan: meet the strictest common baseline from day one.

New IPs have no reputation. Plan a **warm-up** of several weeks, start by migrating low-volume users, monitor bounces, and be ready to relay outbound mail through a reputable smart host if a new IP is blocked. Cloud providers often block outbound port 25 by default, so confirm that the hosting location permits it before choosing it (**Unverified**, depends on host).

## 6. Client compatibility: the hard part of "replacing Outlook"
Microsoft Outlook desktop expects Exchange. Secondary Microsoft Q&A sources report that IMAP and POP accounts in Outlook sync mail only; calendar and contacts for those accounts stay local and do not sync back; the new Outlook does not support COM add-ins, so the CalDAV Synchronizer plugin works only in classic Outlook ([Microsoft Q&A](https://learn.microsoft.com/en-us/answers/a/2059193)). Consequences:

| Client | Mail | Calendar and contacts | Verdict |
|---|---|---|---|
| KSocial web client | JMAP | JMAP or CalDAV | Primary experience, full features |
| KSocial desktop (wrapped web) and mobile apps | JMAP | JMAP or CalDAV | Full features |
| Apple Mail, iOS Calendar and Contacts, Thunderbird, Android DAVx5 | IMAP | CalDAV, CardDAV | Supported |
| Classic Outlook desktop | IMAP works | Needs a third-party CalDAV plugin | Partial; discourage |
| New Outlook | IMAP | Limited | Not supported for calendar |
| Outlook on Exchange protocols | N/A | N/A | Only if the engine's Exchange-protocol support is enabled and verified; **Unverified** |

Owner decision: the company must standardise on KSocial clients. Keeping Outlook desktop as a front end is possible only for mail, and a degraded experience should be expected.

## 7. Calendar and scheduling
- Store events as iCalendar with recurrence and time zones; use the engine's CalDAV and JMAP calendar rather than duplicating storage. The `meetings` module's calendar tables become a view or are migrated.
- **Invitations between organizations** use iMIP (email carrying iTIP) so that invites to and from Outlook, Google and Apple calendars work. Test matrix required: create, update, cancel, RSVP, recurrence exceptions, time zone changes, with each of those clients.
- **Free/busy** across the company directory with permission levels (busy only, titles, full). Cross-organization free/busy is out of scope.
- **Rooms and equipment** are resource principals with booking rules (auto-accept, conflict policy, approvers).
- **Delegation and shared calendars** with explicit roles (viewer, editor, delegate who can send on behalf).
- **Meeting links:** creating an event with "online meeting" creates a KSocial meeting and inserts the join link into the invitation.

## 8. Shared mailboxes, aliases, groups
Shared mailbox = a mailbox with no password login and a member list with rights (read, send as, send on behalf). Distribution list = alias expanding to members, optionally restricted to internal senders. Both must be managed through KSocial and provisioned into the engine. Reference behaviour: Microsoft documents unlicensed shared mailboxes up to 50 GB and delegate access through the delegate's own mailbox ([Microsoft](https://learn.microsoft.com/microsoft-365/admin/email/about-shared-mailboxes)).

## 9. Requirements added
`REP-MAIL-*`, `REP-CAL-*`, `REP-CON-*` in the [parity matrix](parity-matrix.md). New non-functional targets (to be filled with the company's numbers): mail delivery latency, mailbox availability, maximum message size, per-user quota, spam false-positive rate. No figures are proposed here because none were supplied.

## 10. Risks
1. Sender reputation and blocklisting can stop outbound mail for days.
2. Mail engine maturity and tenant isolation unknown until evaluated.
3. Users attached to Outlook desktop and add-ins.
4. Operational burden: patching, monitoring, abuse handling, 24x7 availability for something the company depends on hourly.
