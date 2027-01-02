---
name: candoitall-api-llm-chats
description: Use for CanDoItAll direct decision inference, decision presets, Simple Chat definitions and dictation, shared chat templates, model conversations, durable turns, replayable SSE, cancellation, or recovery through the HTTP API.
---

# CanDoItAll LLM Chats API

Use this skill for direct decisions and provider-neutral conversations. Simple Chats share provider/model
infrastructure and usage accounting with AgentFramework, but they do not create agents, agent chat
sessions, tools, skills, MCP access, memory, or governed agent execution runs.
For private group messages, invitations or a personal inbox on a Shared host,
use [Collaboration](../candoitall-api-collaboration/SKILL.md).

## Access And Contract

- Start the CanDoItAll web app and inspect Swagger UI at `/swagger`.
- Check `/api/access/status` before assuming bearer tokens are required.
- When API authorization is enabled (`authorizationEnabled`), send `Authorization: Bearer <token>`
  with the operation's exact scope. Ordinary chat operations use the LLM Chat scopes.
  Reading a shared template uses `api.shared-simple-chats.read`. Follow the shared
  [authentication and capability rules](../_candoitall-api-shared/references/access-and-authentication.md)
  for login, credential expiry, HTTPS and Swagger authorization.
- Use the shared
  [OpenAPI snapshot](../_candoitall-api-shared/references/candoitall-web.openapi.json)
  when its [provenance manifest](../_candoitall-api-shared/manifest.json) matches the target source.
- When the target differs, use its live `/openapi/v1.json` or
  `/swagger/v1/swagger.json` document.

Use the route family for the requested operation.

| Base path | Responsibility |
| --- | --- |
| `/api/decisions` | Single decision invocation over explicit input and questions |
| `/api/llm-chats` | Definition catalog, provider/model options, lifecycle, and conversation creation |
| `/api/shared-simple-chats/v1/templates` | Explicitly shared draft or active definitions, their system instructions and avatar previews |
| `/api/llm-conversations` | Conversation paging, transcript reads, rename/archive, turn admission, and exact active-turn recovery |
| `/api/llm-chat-operations` | Durable turn status, replayable events, cancellation, and evidence-based reconciliation |

## Direct decisions

Use `POST /api/decisions` for a one-off evaluation with `api.llm-chats.execute`.
Explicitly configured and imported services also require `api.providers.invoke`.
Obtain consent before setting `allowExternal` for a remote target, even if its
provider is marked private.
Use `GET /api/llm-chats/provider-options` with read access to discover approved
`decisions` targets. Copy an exact `providerProfileId`, `model` and `protocol`.
A model name alone does not establish eligibility. The wire protocols are
Ollama (0), OpenAI (1) and schema-constrained StructuredChat (2).

Send `target`, nonblank `input` of at most 32768 characters, optional
`instructions` of at most 4096 characters and 1 to 64 `questions` with unique
`id` and nonblank `text`. Reject null targets and null collection entries locally.
Use 1–64 ASCII letters, digits, dots, hyphens or underscores for question and
option IDs. Keep each question text, criterion and option description within
4096 characters and their combined size within 65536 characters.
By default only verified local targets are eligible. Use `allowExternal: true`
only with authorization to transfer this data and accept applicable charges.

| Question kind | Request | Result |
| --- | --- | --- |
| Predicate (0) | Omit options. Supply both `trueCriteria` and `falseCriteria` or neither. | `probability` of true from 0 to 1 |
| Choice (1) | Supply 2 to 26 options with unique IDs and descriptions. | `choice` option ID |
| Score (2) | Supply 2 to 10 ordered levels as options. | `score` on a zero-based scale |

Check the target's supported question types. Read answers by question ID.
Check usage, currency and estimated cost when available. An input policy can
inspect the combined input, instructions, questions, criteria and options.
An output policy can withhold the completed answers after a paid call.

### Direct decision recovery

Each POST without a key can execute independently, even with identical input.
With a registered credential, send exactly one optional `Idempotency-Key` header
containing a fresh nonzero UUID in D format. Save the key before sending.
Keep the same credential, dataset, authorization context and request, including
question order. A different credential has a separate key space. A malformed key
can return 400 `decisions.invalid-key`. A caller without a registered credential
cannot use the header, even on a host with open execution.

To investigate a lost response, an authorized caller can repeat the identical
keyed POST. If no claim exists this can start work. An existing claim returns
409 and schedules no additional inspection or inference. The stored metadata
cannot replay the answer. There is no separate status GET. Inspect
`errors[].code` in the API error envelope.

| Status and code | Interpretation |
| --- | --- |
| 409 `decisions.in-progress` | The original admission is still pending. The 35-minute pending window is a reconciliation threshold, never permission to reuse the key. |
| 409 `decisions.idempotency-conflict` | The key is bound to a different request or authority. Stop and check the original command. |
| 409 `decisions.already-completed` | The operation completed. The client may still have missed the response. |
| 409 `decisions.result-withheld` | A request or result could not be released. This can also arise on the first, unkeyed POST after model work. |
| 409 or 503 `decisions.reconciliation-required` | Audit or delivery is unconfirmed. Reconcile the original operation and provider history. |
| 422 | Check the code for input policy rejection, uncertainty or provider refusal. Do not route around the decision. |
| 429 or other 503 | Capacity, unavailable policy or an execution failure can follow a paid inspection. Check the code and evidence before any new work. |

Never rotate the key or retry automatically on an interruption, unknown delivery
or withheld output. A new operation can incur another charge.

## Decision presets

To keep a reusable predicate, set `decision` on a Simple Chat definition with
the approved target's `protocol` and a `threshold` from 0 through 1. Supply
the nonblank question in `systemPrompt`. Omit temperature, output-token and
thinking overrides, response schemas and custom model parameters. Each turn
assesses just the new text with that question. Attachments are unsupported.
A probability at or above the threshold gives Yes, otherwise No. Preserve
`decision` on full replacements when the preset should remain active.

## Definition Workflow

1. Read `GET /api/llm-chats/provider-options` before selecting a provider, model, or thinking effort.
2. Create a definition with `POST /api/llm-chats`. A new definition starts in `draft` (revision 1,
   concurrency token 0); activate it before creating conversations.
3. Use `GET /api/llm-chats/{definitionId}` for the safe read projection. Use the manage-scoped
   `/editor` resource when the system prompt and complete editable revision are required.
4. Preserve the returned numeric ETag. Update with `PUT /api/llm-chats/{definitionId}`. PUT
   replaces the whole configuration: an omitted or null optional member takes its empty or
   default meaning (omitting `tags` clears custom tags, omitting `responseFormat` clears the response format).
   Read `/editor` and send every value back, with the concurrency token in the body or as a
   single strong `If-Match` value such as `"3"`, quotes included.
5. Activate, suspend, or archive through the typed lifecycle route; do not emulate state changes by
   rewriting the definition. Lifecycle routes need a JSON body even with `If-Match` (`{}` is
   enough), and archiving is final.

Exact members of `LlmChatDefinitionMutationApiRequest` are in the live schema. `thinkingEffort` is a
camel-case string such as `"low"`; a number is rejected. `systemPrompt` is required on every
write: an empty string means no prompt, and null is rejected. Invocation attempts report provider
kind and thinking effort as integers. Thinking effort is a typed provider/model capability; do not
put a duplicate effort value in free-form model parameters.

`avatarImageUrl` accepts a bundled avatar, an absolute HTTP(S) URL of up to 2,048
characters, or a PNG, JPEG, GIF or WebP data URL with up to 128 KiB of decoded
image data. Send null or an empty string to clear it.

A conversation pins the definition revision current at creation. Later definition edits do not mutate
existing conversations.

## Shared providers and request history

Use `api.shared-simple-chats.read` to read a publisher's template. Its instructions
are visible to any caller with this scope while the definition is shared. Import creates
a local draft with the chosen model and an empty conversation history. See
[remote instances and shared templates](../_candoitall-api-shared/references/remote-instances.md).

Provider options list only enabled chat provider profiles, which may include profiles imported
from a shared-provider publication (they are not marked). Use the returned `providerProfileId`,
`model` and the model's `thinkingEffort.allowedEfforts` exactly. Never substitute an upstream
model name or silently switch profile. A disabled profile disappears from the options and fails
with 503 `llm-chat.provider-unavailable`. Direct compatible inference uses the
[shared-provider API skill](../candoitall-api-shared-providers/SKILL.md).

Simple Chat invocation history links to canonical conversation/operation evidence.
Usage and frozen prices are evidence, not estimates inferred from text. Caller/managed
credential identity is server-derived. Do not supply internal history context in HTTP
commands or treat history metadata scope as permission to read canonical chat content.

## Dictation

Read the editor's `voice` setting before updating a definition. A null or omitted
`voice` disables dictation on creation and preserves it on update. Send
`"voice": {"isEnabled": false}` to disable explicitly. To enable it, supply
`isEnabled: true` and an enabled `microphone` route with an explicit provider
profile and model. This setting applies to existing and new conversations
independently of their pinned model revisions.

`voice.autoSendRecording` inherits the workspace setting when omitted or null.
False keeps the transcript for review. True permits automatic sending only
for an unchanged empty composer when review is unnecessary.

Choose a [direct recording or Realtime transcription service](../candoitall-api-inference/SKILL.md)
with separate `api.providers.invoke` authority. The chat model can differ from
the microphone provider. Replace only the preview on interim updates and append
the final transcript to an editable draft. Confirm the chat destination before
sending. A cancelled or interrupted recording must leave the original draft intact.

## Conversation Workflow

- Create through `POST /api/llm-chats/{definitionId}/conversations` with a title. HTTP creation always
  records API origin and is not idempotent; do not blindly retry an ambiguous response. The
  definition must be `active`. If the provider profile or model of its current revision is no
  longer usable, creation currently fails with HTTP 500 without Problem Details.
- List through `GET /api/llm-conversations` with bounded `take`, opaque `cursor`, and optional
  `definitionId`.
- Read through `GET /api/llm-conversations/{conversationId}` with bounded `messageTake` and opaque
  `messageCursor`. The public transcript excludes system messages.
- Rename with `PATCH .../title`, supplying both `expectedTranscriptRevision` and the expected resource
  concurrency token. Rename also increments `transcriptRevision`, so use the returned value for
  the next turn. A stale revision or an active turn currently returns HTTP 500 and nothing
  changes.
- Archive through `POST .../archive` with the expected resource concurrency token. Archive is
  irreversible, needs a JSON body, and returns 409 `llm-chat.active-turn-conflict` while a turn is
  active or unfinished.

Read the new ETag after each successful mutation. Branch on the 409 `code`. After
`llm-chat.definition-concurrency-conflict`, `llm-chat.storage-conflict` or
`llm-chat.transcript-revision-conflict`, read again and reapply your change; never hide a 409 with
an unconditional retry. `llm-chat.runtime-profile-changed` means the host switched its active
database profile: a read can be repeated, but read back before repeating a write. An identical
turn may be resent with the same `operationId`.

## Durable Turns

Send a turn with `POST /api/llm-conversations/{conversationId}/turns`:

```json
{
  "operationId": "00000000-0000-0000-0000-000000000001",
  "expectedTranscriptRevision": 1,
  "message": "Summarize the decision."
}
```

Send the conversation's current `transcriptRevision` as `expectedTranscriptRevision`, from the
create response, the conversation read or the previous turn's `resultingTranscriptRevision`. A
new conversation starts at 1 when its definition has a system prompt and at 0 otherwise.

Generate a new non-empty GUID for every turn; it is the idempotency key and becomes the operation
and turn identifier. Resending the same `operationId` with the same conversation,
`expectedTranscriptRevision` and `message` returns the recorded operation (202, `replayed: true`)
without calling the provider again. Different content under the same id returns 409
`llm-chat.operation-id-conflict`. After a lost response, use the original ID and identical
request. A new identifier is a separate, potentially paid turn. After a failed or cancelled
turn, reconcile the current operation and conversation before intentionally starting another.

Input inspection can reserve the ID and incur cost **before** a 202. On 409
`llm-chat.prompt-admission-pending`, wait and check the same command. For
`llm-chat.prompt-reconciliation-required` after an uncertain inspection or 35 minutes,
reconcile manually. A 409 `llm-chat.authorization-changed` requires checking current
permission. Check the code on 422 for input rejection or an unusable pinned
provider selection. Distinguish 429 capacity from a 503 unavailable check.
Recheck read and execution permissions even if the policy is disabled.

Successful admission returns `202 Accepted`, a `Location` header, and the operation resource. The HTTP
request does not own provider execution. Follow the durable status resource or its event stream.

- `POST .../{operationId}/cancel` durably requests cancellation and signals a live local call when one
  exists. A client disconnect does not cancel the operation.
- `POST .../{operationId}/reconcile` settles only from durable transcript, invocation, dispatch, and
  lease evidence. It never redispatches ambiguous post-provider work.
- `POST .../{conversationId}/active-turns/{turnId}/abandon` is an explicit final recovery action for
  the exact turn whose operation is `recoveryRequired` (its `turnId` is the `operationId`), after
  reconcile left it there and no live execution owns it.

## Event Replay

`GET /api/llm-chat-operations/{operationId}/events` replays committed durable events and then follows
new updates until a terminal event. Send `Last-Event-ID` or the equivalent non-negative `after` query
cursor. If both are present they must match.

Event IDs are durable per-operation sequences. `stream.gap` means retained history no longer covers the
requested cursor; read the operation and conversation resources before trusting later events. Never put
a bearer token in an SSE query parameter.

An invalid or conflicting cursor returns 400 with the general `errors` envelope
(`llm-chat.stream-cursor-invalid`). `stream.gap` carries `snapshotUrl`, the operation status URL
to read. Delta text is provisional until `llm.operation.succeeded`.
With enforced output inspection a reply may be held until the entire projection
passes. Do not infer a stalled or unpaid operation from an absence of deltas.
Follow the authorized terminal status before using content or starting new work.

## Authorization And Failures

- `api.llm-chats.read`: provider options, definitions, conversations, transcripts, operation status,
  and events.
- `api.llm-chats.manage`: definition and conversation mutation, editor reads, lifecycle
  transitions and reconciliation.
- `api.llm-chats.execute`: turn admission, cancellation and abandoning a `recoveryRequired` turn.

The broad `api` scope is not an LLM Chat super-scope. Handled failures use Problem Details
(`application/problem+json`) with a stable `code`; failures concerning a turn operation add
`operationId` and `retryable`. There are exceptions: the event-stream cursor error uses the
general `errors` envelope, a query value the framework cannot bind returns 400 without Problem
Details, and the HTTP 500 cases described above for rename and conversation creation have no
Problem Details body. Do not expose or log provider credentials, endpoints, system prompts, raw
provider exceptions, internal request fingerprints, or server filesystem paths.

## Validation

- Read back every created or mutated definition/conversation and verify the returned ETag.
- After a turn, verify terminal operation state and the resulting transcript; transport success alone
  is not execution proof.
- For cancellation or recovery, verify the durable operation and the conversation's active-turn state.
- Use the live OpenAPI document for exact schemas, declared status codes, and enum values.

## Decision route appendix

<!-- api-docs-skills-parity:decision-routes:start -->

| Method | Route |
| --- | --- |
| `POST` | `/api/decisions` |

<!-- api-docs-skills-parity:decision-routes:end -->

## Definition Route Appendix

<!-- api-docs-skills-parity:llm-chat-definition-routes:start -->

| Method | Route |
| --- | --- |
| `GET` | `/api/llm-chats` |
| `POST` | `/api/llm-chats` |
| `GET` | `/api/llm-chats/provider-options` |
| `GET` | `/api/llm-chats/{definitionId}` |
| `PUT` | `/api/llm-chats/{definitionId}` |
| `POST` | `/api/llm-chats/{definitionId}/activate` |
| `POST` | `/api/llm-chats/{definitionId}/archive` |
| `POST` | `/api/llm-chats/{definitionId}/conversations` |
| `GET` | `/api/llm-chats/{definitionId}/editor` |
| `POST` | `/api/llm-chats/{definitionId}/suspend` |
<!-- api-docs-skills-parity:llm-chat-definition-routes:end -->

## Conversation Route Appendix

<!-- api-docs-skills-parity:llm-chat-conversation-routes:start -->

| Method | Route |
| --- | --- |
| `GET` | `/api/llm-conversations` |
| `GET` | `/api/llm-conversations/{conversationId}` |
| `POST` | `/api/llm-conversations/{conversationId}/active-turns/{turnId}/abandon` |
| `POST` | `/api/llm-conversations/{conversationId}/archive` |
| `PATCH` | `/api/llm-conversations/{conversationId}/title` |
| `POST` | `/api/llm-conversations/{conversationId}/turns` |
<!-- api-docs-skills-parity:llm-chat-conversation-routes:end -->

## Operation Route Appendix

<!-- api-docs-skills-parity:llm-chat-operation-routes:start -->

| Method | Route |
| --- | --- |
| `GET` | `/api/llm-chat-operations/{operationId}` |
| `POST` | `/api/llm-chat-operations/{operationId}/cancel` |
| `GET` | `/api/llm-chat-operations/{operationId}/events` |
| `POST` | `/api/llm-chat-operations/{operationId}/reconcile` |
<!-- api-docs-skills-parity:llm-chat-operation-routes:end -->

## Shared Simple Chat template routes

<!-- api-docs-skills-parity:shared-simple-chat-routes:start -->

| Method | Route |
| --- | --- |
| `GET` | `/api/shared-simple-chats/v1/templates` |
| `GET` | `/api/shared-simple-chats/v1/templates/{id}` |
| `GET` | `/api/shared-simple-chats/v1/templates/{id}/avatar` |
<!-- api-docs-skills-parity:shared-simple-chat-routes:end -->
