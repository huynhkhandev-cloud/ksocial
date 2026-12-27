# Deployment and Operations for a Self-Operated Platform

Status: **Proposed.** Companion to [DevOps](../15-devops/devops-and-operations.md). This document lists what changes when KSocial is the company's mail and meeting system instead of an optional collaboration tool.

## 1. Availability target changes
Email and meetings are used continuously. The earlier pilot target (99.0%) is not acceptable once mail is hosted. The owner must set targets; until then these are open questions rather than numbers: mailbox availability, acceptable mail queue delay, recovery point and time for mail (RPO, RTO), and maintenance windows.

## 2. Topology (illustrative)
| Component | Placement | Notes |
|---|---|---|
| KSocial API, workers | 2+ nodes behind a load balancer | Stateless once PostgreSQL persistence exists |
| PostgreSQL | Primary and synchronous standby, point-in-time recovery | Required before production, see the review of the backend branch |
| Mail engine | 2 nodes with shared or replicated storage per engine capabilities | Verify clustering in the evaluation |
| SFU, egress, SIP | Dedicated hosts | Egress scaled separately |
| Object storage | S3-compatible | Files, recordings, attachments |
| TURN | Public IPs, UDP and TCP/TLS | |
| Office editor | Separate hosts | CPU and RAM heavy |
| Observability | Metrics, logs, traces, alerting | On-call rotation |

All primary data in Vietnam ([compliance](compliance-and-data-residency.md)).

## 3. Backup and disaster recovery
Mail storage, PostgreSQL, object storage and the DKIM private keys must all be in backups, with restore tested on a schedule. A restore drill must prove that a deleted mailbox can be recovered to a point in time. Keep an offsite copy in a second Vietnamese location. Disaster recovery for mail needs a secondary MX that queues mail during an outage.

## 4. Security operations
Patch cadence for the mail engine and SFU, abuse handling (compromised accounts sending spam are the usual cause of blocklisting), rate limits on outbound mail per user, secret rotation, vulnerability scanning, and penetration test before go-live. Accounts with mailbox access need phishing-resistant MFA.

## 5. Staffing
This is a 24x7 service. Minimum: an owner for mail and deliverability, an infrastructure engineer, a security engineer and an on-call rotation. If the company cannot staff this, the managed-provider option in [hosted mail](hosted-mail-and-calendar.md) should be reconsidered.

## 6. Sizing
No numbers are given because the company's user count, mailbox sizes, meeting patterns and retention periods were not provided. Phase 0 collects them and runs benchmarks, then replaces this section with measured values.
