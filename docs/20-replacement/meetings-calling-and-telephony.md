# Meetings, Calling and Telephony

Status: **Proposed.** Extends [realtime architecture](../12-realtime/realtime-architecture.md) and [ADR-014](../18-decisions/adr/adr-014-webrtc-infrastructure.md).

## 1. Meeting platform
Use a selective forwarding unit (SFU) with separate services, as in LiveKit's self-hosting model ([docs](https://docs.livekit.io/transport/self-hosting/)):

| Service | Role | Notes from LiveKit docs |
|---|---|---|
| SFU server | Routes media in rooms | Self-hosted rooms are single-home: one server per room; no global mesh as in the cloud product |
| Egress | Recording, composite and track export, streaming | Deployed separately by self-hosters; multiple workers load-balance automatically |
| Ingress | RTMP and WHIP input | WHIP needs UDP 7885 |
| SIP | Telephony bridge | Separate service; the operator brings a trunk provider |

LiveKit is the leading candidate, not a final decision; ADR-014 requires a spike. KSocial keeps the product logic (who may join, roles, lobby, recording consent) and issues short-lived join tokens (already implemented in the backend branch).

## 2. Capacity
Only informal figures exist (community posts: roughly 2 to 4 vCPU per concurrent recording; audio-only recording is much cheaper; egress start-up can time out when no worker is free). **Do not size from these.** Phase 0 must benchmark the company's real meeting mix: participants per meeting, cameras on, screen shares, simulcast layers, recordings. Egress is the dominant cost; scale it separately with headroom and autoscaling on worker availability. Network: open the UDP and TCP/TLS ranges, provide TURN for restrictive networks, and place media servers close to users in Vietnam.

## 3. Capabilities
| ID | Design note |
|---|---|
| REP-MEET-002 | Lobby, host and presenter roles, mute controls, screen share, simulcast |
| REP-MEET-003 | In-meeting chat is a conversation attached to the meeting, retained with the same policies as chat |
| REP-MEET-004 | Recording needs consent notice, recording state visible to all, storage and retention policy, access control equal to meeting attendees |
| REP-MEET-005 | Transcription via a speech provider; test Vietnamese accuracy before promising captions |
| REP-MEET-006 | Breakout rooms as child rooms with return-to-main |
| REP-MEET-008 | Webinars: presenter and attendee roles, registration, view-only attendees, Q&A, optional streaming ingress |
| REP-MEET-010 | Rooms: a signed-in kiosk browser profile first; certified room devices are a later decision |

## 4. End-to-end encryption
SFrame (RFC 9605, August 2024) is designed for group calls through SFUs; it needs an external key management system and lists MLS (RFC 9420) as one source of keys ([RFC 9605](https://www.rfc-editor.org/rfc/rfc9605)). E2EE conflicts with server-side recording, transcription, captions and dial-in, so it is an opt-in meeting mode, not the default. Browser support through insertable streams and production maturity are **Unverified**; treat REP-MEET-009 as P2.

## 5. Telephony
Microsoft sells Teams Phone as an add-on that still needs a separate PSTN provider for numbers and external calls ([service description](https://learn.microsoft.com/office365/servicedescriptions/teams-service-description)). KSocial would need the same: a SIP trunk to a licensed Vietnamese carrier, number management, call routing (queues, auto attendants, voicemail), and emergency-call handling. Secondary legal sources indicate that Vietnam's 2023 Telecommunications Law requires licences for telecom services and that cross-border OTT services must work through a licensed local telecom enterprise ([Tilleke](https://www.tilleke.com/insights/highlights-of-vietnams-new-telecom-law/)); these must be confirmed with counsel before any PSTN promise. Decision: [ADR-018](../18-decisions/adr/adr-018-telephony-scope.md): out of the first release; internal VoIP between KSocial users is included in meetings.

## 6. Risks
SFU and egress capacity are unknown until measured; recording storage grows quickly; E2EE and recording are mutually exclusive; PSTN involves regulation and carrier contracts.
