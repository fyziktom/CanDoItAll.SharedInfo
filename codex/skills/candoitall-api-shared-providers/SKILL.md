---
name: candoitall-api-shared-providers
description: Discover or invoke CanDoItAll shared providers, including version one OpenAI-compatible chat and images, version two machine assignments and imports, HTTP or Realtime voice, image edits and decisions.
---

# CanDoItAll Shared Providers API

For transfer tickets and attribution of prior project spend, see [local to team](../candoitall-local-to-team/SKILL.md).

Choose the interface by the requested operation and credential. A version one
publication and a version two assignment are independent. Restricting or
withdrawing one leaves the other unchanged.

## Contract and hosting

For Personal hosting check `GET /api/access/status` and the target's
`/openapi/v1.json` or `/swagger/v1/swagger.json`. Use the shared
[snapshot](../_candoitall-api-shared/references/candoitall-web.openapi.json) only when its
[provenance manifest](../_candoitall-api-shared/manifest.json) matches the target.

Shared hosting exposes a narrower surface. Confirm the deployment with its
operator. The provider routes require HTTPS, API authorization and
`WebHost__Collaboration__EnableSharedProviderApi=true` at startup. Use explicit
scopes on the bearer credential. Browser sign-in or a generic API grant alone
cannot access these routes. The general status and documentation routes may
be absent even on a working publisher.

Follow the [access rules](../_candoitall-api-shared/references/access-and-authentication.md).
Keep credentials out of URLs, prompts, screenshots and logs.

## Assigned services (version two)

Read the [assignment and invocation guide](references/assigned-services.md)
before managing or using media and text decision services. Only a configured
administrator session can change the assignments or consumer approvals.
Discovery and invocation use a registered machine with exact scopes and a
matching assignment. The ordinary `api` grant cannot substitute.

## Compatible clients (version one)

Use this interface for OpenAI-compatible chat, responses and image generation.
Manage version one publications, source registration and imports in the UI.

With authorization enabled, discovery uses `api.shared-providers.catalog.read`.
Invocation uses `api.shared-providers.invoke`. The Personal host's version one
policies also accept `api` where configured. HTTP token issuance requires
access management and a configured-administrator session.

### Discover and invoke

1. Read the native catalog for publication/model identities, availability, capabilities,
   thinking options and public prices. Use ETag/If-None-Match for conditional reads.
   Request the optional image-pricing representation as described in
   [the protocol reference](references/protocol.md#catalog-prices-and-capabilities)
   when those rates are needed.
2. Select the returned opaque routing model identifier (`providers[].models[].id`, starting
   `sp1.`) exactly. `displayName` is the upstream model name and must never be sent as
   `model`. Keep the publication/source identity when refreshing it.
3. Configure a compatible client endpoint at `/api/shared-providers/openai/v1`.
4. Invoke only a supported operation and supported model features.
   Read [protocol limits and failure handling](references/protocol.md) before constructing
   tools, reasoning, structured output, image, or streaming requests.
5. Inspect terminal status, usage completeness and errors. Do not retry an ambiguous
   inference automatically: it can duplicate provider work and cost. The native catalog
   fails with the general `errors` envelope (for example
   `shared-provider.catalog.unavailable`). The OpenAI-compatible routes use the OpenAI
   `error` object; branch on `error.code`.

Invocation may consume paid upstream resources. A catalog-read request does not authorize
an inference test. Respect the user's requested call and any stated budget.

## Prompt policy on shared requests

A publisher can inspect incoming requests on the `ProviderRelay` channel even
when the consumer has no active firewall. Keep a publisher refusal separate from
a consumer's earlier policy decision. Check the error code and the terminal event
for streams. Do not replay blocked content via another provider. For authorized
diagnostics, ask the publisher's administrator to check the rule and revision
in [firewall observations](../candoitall-api-prompt-firewall/SKILL.md).
Shared catalog and invoke permissions do not permit that inspection.
Relay rules cover publisher input. They cannot substitute for the consumer's
output checks. A caller-provided context reference cannot attest to a remote
project, principal or local decision approval. Retain the publisher request ID
for [delivery and cost reconciliation](references/protocol.md#streaming-and-failures).

### Attribution and history

Optional `CanDoItAll-Access-Context-Ref` and `CanDoItAll-Access-Context-Type` headers are
opaque correlation, never authorization. Type requires a reference. They are not
forwarded upstream. The publisher returns `CanDoItAll-Request-Id`; keep it with sanitized
failure evidence. Managed credential/caller identity is derived by the server.

History represents application-visible attempts, not every SDK/HTTP retry. Light mode
retains metadata; Detailed standalone content is bounded, redacted and encrypted.
Canonical content remains authorized by its owner. Do not infer a general history HTTP
API from the `api.provider-history.*` service/UI scopes.

## Source route appendix

<!-- api-docs-skills-parity:routes:start -->

| Method | Route |
| --- | --- |
| `POST` | `/api/shared-providers/openai/v1/chat/completions` |
| `POST` | `/api/shared-providers/openai/v1/images/generations` |
| `GET` | `/api/shared-providers/openai/v1/models` |
| `POST` | `/api/shared-providers/openai/v1/responses` |
| `GET` | `/api/shared-providers/v1/catalog` |
| `GET` | `/api/shared-providers/v2/catalog` |
| `HEAD` | `/api/shared-providers/v2/audio/transcriptions` |
| `POST` | `/api/shared-providers/v2/audio/transcriptions` |
| `HEAD` | `/api/shared-providers/v2/audio/speech` |
| `POST` | `/api/shared-providers/v2/audio/speech` |
| `HEAD` | `/api/shared-providers/v2/audio/realtime-speech` |
| `POST` | `/api/shared-providers/v2/audio/realtime-speech` |
| `HEAD` | `/api/shared-providers/v2/audio/realtime-transcriptions` |
| `POST` | `/api/shared-providers/v2/audio/realtime-transcriptions/sessions` |
| `POST` | `/api/shared-providers/v2/audio/realtime-transcriptions/sessions/{sessionId}/audio` |
| `HEAD` | `/api/shared-providers/v2/images/generations` |
| `POST` | `/api/shared-providers/v2/images/generations` |
| `HEAD` | `/api/shared-providers/v2/images/edits` |
| `POST` | `/api/shared-providers/v2/images/edits` |
| `HEAD` | `/api/shared-providers/v2/decisions` |
| `POST` | `/api/shared-providers/v2/decisions` |
<!-- api-docs-skills-parity:routes:end -->
