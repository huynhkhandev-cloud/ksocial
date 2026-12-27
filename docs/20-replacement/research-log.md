# Research Log (2026-12-27)

Search tool used: the session's web search. Pages were not all opened in full; items are tagged by what the results actually established.

| Topic | Source | Level | Established |
|---|---|---|---|
| Teams capabilities | [Teams service description](https://learn.microsoft.com/office365/servicedescriptions/teams-service-description) | Verified (summary of official page) | Chat, calling, meetings, webinars; Teams Phone is an add-on needing a separate PSTN solution; Teams Rooms separate licence; compliance depends on tier; webinar caps vary by plan |
| Exchange shared mailboxes, retention | [Shared mailboxes](https://learn.microsoft.com/microsoft-365/admin/email/about-shared-mailboxes), [Retention for Exchange](https://learn.microsoft.com/en-us/purview/retention-policies-exchange) | Verified | 50 GB unlicensed shared mailbox, 100 GB with Plan 2; litigation hold licensing; retention covers shared mailboxes |
| Exchange numeric limits | technet limits pages, LinkedIn post | Unverified | Figures (1,800 policies, 300 rules, 150 MB) conflict and are not used |
| Stalwart features | [stalw.art](https://stalw.art/), [GitHub](https://github.com/stalwartlabs/stalwart) | Secondary (search summary) | SMTP, IMAP, JMAP, POP3, CalDAV, CardDAV, WebDAV, Sieve, DKIM/SPF/DMARC/ARC, DANE, MTA-STS, spam filter; Exchange protocols off by default. JMAP calendar and contacts status and licence not confirmed |
| LiveKit self-hosting | [LiveKit docs](https://docs.livekit.io/transport/self-hosting/) | Verified for architecture; Unverified for sizing | Separate egress, ingress, SIP services; single-home rooms; WHIP UDP 7885. Sizing numbers come from forum posts |
| Bulk sender rules | [PowerDMARC summary](https://powerdmarc.com/bulk-email-sender-requirements/) and others | Secondary | Google and Yahoo from Feb 2024 (0.3% spam threshold); Microsoft Outlook.com from 2025-05-05 for 5,000+ per day; sources disagree on reject versus junk and on unsubscribe being required |
| DMARC standard | [RFC 9989](https://www.rfc-editor.org/rfc/rfc9989.html) | Verified | May 2026, obsoletes RFC 7489 and 9091; aggregate reporting RFC 9990; failure reporting RFC number unconfirmed |
| Outlook client limits | [Microsoft Q&A](https://learn.microsoft.com/en-us/answers/a/2059193) | Secondary (community answers) | IMAP and POP sync mail only; local calendar for IMAP accounts; new Outlook has no COM add-ins |
| Teams message import | [Graph import](https://learn.microsoft.com/en-us/graph/teams-import-messages) | Verified (inbound only) | Migration mode, Teamwork.Migrate.All, completeMigration, timestamp rule |
| Teams export | n/a | Not researched | Outbound extraction of chats and files |
| WOPI and office editing | [Nextcloud docs](https://docs.nextcloud.com/server/stable/admin_manual/office/configuration.html) | Secondary | Collabora uses WOPI; ONLYOFFICE mechanism differs per its connector |
| SFrame and MLS | [RFC 9605](https://www.rfc-editor.org/rfc/rfc9605) | Verified | SFrame is E2EE for SFU calls, needs external key management, references MLS RFC 9420 |
| Vietnamese data law | [Tilleke](https://www.tilleke.com/insights/decree-53-provides-long-awaited-guidance-on-implementation-of-vietnams-cybersecurity-law/), [EY](https://www.ey.com/en_vn/technical/tax/tax-and-law-updates/legal-alert-decree-no-333-2026-nd-cp-providing-detailed-guidance-on-a-number-of-articles-of-the-law-on-cybersecurity) | Secondary | Decree 53/2022 localization; PDPL 2025 and Decree 356/2025 in force 2026-01-01 replacing Decree 13/2023; Decree 333/2026 guiding cybersecurity law. Confirm with counsel |
| Vietnamese telecom licensing | [Tilleke](https://www.tilleke.com/insights/highlights-of-vietnams-new-telecom-law/) | Secondary | Licence categories and cross-border OTT arrangement; carrier SIP terms not found |
| Protocol RFC numbers (SMTP 5321, IMAP 9051, JMAP 8620/8621, CalDAV 4791, iTIP 5546, iMIP 6047, CardDAV 6352, vCard 6350, Sieve 5228, SPF 7208, DKIM 6376, ARC 8617, MTA-STS 8461, TLS-RPT 8460, DANE 7672, RFC 8058) | author knowledge | Unverified this session | Confirm on rfc-editor.org before use |

## Not researched, still open
Teams data export; Stalwart licence, clustering and tenant isolation; Vietnamese carrier SIP offers; speech-to-text quality for Vietnamese; mobile push constraints; ActiveSync or EWS compatibility options; Outlook add-in alternatives.
