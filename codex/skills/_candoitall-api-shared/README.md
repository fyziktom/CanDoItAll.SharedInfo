# CanDoItAll Web API Contract Support

This support package contains the generated OpenAPI snapshot and common access guidance
for the API skills. Use the live document when a target host has a different version.

## Current snapshot

- [Unmodified OpenAPI bytes](references/candoitall-web.openapi.json) and [provenance](manifest.json).
- CanDoItAll `codex/firewall-decision-review`, clean commit `2ff384ffad13cfc7dd317565696155abbc8119a6`.
- Source tree `a61065d93db24e7c55de88a08ea5f0e3e36c29dd`. The manifest records both dependency revisions, assembly hash and Linux runtime image.
- SDK 11.0.101 produced a portable Release publication. LinuxInteractive and WindowsInteractive used runtime 11.0.1.
- Development, synthetic InMemory state, McpToolHost worker policy. API, OpenAPI, Swagger, JWT, user authentication and access management were enabled. The separate prompt firewall management window was closed.
- Canonical `http://localhost:5032` inside a network-none container, with no published ports. Windows used `http://127.0.0.1:61042`.
- Both anonymous document routes agreed byte for byte per host at `2026-12-24T01:18:33Z`. Only the `servers` array differed across hosts.
- OpenAPI 3.2.0 contains **362 paths, 410 operations and 1,309 schemas**.
- The 5,018,082-byte export has SHA-256 `7711E24E04D8529F056D0ED74E732B4D50D2578EBF715D37463273ECE843573A`.

The current snapshot retains the December 22 method and path pairs and their
operation IDs where supplied. It adds expired firewall host discovery and
inspection effects. Check the [partner migration matrix](references/partner-api-migration.md)
for request validation, output controls, decision recovery and voice changes.

The validator checks 27 route families and all 20 documented operation sets
against the export and skill appendices. The snapshot includes Development
diagnostics and the account routes enabled by this host configuration.

## Access and usage

Read [access, sessions and capabilities](references/access-and-authentication.md) before
choosing credentials or interpreting disabled surfaces. OpenAPI documents and Swagger UI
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

## Refresh

1. Build the intended clean product commit and record dependency pins. Use a Release
   publication (`UseAppHost=false`), not development build output with machine-specific
   static-asset paths.
2. Start an isolated Development capture host on canonical `http://localhost:5032` with
   the exposure settings above, private temporary state and synthetic credentials. Use
   the supported headless profile for the current OS and `CanDoItAllMcpLaneKind=McpToolHost`.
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

```powershell
.\tools\validation\Test-CanDoItAllWebOpenApi.ps1
.\tools\validation\Test-SharedInfo.ps1
```
