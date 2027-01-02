---
name: candoitall-api-collaboration
description: Use for the CanDoItAll Shared workspace private conversation HTTP API. Covers direct and group inboxes, message history, invitations with or without earlier uploads, membership changes, read and archive state, safe send retries, polling and SSE recovery.
---

# CanDoItAll Collaboration API

Use this for a signed-in person's private conversations on a Shared host.
Route model turns to [Simple Chat](../candoitall-api-llm-chats/SKILL.md)
and technical agent sessions to [Agents](../candoitall-api-agents/SKILL.md).
Organization threads and read-only share links have separate application controls.

## Check access before reading or writing

1. Confirm the target workspace and account. Use its trusted HTTPS origin.
   The capture server address in the [private contract](../_candoitall-api-shared/references/candoitall-collaboration.openapi.json)
   is temporary. Check the [capture manifest](../_candoitall-api-shared/collaboration-manifest.json).
2. Follow [account access](../_candoitall-api-shared/references/access-and-authentication.md).
   Use `POST /api/access/login` with `userName` and `password` through a secure
   credential source. Send the returned `token` as `Authorization: Bearer <token>`.
   Verify `GET /api/access/me`. Never put secrets in URLs, logs or browser storage.
   Use `POST /api/access/logout` to end a session you created when finished.
3. Require a registered ordinary user session. Browser cookies, administrators,
   machine tokens, workspace operator rights and broad `api` cannot grant private access.
   Request the minimum exact grants below. Never widen access to resolve a 404.
4. Prefer the target's `GET /api/collaboration/openapi/v1.json` with read access
   when enabled. Shared hosts omit general Swagger and `/api/access/status`.
   If live discovery is disabled, establish the matching deployment revision
   and settings before relying on the snapshot.

| Exact grant | Operations |
| --- | --- |
| `api.collaboration.read` | Inbox, header, history, receipts, changes, events and private OpenAPI |
| `api.collaboration.write` | Direct start, post, read acknowledgement, archive, accept, decline and leave |
| `api.collaboration.members.manage` | Group start with write, owner invitations and removal. Add read for sharing history. |

## Work from visible state

- Open the [routes and recovery examples](references/private-conversations.md)
  for the exact request and pagination rules. Distinguish user IDs, conversation IDs,
  current membership IDs, message IDs, sequences and submission IDs.
- Locate the correct inbox entry and inspect the header before sending. Confirm
  the intended recipients and action. Use verified account IDs when starting a chat.
  Stop if the target is ambiguous. Never infer a user ID from a display name.
- For each authorized start or send, generate one fresh UUID and retain the request
  securely until reconciled. If a response is lost, read the receipt first.
  Retry the identical request with its original ID only while still authorized.
- For history sharing, confirm the owner intends to expose earlier messages
  **and chat uploads** to the named person. Invite with `includeHistory: true`
  only then. The invitee accepts using their own membership.
- Scope local state by HTTPS origin, account, conversation and membership.
  Recheck membership on reconnect. Discard stale state on removal or replacement.
  Advance a stream cursor only after processing the complete change page.
- Report confirmed IDs, membership state and any unresolved operation without
  disclosing private message content unnecessarily. A filename supplies no file
  contents. Use the application for file access, tag search, agent execution,
  review, summaries and project actions on the thread.
