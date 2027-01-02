# Private conversations on a Shared host

Use the [Collaboration skill](../SKILL.md) for session and grant checks.
The [OpenAPI contract](../../_candoitall-api-shared/references/candoitall-collaboration.openapi.json)
describes the JSON shapes. The document route itself requires read permission.
The examples below use synthetic UUIDs. Replace every ID with one from the
authorized workflow. Send UTF-8 JSON with `Content-Type: application/json`.
The request body limit is 128 KiB. Unknown properties are rejected.

## Find the right conversation

Use `/api/collaboration` as the prefix in the examples. Read
`GET /conversations?archived=false&offset=0&take=50`. List archived items
separately with `archived=true`. Offset ranges from 0 to 100000 and page size
from 1 to 50. Deduplicate by conversation ID as new activity can reorder pages.
An invited entry exposes `invitationIncludesHistory`. It gives no access to
messages or changes until accepted.

For an active entry, read `GET /conversations/{id}`. Use `summary.membershipId`
for the caller. Only the group owner receives other participants' membership
IDs. Verify the account and destination even when titles match.

Fetch `GET /conversations/{id}/messages?take=50` for the latest chronological
page. Check its `membershipId` before merging `items`. Use only one selector.

| Need | Query |
| --- | --- |
| Older history while `hasOlder` | `before=` first visible sequence, exclusive |
| Newer history while `hasNewer` | `after=` last visible sequence, exclusive |
| A message anchor | `around=` visible message UUID |

Sequence selectors here must be positive. Reserve `after=0` for the change feed.
A message exposes `tags`, `fromAgent` and `hasAttachment`. An upload's `text`
is its filename. A text message with the same name can have `hasAttachment=false`.
There is no download URL, attachment body or cross-chat tag query here. Filtering
loaded pages covers only those pages. Use the application for complete tag searches.

## Start, send and resolve an uncertain result

Obtain verified recipient account IDs separately. This family has no directory.
Send `POST /conversations` with one recipient for a direct pair. Existing pairs
reuse their conversation. Supply the nullable `title` for strict generated clients.

```json
{
  "submissionId": "2c90b090-66a7-4e50-873a-c7abd68524a9",
  "group": false,
  "title": null,
  "recipients": ["23864ea4-848e-4d00-a999-8dbd3634451a"]
}
```

A new group needs write and member management, `group: true`, a nonempty
title up to 160 characters, one to 49 distinct recipients and a fresh
submission ID. Members must accept invitations. Read the returned
`conversationId`, then fetch the header to get the caller's membership ID.
Supply that membership in `POST /conversations/{id}/messages`. The server
sets the author. Plain text is limited to 16000 UTF-16 code units.

```json
{
  "membershipId": "1e1d2afa-f1f0-46d2-be46-e2adf79e7190",
  "submissionId": "a16f9ca3-33ab-4763-bc69-6bccb6409988",
  "text": "Can we review the revised estimate?"
}
```

The post returns `conversationId` and `messageId`. If the response is lost,
query `GET /operations/a16f9ca3-33ab-4763-bc69-6bccb6409988` as the same user.
Check `postedConversationId` and `messageId` for a send or `startedConversationId`
for a start. Start and send receipts are independent and visible only to the
caller while access persists. A missing receipt leaves the outcome uncertain.
Keep the exact request and key for a retry. Stop on 409 and inspect the conflict.
A new key risks a duplicate. Reconcile membership changes separately from receipts.

Only acknowledge messages actually observed. Use `PUT /conversations/{id}/read-state`
with `membershipId` and `messageId`. Read state advances monotonically.
Use `PUT /conversations/{id}/archive-state` with `membershipId` and
`archived` set to true or false. New activity can restore the caller's inbox item.

## Invite, revoke or leave

1. As group owner, send `POST /conversations/{id}/members` with the owner's
   `membershipId` and the recipient's `userId`. Omit `includeHistory` or set
   it to false for messages after acceptance only. For an authorized invitation
   with history, the owner also needs read access. This shares the owner's
   visible history, including messages while pending and earlier uploads
   accessible in the application.
2. As the invitee, inspect `invitationIncludesHistory` in the inbox. Accept
   with `POST /conversations/{id}/members/{membershipId}/accept` or decline
   with `POST /conversations/{id}/members/{membershipId}/leave?invited=true`.
   Use the pending membership ID. After acceptance the invitation flag clears.
   Read a fresh history page to establish visibility.
3. An active non-owner may leave without `invited=true`. To revoke an invitation
   or remove someone, the owner uses DELETE with the **target membership** in
   the path and `ownerMembershipId` in the query. Verify the target again after
   an interruption. Reinvitation creates a new membership requiring acceptance.

## Resume polling or streaming

Subscribe to one active membership. Use `GET /changes?conversationId={id}&membershipId={membershipId}&after=0`
to start at the first visible message, or supply the last sequence from a
processed snapshot. Changes carry up to 50 `messageIds` and current personal
state. Load content with the history route, apply state and save `cursor`
after processing. While `hasMore`, poll with `after` equal to that cursor.
Intermediate personal changes can coalesce. Preserve exact `int64` cursor values.
In JavaScript keep the frame ID as decimal text and parse JSON sequences with
a lossless integer parser when they exceed the safe integer range.

Use `GET /events` with the same parameters and a client supporting both
`Authorization` and `Accept: text/event-stream`. The payload is a change
page. Check `gap` before advancing. Resume from the last processed numeric
frame `id` using `Last-Event-ID` or `after`. Values must agree if both are sent.

| Event | Action |
| --- | --- |
| `conversation.ready` | No pending messages at this cursor. |
| `conversation.messages` | Fetch and reconcile visible messages by ID. |
| `conversation.state` | Refresh personal state or header. |
| `stream.gap` or a poll with `gap=true` | Stop, rebuild visible history and reconnect at the newly processed sequence. |

Before any automatic reconnect, check the session, inbox and current membership
again. A `ConversationUpdates` payload does not identify the membership.
If the refreshed history is empty, resume with `after=0`. Expiry, logout and lost
membership can close the stream. If membership changed, drop old cursors and
cached private content. Wait for the new invitation to be accepted and rebuild
from its own visible history. Never transfer a receipt or pending send to a
different destination or membership.

## Diagnose failures

Check invalid selectors or cursors on 400, renew an expired session on 401,
verify exact grants on 403 and recheck exposure, visibility and membership on
404. A stale membership can return 404 even with a valid message ID. Check body
size on 413 and content type on 415. Reconcile uncertain writes after 503 or
transport failure. The API responses are non-cacheable.

## Route index

<!-- api-docs-skills-parity:routes:start -->
| Method | Route | Purpose |
| --- | --- | --- |
| `GET` | `/api/collaboration/conversations` | Inbox or archive |
| `POST` | `/api/collaboration/conversations` | Start direct or group chat |
| `GET` | `/api/collaboration/conversations/{id}` | Summary and participants |
| `GET` | `/api/collaboration/conversations/{id}/messages` | Visible history and anchors |
| `POST` | `/api/collaboration/conversations/{id}/messages` | Send text |
| `PUT` | `/api/collaboration/conversations/{id}/read-state` | Advance personal read position |
| `PUT` | `/api/collaboration/conversations/{id}/archive-state` | Archive or restore |
| `POST` | `/api/collaboration/conversations/{id}/members` | Invite an account |
| `POST` | `/api/collaboration/conversations/{id}/members/{membershipId}/accept` | Accept an invitation |
| `POST` | `/api/collaboration/conversations/{id}/members/{membershipId}/leave` | Decline or leave |
| `DELETE` | `/api/collaboration/conversations/{id}/members/{membershipId}` | Revoke or remove |
| `GET` | `/api/collaboration/operations/{submissionId}` | Reconcile a start or send |
| `GET` | `/api/collaboration/changes` | Poll for changes |
| `GET` | `/api/collaboration/events` | Stream server-sent events |
<!-- api-docs-skills-parity:routes:end -->
