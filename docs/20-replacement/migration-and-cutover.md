# Migration and Cutover from Microsoft 365

Status: **Proposed.** Migration is the largest risk to adoption. No tooling exists yet.

## 1. Principles
1. Run in **coexistence**, not big-bang, for at least one pilot wave.
2. Users keep every message, event and file they had, or are told in advance what will not move.
3. Every wave has a tested rollback until the old tenant is retired.
4. Do not delete anything in Microsoft 365 until the company confirms the copy.

## 2. Phases
| Phase | Work | Exit criteria |
|---|---|---|
| 0 Inventory | Users, domains, mailboxes and sizes, shared mailboxes, aliases, groups, rooms, rules, calendars with external attendees, Teams and channels, files, apps, integrations, retention and holds in force | Signed inventory and list of unsupported items |
| 1 Identity | Keep Microsoft Entra ID as an organization OIDC provider for sign-in during coexistence (organization SSO, already designed); create KSocial users and memberships from a directory export; map aliases | Pilot users sign in with existing credentials |
| 2 Mail pilot | Create domains in the mail engine, verify DKIM and SPF, lower MX TTL, migrate a pilot group's mailboxes by IMAP copy, enable dual delivery or forwarding | Pilot users send and receive; DMARC reports clean |
| 3 Calendar and contacts | Import events with attendees and recurrence; re-send nothing to external attendees; map rooms | Spot checks match: counts, recurrence, time zones |
| 4 Chat and files | Import chat history and files; archive what cannot be imported | See section 4 |
| 5 Waves | Migrate departments in waves with a freeze window; update MX per domain when the wave is complete | Support tickets under agreed threshold |
| 6 Retire | Final delta sync, remove Microsoft licences, keep a read-only export for the legal retention period | Owner sign-off |

## 3. Mail and calendar
- **Mail:** IMAP-based copy between servers preserves folders and flags; large mailboxes take days, so run an initial copy and then incremental deltas before cutover. Archive mailboxes and public folders need a separate decision. Microsoft-specific features (categories, rules, signatures, delegates, retention tags) do not map one to one; produce a per-user report of what was dropped.
- **Calendar:** export events as iCalendar and import over CalDAV; meetings with Teams join links will still point to Teams after import unless rewritten. Decide whether to rewrite organizer links for future events only.
- **Contacts and the directory:** vCard import for personal contacts; the global address list comes from the directory export.
- **Cutover mechanics:** lower DNS TTL beforehand; mail sent during the window must not be lost: keep the old tenant accepting mail and forward or dual-deliver until MX has propagated everywhere.

## 4. Teams chat and files
Microsoft documents a Graph import path **into** Teams (migration mode with `Teamwork.Migrate.All`, `startMigration` in beta, `completeMigration`), and a rule that imported timestamps cannot predate the thread ([Microsoft](https://learn.microsoft.com/en-us/graph/teams-import-messages)). That is the inbound direction. The **export** direction (reading all chats, channel messages and files out of a tenant) uses other Graph read APIs and licensing and has not been researched here, so it is **Unverified**. Plan for three options and choose with the owner: (a) import recent history (for example 12 months) with original author and time, (b) provide a searchable read-only archive for older content, (c) start fresh and keep the archive. Direct messages and private channels require tenant-wide admin consent; check legal basis and privacy notice before bulk export.

## 5. Training and support
Short role-based guides, a pilot champions group, an internal help channel, and a published list of known differences (add-ins, Outlook desktop behaviour, Excel fidelity). Allow a longer parallel-run period for finance and legal teams.

## 6. Rollback
Per wave: restore MX to Microsoft, re-enable the Microsoft mailbox (it is untouched), forward new KSocial-only mail back by export, and announce. This is why Microsoft data is not deleted until after retirement sign-off.

## 7. Tooling to build
Directory importer, mailbox migrator (IMAP copy with checkpoint and verification), calendar and contact importer, chat importer, verification reports, wave planner in `/console`, migration audit log.
