# Assigned services (version two)

Use the publisher's version two API when a caller needs an explicit assignment
for media or decisions. Shared templates, version one publications and local
provider profiles have separate identities. A source connection exists before
the import approval. Never republish an imported provider.

## Publisher

1. Enable each intended operation, model and synthesis voice on a local profile.
   Issue a managed machine credential with `api.shared-providers.catalog.read`
   for discovery and `api.shared-providers.v2.invoke` for execution. Keep the
   secret in the consumer's secret store. Use its registration ID in grants.
2. With an administrator session and enabled access management, read
   `GET /api/access/shared-providers/{id}/media` for that provider. Check
   `legacySharingActive`. If version one is active, review its independent
   exposure. Set `acceptLegacySharing` only after explicit acknowledgment.
3. PUT to the same path with the original `providerRevision` and
   `publicationRevision`, the acknowledgment and the entire intended
   `grants` array. Preserve unrelated machines. An empty array revokes all
   version two grants. Each grant uses `credentialId` and `services`.
   Each service has an operation name, exact local `models`, one selected
   `defaultModel` and explicit `voices` for synthesis or `[]` for other
   operations. Read back the result. Reconcile 409 before another write.

## Consumer

1. Configure the source in **Settings → Remote instances**. With a consumer
   administrator session read `GET /api/access/shared-sources/{id}/media` for
   the verified source. Review identity, publication, revision, operations,
   models, default and speakers. A trusted publisher may still require internet.
2. PUT to that path with the original `sourceRevision`, `importRevision`
   (null for creation), `publicationId`, public `revision`, `defaultModel`
   and `enabled` services. Use the assigned opaque IDs in model and default
   selections. For decisions also review the offered `decisionProtocol`.
   An empty `enabled` removes approval. New offers require review. Do not
   expand permissions or change providers when an assignment disappears.
3. Keep the returned local `providerId` for agents and workflows. Direct apps
   on this instance use the local [inference API](../../candoitall-api-inference/SKILL.md).
   They must never receive the publisher's credential.

## Machine calling the publisher directly

Use `GET /api/shared-providers/v2/catalog` with the exact catalog scope.
Keep caches and ETags separate per source and credential. A 304 reuses that
credential's representation. Verify `sourceInstanceId`. Pick a matching
`publications[].services[]` row and copy the exact routing ID from `models`.
The `modelNames` values are display labels.

With the exact invocation scope send `CanDoItAll-Shared-Model` and
`CanDoItAll-Shared-Revision` (publication's `revision`) on **every** request.
HEAD the operation under `/api/shared-providers/v2` without a payload. Require
204 before any upload. This checks permission without running inference.
For ordinary POSTs keep the same path and include the matching opaque `model`
in the payload. Authorization can change after HEAD.

| Assigned operation | Suffix | POST |
| --- | --- | --- |
| `TranscribeSpeech` | `/audio/transcriptions` | Multipart with one complete `file`, `model` and optional `language`. |
| `SynthesizeSpeech` | `/audio/speech` | JSON `model`, `input`, assigned `voice` and optional `response_format` of `wav`. |
| `SynthesizeRealtimeSpeech` | `/audio/realtime-speech` | Same fields with the Realtime assignment. Returns a WAV file. |
| `TranscribeRealtimeSpeech` | `/audio/realtime-transcriptions` | Append `/sessions` for reservation, then follow the [live protocol](../../_candoitall-api-shared/references/live-transcription.md). The upload accepts optional `CanDoItAll-Voice-Language`. |
| `GenerateImage` | `/images/generations` | JSON with `model`, `prompt` and supported image options. |
| `EditImage` | `/images/edits` | Multipart `model`, `prompt` and `image` files. |
| `Decide` | `/decisions` | Text-only JSON with a fresh UUID `requestId` per intent, `model`, published `protocol`, `input` and `questions`. |

A decision grant requires exactly one native protocol per model (0 Ollama,
1 OpenAI). Keep the same request ID for reconciliation. Reuse returns 409
without answer replay. On 409 also check the publication and assignment.
A policy check can prevent the release of a paid result. Treat interrupted
streams, missing final events or ambiguous delivery as incomplete. Stop before
rerouting or repeating work. Review 429 limits and keep the last approved
import while discovery is unavailable.
