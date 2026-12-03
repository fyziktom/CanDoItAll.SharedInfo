# CanDoItAll Web API Contract Support

This support package contains the generated OpenAPI snapshot and common access guidance
for the API skills. Use the live document when a target host has a different version.

## Current snapshot

- [Unmodified OpenAPI bytes](references/candoitall-web.openapi.json) and [provenance](manifest.json).
- CanDoItAll `development`, clean commit `ce032b45192a1932a087e80261eca156233efd54`.
- Source tree `ea11bfe7d876bd01759a30f21466a1066f52ccb2`. The manifest records the dependency commits, archive hashes and image digest.
- The release candidate `ffadce002f6d37bfeca9caa802ed471020510d09` shares the application sources, build inputs and dependency pins of the captured revision.
- All three source contexts are exact Git archives. The maintained Dockerfile build stage
  published with SDK 10.0.403 and runtime 10.0.14.
- Release LinuxHeadless and WindowsHeadless, Development, synthetic InMemory state, McpToolHost worker policy.
- API, OpenAPI, Swagger, JWT, user authentication and access management all enabled.
- Canonical `http://localhost:5032/` inside a network-none container, with no published ports.
- Both anonymous document routes agree byte for byte on each platform. The canonical capture was taken at `2026-12-03T20:34:06Z`.
- OpenAPI 3.1.1 contains **342 paths, 386 operations and 1,227 schemas**.
- The 4,814,300-byte export has SHA-256 `6D01D61FB0144009D0D4269966BF120B29B6238CFDFD7CCC7DE6898BF9DE1F2A`.

Since the November 26 snapshot, all 385 earlier operations are present. A new read
lists previous teams for a process definition and project scope. Launch checks and
launches now support reusing a previous team and explicitly requesting a managed HR
review. See [process team selection](../candoitall-api-processes/SKILL.md#choose-a-team-and-review-mode)
and the [partner migration matrix](references/partner-api-migration.md).

The Linux host used an isolated SDK container. The Windows host served the same
portable Release publication on a separate loopback listener. Comparing the parsed
documents found one difference, the `servers` array containing each host's URL.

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
