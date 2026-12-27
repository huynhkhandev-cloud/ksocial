# Realtime & Meetings Architecture

Status: **Proposed.**

## Signaling vs media
- **Signaling / events:** WebSocket gateway (authenticated by platform session; per-connection tenant context re-validated on subscribe). SSE is a fallback for one-way notifications. Fan-out through a Redis-compatible pub/sub (or equivalent) so gateway instances scale horizontally.
- **Media:** WebRTC through an SFU for group meetings (e.g., LiveKit or mediasoup — **Unresolved**, evaluate managed vs self-hosted), STUN/TURN (coturn or managed) for NAT traversal. Mesh P2P only for 1:1 calls. Media infra is never part of the API process.

## Messaging semantics
- Message persisted first (source of truth), then published. Client sends `clientMessageId` for idempotency/dedupe.
- Ordering: per-conversation monotonic sequence assigned on write; clients reconcile by sequence.
- Delivery: at-least-once to gateways + client ack; reconnect with `lastSeenSeq` to backfill from DB.
- Read receipts per user per conversation (`lastReadSeq`), typing and presence are ephemeral (cache, TTL, no DB writes).
- Authorization: membership checked on subscribe and on each publish; losing membership closes subscription.
- Attachments: upload to object storage via signed URL; message references file id; file permission follows conversation membership.

## Meeting lifecycle
`scheduled → live → ended` (+ `canceled`). Join requires a short-lived meeting token minted by `meetings` after authorization; SFU validates the token. Recording/transcription (feeds AI summaries) require explicit consent policy (**product/legal decision**).

## Requirements
MSG-FR-001 DM/group/channel messaging with edit/delete/reactions; MSG-FR-002 read receipts; MSG-FR-003 presence/typing; MEETING-FR-001 schedule/invite; MEETING-FR-002 join/leave/screen share; MEETING-FR-003 history. NFR targets (latency, concurrency) are **Unresolved** pending product numbers; WebSocket capacity of the chosen backend language must be load-tested (Blood's WebSocket implementation is unbenchmarked here).
