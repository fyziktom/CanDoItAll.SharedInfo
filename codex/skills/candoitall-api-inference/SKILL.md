---
name: candoitall-api-inference
description: Use when selecting a CanDoItAll inference service, checking offline availability, discovering speakers or models, or sending direct chat, image, HTTP audio or Realtime dictation requests to a local provider profile through /api/inference.
---

# CanDoItAll direct inference

Use this API for an explicitly selected provider and operation. For a conversation
or an agent's configured routes use the corresponding engine API. Never retry a
denied engine request through a direct service. A publisher's machine endpoint
uses the [shared-provider protocol](../candoitall-api-shared-providers/SKILL.md).

## Select a service

1. Inspect `GET /api/access/status` and the live `/openapi/v1.json`. Use the
   [shared snapshot](../_candoitall-api-shared/references/candoitall-web.openapi.json)
   only for a host matching its [provenance](../_candoitall-api-shared/manifest.json).
   Follow the [access rules](../_candoitall-api-shared/references/access-and-authentication.md).
   With authorization enabled, direct options and execution require `api.providers.invoke`.
2. Read `GET /api/inference/options?operation=6` for ordinary speech or use the
   operation number below. Keep the exact `providerId`, `operation`, `model` and
   optional voice from one matching row. A model can occur on several rows when
   speakers have different readiness. The label is for display. An imported model
   uses its opaque routing ID. Preserve that ID through URL encoding.
3. Filter independently with `privateOnly` for trusted services, `hostOnly` for
   execution on the inference host, `withoutInternet` for verified independence
   from the public internet and `readyOnly` for observed readiness. Offline mode
   imposes the last two. A trusted LAN service can be usable offline while a
   trusted cloud service may need internet. The read uses cached observations.
4. Check the recipient and obtain permission for the requested operation and
   possible charges. Keep provider credentials on the server. Send only the
   approved payload. Preserve the draft if no eligible service remains.

## First use after installation

A new public OpenAI profile created by the installer uses the selected chat
model and the account's reported model inventory. A blank OpenAI Responses
editor can also prepare a draft after catalog loading. Review **Services**
and **Decisions** before saving. A model listing cannot establish billing
readiness, quota or permissions. Check recipient and cost before a paid test.

Inspect the operations enabled for this account. Chat, vision, image generation,
editing, transcription, Realtime speech and native decisions have separate
selections. The installer excludes retiring media models. Query both 6 and 12
before declaring speech unavailable. A workspace default speaker is only one
of the offered voices. Use each model's current list.

Initial workspace setup can select the available voice services when no
voice settings are saved. The microphone starts in after-stop mode. Choosing
Realtime speech output does not enable live microphone transmission.

A custom endpoint or an existing profile can have different selections.
Respect explicit restrictions and existing voice routes. Never turn on
additional services merely to make a client test pass.

## Invoke

Except where indicated, POST to `/api/inference/{providerId}` plus the suffix
below. Supply the exact enabled `model` in the body. Only live session creation
takes the model in the query. Use the live schema for supported options.

| Operation | Suffix | Input and result |
| --- | --- | --- |
| 1 | `/chat/completions` | JSON `model` and `prompt` for a single completion. The server controls roles. |
| 2 | `/images/analysis` | Multipart `model`, `prompt` and `image` files. Read `analysis`. |
| 3 | `/images/generations` | JSON `model`, `prompt` and supported image options. Read `data[].b64_json`. |
| 4 | `/images/edits` | Multipart as for analysis. Read `data[].b64_json`. |
| 5 | `/audio/transcriptions` | Multipart `model` and one complete `file`. Optional `language` and `response_format=json`. Read `text` and `model`. |
| 6 | `/audio/speech` | JSON `model`, `input` and `voice`. Only `wav` can be requested as `response_format`. Read binary audio. |
| 11 | `/realtime/sessions?model={model}` | Empty POST, then a single PCM upload. Follow the [live protocol](../_candoitall-api-shared/references/live-transcription.md). |
| 12 | `/audio/realtime-speech` | Same speech payload, with a Realtime model and its own speaker selection. Returns a complete audio file. |

Decision targets (9) use [the decision operation](../candoitall-api-llm-chats/SKILL.md#direct-decisions)
and its separate permissions. For image input send one to eight PNG, JPEG or
WebP files, at most 16 MiB combined. For transcription send a decodable file
with matching extension and media type, up to 25 MiB. Speech input is limited
to 4,096 UTF-16 characters. Omit `voice` only for a server-selected Voice HTTP
speaker. Disclose generated speech to listeners.

## Check or discover

A provider manager with `api.providers.manage` can use the following POSTs
under `/api/agents/providers/{providerId}`.

- `/availability-checks` takes `operation`, `model` and optional `variant`
  such as a speaker. It checks the saved service without requesting inference.
- `/model-discoveries` takes `expectedConcurrencyToken` from the saved editor.
  Inspect `status` and `checkedAtUtc` before using `models` or
  `speechModels[].voices`. A partial speaker inventory tells you nothing
  about missing transcription models. Discovery grants no access. On 409
  reread the profile and reconcile the revision before a new request.

On a policy denial or a changed selection stop and show the relevant failure.
After interrupted delivery or a provider error check the operation history.
The provider may already have billed the work. Do not automatically repeat it.

## Source route appendix

<!-- api-docs-skills-parity:routes:start -->

| Method | Route |
| --- | --- |
| `GET` | `/api/inference/options` |
| `POST` | `/api/inference/{providerId}/chat/completions` |
| `POST` | `/api/inference/{providerId}/images/analysis` |
| `POST` | `/api/inference/{providerId}/images/generations` |
| `POST` | `/api/inference/{providerId}/images/edits` |
| `POST` | `/api/inference/{providerId}/audio/transcriptions` |
| `POST` | `/api/inference/{providerId}/audio/speech` |
| `POST` | `/api/inference/{providerId}/audio/realtime-speech` |
| `POST` | `/api/inference/{providerId}/realtime/sessions` |
| `POST` | `/api/inference/{providerId}/realtime/sessions/{sessionId}/audio` |
<!-- api-docs-skills-parity:routes:end -->
