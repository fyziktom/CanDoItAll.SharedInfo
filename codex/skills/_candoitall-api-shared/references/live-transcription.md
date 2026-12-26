# Live transcription for external clients

Confirm the recipient and obtain consent before sending microphone samples.
Recorded files use a separate multipart endpoint. Selecting a Realtime speaker
does not switch the microphone on.

## Reserve one recording

Use the same caller and issuing host throughout. Send an empty POST to the
appropriate path. Read `sessionId` and `expiresAtUtc`. Start the upload within
30 seconds. One session accepts one upload attempt.

| Target | Session path | Authorization when enabled |
| --- | --- | --- |
| Agent using its live microphone route | `/api/agents/{agentId}/voice/realtime/sessions` | `api.agents.execute`, access to this agent and voice permission |
| Direct provider | `/api/inference/{providerId}/realtime/sessions?model={model}` | `api.providers.invoke` and an enabled Realtime transcription model |
| Publisher | `/api/shared-providers/v2/audio/realtime-transcriptions/sessions` | Assigned machine with `api.shared-providers.v2.invoke` and current model and revision headers |

For the publisher, first HEAD the path without `/sessions` and require 204.
Keep `CanDoItAll-Shared-Model` and `CanDoItAll-Shared-Revision` on the HEAD,
reservation and upload. Use the opaque catalog ID as the model.

## Stream and finish

Remove any query from the session path and append `/{sessionId}/audio`.
POST `application/octet-stream` with 100 ms to 120 seconds of raw 24 kHz
mono signed 16-bit little-endian PCM. Send each 100 ms frame within ten
seconds. Do not include a WAV header or encoded MediaRecorder chunks.

The default JSON response gives final `text` and `model`. For live captions,
send `Accept: application/x-ndjson` on the audio POST. Use HTTP/2 with a duplex
client and proxies that stream both directions. Read UTF-8 lines concurrently
with the upload. Buffer across network chunks until each line is complete.
Inspect the response media type because buffered clients or older publishers
may supply only the completed transcript.

```jsonl
{"type":"partial","text":"Breakfast"}
{"type":"partial","text":"Breakfast starts"}
{"type":"final","text":"Breakfast starts at eight.","model":"example-model"}
```

Replace the preview on each `partial`. There may be none. Commit only a
complete `final` to an editable draft. Handle HTTP errors before streaming.
After streaming starts, discard previews on an `error` event, disconnection
before completion or missing final event, even after HTTP 200. Preserve typed
text and avoid sending a chat message. Stopping or losing access cannot
reverse provider charges. Never replay the audio automatically.
