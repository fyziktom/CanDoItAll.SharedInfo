# CanDoItAll Web API Contract Support

This support package contains the generated OpenAPI snapshot and common access guidance
for the API skills. Use the live document when a target host has a different version.

## Current snapshot

- [Unmodified OpenAPI bytes](references/candoitall-web.openapi.json) and [provenance](manifest.json).
- CanDoItAll `codex/prompt-firewall-api`, clean commit `a88452be4abe6025b681a2138dc24c078864dd16`.
- Source tree `657c4c6fd19312dd861ac2b307a0b21899c2647f`. The manifest records the two dependency revisions, assembly hash and Linux runtime image.
- SDK 11.0.101 produced a portable Release publication. LinuxHeadless and WindowsHeadless used runtime 11.0.1.
- Development, synthetic InMemory state, McpToolHost worker policy. API, OpenAPI, Swagger, JWT, user authentication and access management were enabled. The separate prompt firewall management window was closed.
- Canonical `http://localhost:5032` inside a network-none container, with no published ports.
- Both anonymous document routes agreed byte for byte per host at `2026-12-22T19:47:25Z`. Only the `servers` array differed across hosts.
- OpenAPI 3.2.0 contains **360 paths, 408 operations and 1,297 schemas**.
- The 4,989,995-byte export has SHA-256 `5200AB26FCA62F69C64C4AB20F8685D83A69AC7B44BE8B99F3F9913303BEF6B0`.

The December 22 snapshot retains all December 16 method and path pairs, including
operation IDs where supplied. It adds prompt firewall management, prompt history,
private test suites, experiments and standalone decision inference. See the
[partner migration matrix](references/partner-api-migration.md) for client guidance.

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
