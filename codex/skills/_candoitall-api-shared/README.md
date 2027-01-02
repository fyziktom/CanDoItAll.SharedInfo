# CanDoItAll Web API Contract Support

Use the document for the target hosting mode. Both snapshots identify API
version `1.0.0`. The manifests record the actual source and exposure settings.
Use the target's live document when its version or settings differ.

Both captures used CanDoItAll `development` commit `89bdf4b297ccccc66fdbdacbdb139c94af7a330f`,
tree `7fc1a01f787b9c830e2c8dd1cc35801283d2cd42`. The subsequent change through
`adcb9e78a7e3ed2e379e9b45df415a7c37116bb4` affected only test classification.
The manifests record the matching Release assembly and both dependency revisions.

## Shared private conversations

- [Private OpenAPI bytes](references/candoitall-collaboration.openapi.json) and [provenance](collaboration-manifest.json).
- One authenticated route family with **12 paths, 14 operations and 28 schemas**.
- Captured at `2027-01-02T03:20:03Z` on an isolated Windows HTTPS host in Production
  with PostgreSQL 18.6. Use the deployment's HTTPS origin. The recorded port is temporary.
- Discovery requires `GET /api/collaboration/openapi/v1.json` with a registered
  ordinary user session and `api.collaboration.read`. Shared mode omits general
  Swagger, the two Personal document routes and `/api/access/status`.
- Follow the [Collaboration skill](../candoitall-api-collaboration/SKILL.md) and
  [client examples](../candoitall-api-collaboration/references/private-conversations.md)
  for the grant matrix, invitations, retry receipts and event replay.

## Personal business API

- [Unmodified OpenAPI bytes](references/candoitall-web.openapi.json) and [provenance](manifest.json).
- SDK 11.0.101 produced a portable Release publication. LinuxInteractive and WindowsInteractive used runtime 11.0.1.
- Development, synthetic InMemory state, McpToolHost worker policy. API, OpenAPI, Swagger, JWT, user authentication and access management were enabled. The separate prompt firewall management window was closed.
- Canonical `http://localhost:5032` inside a network-none container, with no published ports. Windows used `http://127.0.0.1:65504`.
- Captured at `2027-01-02T03:19:59Z`. Both anonymous document routes agreed byte for byte per host. Only the servers array differed across hosts.
- OpenAPI 3.2.0 contains **390 paths, 446 operations and 1,345 schemas**.
- All method, path and operation ID combinations match the preceding `d0df69ef`
  snapshot. Review [Simple Chat dictation](../candoitall-api-llm-chats/SKILL.md#dictation),
  [voice routing](../candoitall-api-agents/references/voice-api.md#agent-settings)
  and [session handling](references/partner-api-migration.md#private-conversations-and-dictation).

The 0.6.1-beta.1 contract keeps all 386 method and path pairs from SharedInfo
`759c2d9` and their IDs where supplied. The 60 additions include
[decisions](../candoitall-api-llm-chats/SKILL.md#direct-decisions), [prompt controls](../candoitall-api-prompt-firewall/SKILL.md),
[experiments](../candoitall-api-prompt-gallery/SKILL.md#private-experiments),
[direct inference](../candoitall-api-inference/SKILL.md),
[agent voice](../candoitall-api-agents/references/voice-api.md), provider
discovery and [assigned services](../candoitall-api-shared-providers/references/assigned-services.md).
Review the [migration matrix](references/partner-api-migration.md) before
updating permissions, generated clients and settings writes.

The validator checks 28 route families and all 21 documented operation sets
against the export and skill appendices. The snapshot includes Development
diagnostics and the account routes enabled by this host configuration.

## Access and usage

Read [access, sessions and capabilities](references/access-and-authentication.md) before
choosing credentials or interpreting disabled surfaces. Personal OpenAPI documents and Swagger UI
are anonymous when enabled. `Api:SwaggerUiEnabled=false` disables only the UI;
`Api:OpenApiEnabled=false` disables both documents and UI. Use HTTPS Swagger **Authorize**
with a raw JWT to invoke protected operations. API capability checks still apply.

Use the snapshot when the target matches the recorded commit and exposure configuration.
Otherwise its live document is authoritative. Never infer HTTP administration from `api`,
legacy `api.tokens.issue`, a claimed role or an administrator-looking subject.

Before repeating an inference, check the
[operation-specific recovery rules](references/conditional-operations.md#prompt-firewall-and-experiments).
A [direct decision](../candoitall-api-llm-chats/SKILL.md#direct-decisions)
can retain a claim without retaining an answer. A firewall
[publication](../candoitall-api-prompt-firewall/SKILL.md#publish-and-verify)
can return a previously committed revision. A voice request can incur costs even
when [the client receives no audio or transcript](../candoitall-api-agents/references/voice-api.md).

The installer includes underscore support packages by default. For an exact API-skill
subset, include `_candoitall-api-shared` with the desired skill packages.

## Refresh Personal

1. Build the intended clean product commit and record dependency pins. Use a Release
   publication (`UseAppHost=false`), not development build output with machine-specific
   static-asset paths.
2. Start an isolated Development capture host on canonical `http://localhost:5032` with
   the exposure settings above, private temporary state and synthetic credentials. Use
   the reported runtime profile for the current OS and `CanDoItAllMcpLaneKind=McpToolHost`.
   If the workstation port is occupied, use a network-none container with that URL in its
   own namespace; disposable readers can join that namespace. Do not change operator hosts
   or relabel a capture from another port.
3. Fetch both document routes anonymously and compare their bytes. Check the same
   publication on a free Windows loopback port; allow only the `servers` difference.
4. Replace the generated artifact. Update source/configuration provenance, hashes, counts,
   route families, documented operation sets, related skill appendices and migration guidance.
   Keep the firewall management window closed. Never export a live access deadline,
   passwords, credential hashes, signing keys, JWTs or private instance data.
5. If the user authorized publishing before commit, record the baseline commit and branch,
   `workingTreeClean: false`, a status fingerprint and a prominent limitation note.
6. Run the OpenAPI validator, SharedInfo validator and the current Codex skill validator
   for changed skills. Preview an exact package installation before refreshing installed copies.

## Refresh Shared

1. Use the same Release assembly on an isolated Shared HTTPS host with temporary
   PostgreSQL and the [required settings](references/access-and-authentication.md#shared-private-conversations).
   Provision a synthetic ordinary account with only `api.collaboration.read`.
2. Confirm anonymous discovery is denied and the general document is absent.
   Fetch the private document using the account bearer header. Preserve only the
   response body. Never export credentials, request headers or workspace data.
3. Update `collaboration-manifest.json` and the [route index](../candoitall-api-collaboration/references/private-conversations.md#route-index).
   Check receipt recovery, history visibility after acceptance and event replay
   against the target version. Validate both contracts before publishing.

```powershell
.\tools\validation\Test-CanDoItAllWebOpenApi.ps1
.\tools\validation\Test-CanDoItAllWebOpenApi.ps1 -Surface Collaboration
.\tools\validation\Test-SharedInfo.ps1
```
