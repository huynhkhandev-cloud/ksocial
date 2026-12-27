# Compliance, Retention and Data Residency

Status: **Proposed.** A company cannot retire Exchange and Teams without these controls.

## 1. Reference behaviour
Microsoft retention policies can cover Exchange items including shared mailboxes, inactive mailbox content stays searchable in eDiscovery, and litigation hold on a shared mailbox needs Exchange Online Plan 2 or Plan 1 with archiving ([retention](https://learn.microsoft.com/en-us/purview/retention-policies-exchange), [shared mailboxes](https://learn.microsoft.com/microsoft-365/admin/email/about-shared-mailboxes)). Teams compliance features depend on subscription tier. Microsoft's numeric limits (policies per tenant, transport rules) came from inconsistent sources and are **not** adopted here.

## 2. Requirements
| ID | Requirement |
|---|---|
| REP-CMP-001 | Retention policies by scope (organization, group, user) and content (mail, chat, files, recordings): retain for N days, delete after N days, retain then delete. Deletion is a background job with an audit record |
| REP-CMP-002 | Legal hold on users, groups and conversations suspends deletion without notifying the subject by default; hold overrides retention deletion |
| REP-CMP-003 | eDiscovery: a role-restricted case workspace; search across mail, chat, files and meetings in a time range; preview, export with chain-of-custody manifest (hashes), access fully audited |
| REP-CMP-004 | Data loss prevention: pattern and keyword rules on outbound mail and chat with actions warn, block, quarantine for review |
| REP-CMP-005 | Append-only audit of administrative and sensitive user actions (partly implemented) |
| REP-CMP-006 | Journaling option: copy of mail to an immutable archive for regulated users |
| REP-CMP-007 | Mailbox and chat export for departing users and subject-access requests |
| REP-CMP-008 | Admin separation of duties: eDiscovery managers are not tenant administrators; dual approval for hold release |

## 3. Design rules
- Retention and hold are evaluated by one policy service that all modules call; modules never delete user content directly.
- Mail engine deletion must be driven by the policy service, so mail retention is a provisioning feature to verify during the engine evaluation.
- Search indexes (mail, chat) must honour holds and deletions, and an eDiscovery index must be separate from user-facing search.
- Recordings and transcripts are content under the same policies.

## 4. Vietnamese legal context (Secondary sources, confirm with counsel)
- **Data localization:** Decree 53/2022/ND-CP required storage in Vietnam of certain regulated data from 2022-10-01 for domestic enterprises ([Tilleke](https://www.tilleke.com/insights/decree-53-provides-long-awaited-guidance-on-implementation-of-vietnams-cybersecurity-law/)). A 2026 decree guiding the Cybersecurity Law reportedly retains much of this framework ([EY](https://www.ey.com/en_vn/technical/tax/tax-and-law-updates/legal-alert-decree-no-333-2026-nd-cp-providing-detailed-guidance-on-a-number-of-articles-of-the-law-on-cybersecurity)).
- **Personal data:** the Personal Data Protection Law (issued 2025) and Decree 356/2025/ND-CP reportedly took effect on 2026-01-01 and replaced Decree 13/2023 ([IAPP and law-firm summaries](https://www.tilleke.com/insights/new-decree-provides-guidance-for-vietnams-personal-data-protection-law/53/)). Cross-border transfer needs an impact assessment filed with the authority.
- The Law on Data took effect 2025-07-01 and introduces core, important and sensitive data classes.
- Implication: host primary data in Vietnam, treat any offshore service (AI providers, push notifications, Cloudflare email delivery) as a cross-border transfer needing assessment, and give each tenant a data-processing record.
- These are law-firm summaries. A Vietnamese lawyer must confirm applicability to the company's data before go-live.

## 5. Open items
Employee privacy and monitoring rules for eDiscovery, retention periods for the company's industry, whether journaling is mandatory, and the lawful basis for AI processing of mail and chat.
