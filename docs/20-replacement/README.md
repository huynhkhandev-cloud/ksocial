# Teams and Outlook Replacement Program

Status: **Proposed.** Added 2026-12-27 after the owner stated the goal: *KSocial must be able to replace Microsoft Teams and Outlook completely for the owner's company.* The earlier documents treated hosted mailboxes as out of scope and described meetings, calendar and mail only as integrations. That does not meet the goal. These documents close the gap.

## Honest scope statement
Replacing Teams and Outlook means operating a **mail and calendar platform** (mail transport, mailbox storage, spam defence, sender reputation, calendar scheduling, directory), a **real-time communications platform** (chat, meetings, optional telephony) and a **compliance platform** (retention, hold, eDiscovery, audit). The application code in this repository covers a small part of that. Most of the work is operating infrastructure and migrating people, and some capabilities are better adopted from mature open-source components than built in Blood (see [ADR-017](../18-decisions/adr/adr-017-hosted-mail-and-calendar-engine.md)).

## Documents
| Document | Purpose |
|---|---|
| [Parity matrix](parity-matrix.md) | Every Teams and Outlook/Exchange capability, its current documentation status, priority and delivery approach (build, adopt, integrate). Defines requirement IDs `REP-*` |
| [Hosted mail and calendar](hosted-mail-and-calendar.md) | Mail engine choice, protocols, DNS and deliverability, client compatibility, calendar scheduling, contacts, shared mailboxes |
| [Meetings, calling and telephony](meetings-calling-and-telephony.md) | SFU topology, recording, webinars, end-to-end encryption, SIP and PSTN, rooms |
| [Compliance and data residency](compliance-and-data-residency.md) | Retention, legal hold, eDiscovery, DLP, audit, Vietnamese legal context |
| [Documents and office editing](documents-and-office-editing.md) | File platform and co-editing (what Teams gets from SharePoint and OneDrive) |
| [Migration and cutover](migration-and-cutover.md) | Moving a company off Microsoft 365: identity, mail, calendar, chat, DNS, waves, rollback |
| [Deployment and operations](deployment-and-operations.md) | Self-hosted topology, high availability, backup, capacity unknowns |
| [Research log](research-log.md) | Sources consulted, what each verified, what is unverified |

## How to read the claims
Every external fact is tagged in the [research log](research-log.md): **Verified** (official documentation read this session), **Secondary** (vendor or law-firm summary) or **Unverified** (author knowledge, must be confirmed before relying). Nothing here has been implemented or load-tested.

## Decisions needed from the owner
1. Approve ADR-017: adopt an existing mail and calendar server instead of writing one in Blood.
2. Choose the hosting model: company-operated infrastructure in Vietnam (default assumed here), or a managed provider.
3. Decide whether telephony (PSTN calling) is in scope for the first release. Default: no, see [ADR-018](../18-decisions/adr/adr-018-telephony-scope.md).
4. Provide company numbers: users, mailboxes, mailbox sizes, meeting size, retention requirements. Capacity sections contain no invented figures because none were supplied.
