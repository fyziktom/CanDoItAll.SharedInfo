# CanDoItAll Web API Contract Support

This support package contains the generated OpenAPI snapshot and common access guidance
for the API skills. Use the live document when a target host has a different version.

## Current snapshot

- [Unmodified OpenAPI bytes](references/candoitall-web.openapi.json) and [provenance](manifest.json).
- CanDoItAll `development`, clean commit `97d7c6096c80390cd5c3a993cd64a8a2b09cce5f`.
- Source tree `84540b4b10dc6da23db8ecd98e17a5ca30e66982`. The manifest records the two dependency revisions, assembly hash and Linux runtime image.
- SDK 10.0.405 produced a portable Release publication. LinuxHeadless used runtime 10.0.14 and WindowsHeadless used 10.0.16.
- Development, synthetic InMemory state, McpToolHost worker policy. API, OpenAPI, Swagger, JWT, user authentication and access management were all enabled.
- Canonical `http://localhost:5032/` inside a network-none container, with no published ports.
- Both anonymous document routes agreed byte for byte per host at `2026-12-16T23:25:51Z`. Only the `servers` array differed across hosts.
- OpenAPI 3.1.1 contains **342 paths, 386 operations and 1,229 schemas**.
- The 4,824,306-byte export has SHA-256 `7F213D0E9F4E3EA758A240996993865DE18E08C4D1BBC238A8EF17D92E7D1B93`.

All December 3 paths and operations are unchanged. Account requests and details now
describe workforce linkage, recovery and federation. Workflow origins can include the
account authority and the project lifetime used for cost reporting. See the
[partner migration matrix](references/partner-api-migration.md) for client guidance.

The validator checks 25 route families and all 17 documented operation sets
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
   Never include passwords, hashes, signing keys, JWTs or private instance data.
5. If the user authorized publishing before commit, record the baseline commit and branch,
   `workingTreeClean: false`, a status fingerprint and a prominent limitation note.
6. Run the OpenAPI validator, SharedInfo validator and the current Codex skill validator
   for changed skills. Preview an exact package installation before refreshing installed copies.

```powershell
.\tools\validation\Test-CanDoItAllWebOpenApi.ps1
.\tools\validation\Test-SharedInfo.ps1
```
