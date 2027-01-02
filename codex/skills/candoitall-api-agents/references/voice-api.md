# Public voice API

Voice requests transcribe or synthesize without starting agent execution.
With authorization enabled, use `api.agents.execute` and check access to the
selected agent. Workspace calls to explicit provider services also require
`api.providers.invoke`. Keep tokens server-side and never pass upstream keys.

## Choose the route

- `POST /api/agents/{agentId}/voice/transcriptions` uses the agent's file
  route. Use `/api/agents/voice/transcriptions` for workspace recordings.
- For an agent with a live microphone reserve a [Realtime session](../../_candoitall-api-shared/references/live-transcription.md).
  A file route may use a different provider or be disabled.
- `POST /api/agents/voice/speech` takes an optional `agentId`. Supplying
  the ID applies that agent's speech route and voice permission.
- [Direct provider audio](../../candoitall-api-inference/SKILL.md#invoke)
  has a different payload and scope. It does not inherit the agent's controls.

## Agent settings

Editors with `api.agents.write` can read
`GET /api/agents/{agentId}/inference-options?operation=6` for HTTP speech or
operation 12 for Realtime speech. Operations 5 and 11 identify ordinary and live
transcription. Select only the model's offered `voices` for synthesis.
Imported services are limited to the approved assignment. For native Voice HTTP
a server can choose the voice. Do not assume a common speaker list across models.

Preserve `voiceAccess` when editing the whole agent form.
`canUseVoiceMode=false` blocks all three routes while retaining selections.
Omitting `routing` preserves existing routes. Supplying `{}` resets them to
workspace defaults. A replacement uses `schemaVersion: 1` with optional
`microphone`, `files` and `speech`. An omitted route inherits the workspace.
Use `{"isEnabled":false}` to disable an individual route. An enabled route
selects a `providerProfileId` and `driverKind` (0 OpenAI HTTP, 1 Voice HTTP,
2 OpenAI Realtime). Files require HTTP. An empty `model` follows the service
default. Pin the exact model only when the user intends to keep it.

`routing.autoSendRecording` controls completed microphone transcripts. Null
or omission within a supplied routing object inherits the workspace preference.
False keeps a draft for review. Workspace `AgentVoiceSettings.autoSendRecording`
defaults to false. Automatic sending requires an unchanged empty composer
and no review requirement. [Simple Chat dictation](../../candoitall-api-llm-chats/SKILL.md#dictation)
uses its own definition preference.

## Transcription

`POST /api/agents/voice/transcriptions` accepts `multipart/form-data` with either
one `file` or 1–12 repeated `chunks` parts in transcription order. Each chunk must
be an independently decodable audio file. Arbitrary encoded-stream fragments are
not independent files. Do not mix fields or send extra text fields, duplicate
`file` parts, or empty files.

For a single browser recording, wait for the final MediaRecorder event, combine
all data events in order and submit the resulting recording as one `file`.
Reserve repeated `chunks` for distinct complete recordings. Inspect the inline
multipart body of this operation when generating a client.

The combined audio limit is 25 MiB (26,214,400 bytes); the entire request allows
another 64 KiB for multipart overhead. Supply matching extensions and media types:

| Extension | Media type |
| --- | --- |
| `.mp3`, `.mpga` | `audio/mpeg`, `audio/mp3` |
| `.mpeg` | `audio/mpeg`, `video/mpeg` |
| `.mp4` | `audio/mp4`, `video/mp4` |
| `.m4a` | `audio/mp4`, `audio/x-m4a` |
| `.wav` | `audio/wav`, `audio/x-wav`, `audio/wave` |
| `.webm` | `audio/webm`, `video/webm` |

Media-type parameters are accepted. Do not use an HTTP client's default
`application/octet-stream` for the audio part. Uploaded filenames are replaced
with generated names before dispatch. The provider validates audio decoding.

Success is JSON `{text, model}`. Chunks are sent sequentially. Trimmed transcripts
are joined by line breaks. Eligibility is checked again during execution. A later
failure withholds the entire transcript. Earlier provider calls may already have
incurred cost. Let users edit
the transcript before treating it as their instruction. Text-only workflows should
submit the text directly without microphone permission or transcription.

## Speech

`POST /api/agents/voice/speech` accepts JSON, for example:

```json
{"text":"Breakfast is served from seven to ten."}
```

The text must be nonblank and at most 4,096 UTF-16 characters; the complete JSON
body is limited to 64 KiB. Optional `agentId` selects an existing non-template
agent's voice permission and preference. It neither executes the agent nor reads
its conversations. Omitting it uses workspace-level speech. `Guid.Empty` is invalid.

Optional `voiceId` can override an inherited preference. A dedicated agent
speech route requires its configured speaker. The existing speech preprocessor can
omit technical identifiers and include an omission notice. A
[SpeechSynthesis output rule](../../candoitall-api-prompt-firewall/references/rules.md#output-controls)
can inspect this prepared text before any speech transfer. A revoked permission,
changed setting or policy denial can also prevent release after a paid transfer.

The selected speech route chooses the model and format. Success is raw audio bytes with a
validated playback type. Expect `audio/mpeg` for MP3, `audio/ogg; codecs=opus`
for Opus, `audio/aac` for AAC and `audio/flac` for FLAC. Both WAV and raw 24 kHz
mono PCM settings return a WAV container as `audio/wav`. Never wrap this response
again or treat it as raw PCM. Disclose AI-generated speech to listeners.

## Settings, failures and lifecycle

Manage enabled services in **Providers**. Set workspace routes in
**Agents → Voice defaults** or follow the [workflow settings protocol](../../candoitall-api-workflows/SKILL.md#workspace-voice-settings).
An agent may have explicit services while the corresponding workspace
operation is disabled. Preserve separate local and remote destinations.

| Status / `errors[].code` | Action |
| --- | --- |
| 400 `agents.voice-input-invalid` | Correct the documented fields, limits or declared audio format. |
| 401 / 403 | Establish valid execute authority; do not broaden grants automatically. |
| 403 `agents.voice-access-denied` | Check voice access, current settings and policy. Do not reroute denied text. |
| 404 `agents.voice-agent-not-found` | Select an existing non-template agent. |
| 409 `agents.voice-disabled` | Review the intended agent or workspace route. |
| 409 `agents.voice-capability-unavailable` | Check the selected service, protocol and model for this operation. |
| 429 `agents.voice-capacity` | Audio input capacity is exhausted. Wait for available capacity before a new upload. |
| 503 `agents.voice-provider-unavailable` | Check provider health, configuration and payload format. Empty, nonaudio or mismatched responses can fail after paid work. |

Framework body-size, content-type and binding rejections may return 400, 413 or 415
without this voice-specific envelope. Handle HTTP status first. For oversized
uploads the server can reject early; a streaming client may observe connection
termination while still sending. `Expect: 100-continue` allows a client to receive
the early size rejection before uploading the body.

Cancellation propagates to the provider and stops remaining chunks. It cannot
undo work already accepted by a provider. There are no automatic retries, durable
voice assets or agent-run IDs from these routes. Successful responses are
`Cache-Control: no-store`; multipart binding may use temporary request-lifetime
files. Provider retention follows its configured policy. Offer an explicit retry
after diagnosis and preserve user-entered text on voice errors.
