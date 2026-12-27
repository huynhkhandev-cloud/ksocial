# ADR-018: Telephony scope

- **Status:** Proposed
- **Date:** 2026-12-27

## Context
Teams Phone adds PSTN calling, queues and auto attendants, and still needs a separate PSTN provider. In Vietnam telecom services are licensed and cross-border OTT must work through a licensed local operator (secondary sources).

## Decision
Exclude PSTN calling from the first release. Provide internal audio and video calls between KSocial users through the meeting SFU. Revisit PSTN after a licensed carrier offer, SIP trunk pricing and legal review are available, using a SIP bridge service next to the SFU.

## Alternatives
Include PSTN now; integrate a third-party cloud telephony provider.

## Advantages
Avoids licensing and carrier contracts on the critical path.

## Disadvantages
Companies that rely on desk phones cannot drop them yet.

## Consequences
REP-CALL-001 stays P1 and unplanned until legal and carrier inputs exist.

## References
[Meetings, calling and telephony](../../20-replacement/meetings-calling-and-telephony.md)
