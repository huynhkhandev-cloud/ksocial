# Teams and Outlook Parity Matrix

Legend. **Status** against the current docs: `D` documented, `P` partly documented, `M` missing. **Pri**: `P0` required for a company to stop using the Microsoft product, `P1` required within the first year, `P2` nice to have. **How**: `B` build in KSocial, `A` adopt an open-source component behind a KSocial adapter, `I` integrate an external service.

Feature lists are derived from Microsoft's public service descriptions ([Teams](https://learn.microsoft.com/office365/servicedescriptions/teams-service-description), [Exchange Online](https://learn.microsoft.com/office365/servicedescriptions/exchange-online-service-description/exchange-online-service-description)), which note that availability depends on license tier. Items are capability categories, not a promise of identical behaviour.

## A. Teams replacement

| ID | Capability | Status | Pri | How | Notes |
|---|---|---|---|---|---|
| REP-CHAT-001 | 1:1 and group chat with history | D | P0 | B | Messaging module; monotonic `seq`, dedupe |
| REP-CHAT-002 | Teams with standard channels | P | P0 | B | Channels exist; team and channel hierarchy and ownership need spec |
| REP-CHAT-003 | Private and shared (cross-org) channels | M | P1 | B | Shared channels need cross-tenant trust model |
| REP-CHAT-004 | Threads, mentions, reactions, edit, delete | D | P0 | B | Reactions, edit, delete covered; threads and mentions need spec |
| REP-CHAT-005 | Rich text, code, link previews, emoji, GIF | M | P1 | B | Message content schema, sanitization rules |
| REP-CHAT-006 | File sharing inside conversations | P | P0 | B | See [documents](documents-and-office-editing.md) |
| REP-CHAT-007 | Presence, typing, read receipts | D | P0 | B | |
| REP-CHAT-008 | Notifications: desktop, mobile push, email digest | P | P0 | B+I | Push needs APNs and FCM; not documented |
| REP-CHAT-009 | Search across messages, files, people | D | P0 | B | Permission-filtered (BR-009) |
| REP-CHAT-010 | Pinned, saved, bookmarked messages | M | P2 | B | |
| REP-CHAT-011 | Guest and external access, federation | M | P1 | B | Guest accounts under org policy; federation with other providers is out of scope until needed |
| REP-CHAT-012 | Bots, incoming/outgoing webhooks, app platform | M | P1 | B | Needed to replace Teams apps and workflows |
| REP-CHAT-013 | Workflow automation (Power Automate equivalent) | M | P2 | B | Start with webhooks and a small rule engine |
| REP-CHAT-014 | Tabs and embedded apps | M | P2 | B | |
| REP-MEET-001 | Scheduled and instant meetings, recurrence, invites | P | P0 | B | Calendar link missing, see [hosted calendar](hosted-mail-and-calendar.md) |
| REP-MEET-002 | Audio, video, screen sharing, lobby, roles | P | P0 | A | SFU, see [meetings](meetings-calling-and-telephony.md) |
| REP-MEET-003 | In-meeting chat, hand raise, reactions, polls | M | P1 | B | |
| REP-MEET-004 | Recording and playback | M | P0 | A | Egress service, storage, consent banner, retention |
| REP-MEET-005 | Live captions and transcripts | M | P1 | I | Speech-to-text provider; Vietnamese quality must be tested |
| REP-MEET-006 | Breakout rooms | M | P1 | B | |
| REP-MEET-007 | Whiteboard | M | P2 | A | |
| REP-MEET-008 | Webinars and large events with attendee roles | M | P1 | A | Microsoft caps vary by plan (one plan lists 300) |
| REP-MEET-009 | End-to-end encrypted meetings | M | P2 | A | SFrame RFC 9605 with MLS key management |
| REP-MEET-010 | Meeting rooms and room devices | M | P2 | A | Browser kiosk mode first; certified hardware later |
| REP-CALL-001 | PSTN calling, numbers, voicemail, queues, auto attendants | M | P1 | I | Separate service and licensing, see [ADR-018](../18-decisions/adr/adr-018-telephony-scope.md) |
| REP-CLIENT-001 | Web client | P | P0 | B | `/app` is a scaffold with sign-in only |
| REP-CLIENT-002 | Desktop client | M | P1 | B | Wrap the web client; notifications and auto-start |
| REP-CLIENT-003 | iOS and Android clients | M | P0 | B | Employees need mobile. Native push, background sync |
| REP-ADM-001 | Admin policies: messaging, meetings, recording, apps | P | P0 | B | Console exists as a scaffold |
| REP-ADM-002 | Usage reports and call quality dashboards | M | P1 | B | |

## B. Outlook and Exchange replacement

| ID | Capability | Status | Pri | How | Notes |
|---|---|---|---|---|---|
| REP-MAIL-001 | Hosted mailboxes on company domains (send, receive, store) | M | P0 | A | Previously out of scope. See [ADR-017](../18-decisions/adr/adr-017-hosted-mail-and-calendar-engine.md) |
| REP-MAIL-002 | Web mail client: folders, conversations, search, labels, flags | M | P0 | B | JMAP-based UI |
| REP-MAIL-003 | Compose: rich text, attachments, signatures, drafts, undo send, scheduled send | M | P0 | B | |
| REP-MAIL-004 | Server-side rules and filters | M | P0 | A | Sieve (RFC 5228) via the mail engine |
| REP-MAIL-005 | Out-of-office auto reply | M | P0 | A | Sieve vacation or JMAP |
| REP-MAIL-006 | Aliases, distribution lists, mail groups | M | P0 | A+B | Directory managed by KSocial, provisioned into the engine |
| REP-MAIL-007 | Shared mailboxes and delegation | M | P0 | A+B | Microsoft: unlicensed shared mailbox up to 50 GB; delegate access via own mailbox |
| REP-MAIL-008 | Spam, phishing and malware filtering, quarantine | M | P0 | A | |
| REP-MAIL-009 | Outbound sender authentication and reputation | M | P0 | A+ops | SPF, DKIM, DMARC, rDNS; see deliverability section |
| REP-MAIL-010 | Message-level encryption (S/MIME) | M | P2 | A | |
| REP-MAIL-011 | Archive mailbox and large mailbox support | M | P1 | A | |
| REP-MAIL-012 | Large attachment links | M | P1 | B | Via files module |
| REP-MAIL-013 | Mail flow rules (disclaimers, routing, blocking) | M | P1 | A+B | Equivalent of transport rules |
| REP-MAIL-014 | Message trace and quarantine admin | M | P0 | B | Admin must answer "where did this mail go" |
| REP-MAIL-015 | Mobile and third-party client access | M | P0 | A | IMAP and JMAP; see client compatibility |
| REP-CAL-001 | Personal calendar: events, recurrence, time zones, reminders | P | P0 | A+B | |
| REP-CAL-002 | Invitations and replies interoperable with other systems | M | P0 | A | iTIP and iMIP |
| REP-CAL-003 | Free/busy and scheduling assistant | M | P0 | A+B | |
| REP-CAL-004 | Rooms and equipment booking | M | P1 | B | |
| REP-CAL-005 | Shared and delegated calendars | M | P0 | A+B | |
| REP-CAL-006 | Meeting link auto-added to invites | M | P0 | B | Joins calendar to meetings module |
| REP-CON-001 | Personal contacts | M | P1 | A | CardDAV or JMAP |
| REP-CON-002 | Company directory (global address list) | M | P0 | B | From the organization directory |
| REP-TASK-001 | Tasks and to-do | M | P2 | B | |
| REP-ADDIN-001 | Add-in ecosystem | M | P2 | B | Not replaced; document the loss |
| REP-OFFLINE-001 | Offline mail and calendar | M | P1 | B | Web offline or native client |
| REP-ADM-010 | Quotas, retention defaults, connectors, domain management | M | P0 | B | DNS verification, DKIM key rotation |

## C. Compliance, identity and operations

| ID | Capability | Status | Pri | How |
|---|---|---|---|---|
| REP-CMP-001 | Retention policies across mail, chat, files | M | P0 | B+A |
| REP-CMP-002 | Legal hold | M | P0 | B+A |
| REP-CMP-003 | eDiscovery search and export | M | P0 | B |
| REP-CMP-004 | Data loss prevention rules | M | P1 | B |
| REP-CMP-005 | Audit log (append-only) | D | P0 | B |
| REP-CMP-006 | Data residency in Vietnam | M | P0 | ops |
| REP-ID-001 | Directory sync and SSO from existing IdP | P | P0 | B | Org OIDC exists; SCIM is Phase 8 |
| REP-MIG-001 | Mailbox, calendar and contact migration | M | P0 | B+A | See [migration](migration-and-cutover.md) |
| REP-MIG-002 | Chat and file history migration | M | P1 | B |
| REP-OPS-001 | High availability, backup and restore, disaster recovery | P | P0 | ops |

## D. Verdict
- **Teams side:** most chat capabilities are documented and partly built; meetings need an SFU and recording; mobile clients, bots and calling are the largest gaps.
- **Outlook side:** essentially absent. It needs a mail engine, a calendar engine, a directory, deliverability operations and migration. This is the critical path to "replace completely".
- **Compliance and migration:** a company cannot switch without them; they are P0 and unplanned until now.
- Two things cannot be matched fully and the owner should accept this up front: the Outlook **COM add-in ecosystem** and Microsoft's **bundled office suite in the browser and Exchange-specific desktop integration** (see client compatibility).
