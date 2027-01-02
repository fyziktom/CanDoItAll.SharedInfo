# Codex Asset Standard

## Source Layout

```text
codex/
  agents/
  architecture-review/
  csharp-architecture/
  plugins/
  skills/
  marketplace.json
```

Only reusable, maintained assets belong here. Product task bundles, screenshots, runner
state, proof logs, app templates, and product-only skills remain in their owning
repositories.

## Development Resource Policy

Codex instructions and execution bundles follow
[development build and fixture reuse](dotnet.md#development-build-and-fixture-reuse):
standard Debug/Release outputs, serialized conflicting builds, useful dotnetwatch UI
iteration, and reusable explicitly isolated test fixtures. Never require a new build
configuration/output tree or Docker stack merely because a bundle or stage starts.
Record a concrete test reason and cleanup for any dedicated temporary fixture. Historical
execution commands do not override this current policy.

## Skills

- Each discoverable skill folder contains `SKILL.md` with only `name` and `description`
  frontmatter.
- Folder and skill names use lower-case hyphenated names.
- Keep the main instructions concise and put conditional detail under `references`.
- Put deterministic helpers under `scripts` and output resources under `assets`.
- Keep every skill self-contained after installation into a flat Codex skills directory.
- Validate changed skills with the current Codex skill validator.

The installer discovers nested source groups but installs each skill by its package name.
It refuses duplicate names and does not overwrite existing installations without
`-Force`. Use `-PackageName` for an exact, reviewable subset; include any underscore
support package required by a selected skill.

Use `apply-candoitall-shared-standards` as the entry skill when working in a CanDoItAll
repository. It locates SharedInfo without a fixed machine path and routes the task to the
smallest relevant set of canonical documents and templates. The skill summarizes
invariants but does not replace the repository documents.

## Shared API Contracts

- Keep one generated CanDoItAll OpenAPI snapshot per independently exposed
  contract in [the shared support package](../../codex/skills/_candoitall-api-shared/README.md).
  Keep Personal and Shared private routes separate. A combined document would
  advertise operations unavailable to the caller.
- Generate the snapshot from a clean product-repository commit and record the commit,
  runtime document paths, environment, SHA-256, OpenAPI version, and path, operation, and
  schema counts.
- If an authorized implementation must be published before it is committed, record the
  baseline commit, branch, `workingTreeClean: false`, and a prominent limitation note in
  both the manifest and support README. Never describe that capture as commit-clean.
- Capture Personal from the canonical development URL. Compare its two anonymous
  document routes byte for byte. Capture the Shared private document from
  `/api/collaboration/openapi/v1.json` on an isolated HTTPS loopback host with
  a registered ordinary account granted only `api.collaboration.read`. Retain
  its actual temporary server URL in both artifact and manifest. Never direct
  clients to that port. Validate the bearer requirement on every private operation.
- Record route-family counts that account for every documented path and operation.
- Record the API exposure configuration alongside provenance. Capture the supported
  surface with JWT, user authentication and access management enabled so conditional
  account/session routes and bearer security metadata are included. Keep signing keys,
  passwords and hashes out of the snapshot and manifest; use isolated synthetic credentials.
- Link each web API skill to the snapshot and provenance manifest for its
  hosting mode. Validate both contracts and their skill route tables in CI.
- Treat a target host's live OpenAPI document as authoritative when its version differs
  from the recorded snapshot.
- Update the snapshot, API-skill guidance, provenance, and validation together when the
  web API contract changes.
- Write API skills with the terms of the [API domain glossary](../architecture/candoitall-api-domain-glossary.md)
  and rely on the snapshot's operation and schema descriptions for field-level detail; a skill
  adds workflow guidance and must not restate or contradict the generated contract.

## Agents

Reusable agent profiles are source material. Copy only the profiles a target repository
needs into that repository's `.codex/agents` folder. A profile must state whether it is
read-only and must not claim to be read-only while allowing edits.

## Plugins

- Every plugin contains `.codex-plugin/plugin.json`.
- Companion `.mcp.json`, `.app.json`, `skills`, or assets exist only when the manifest
  declares them.
- Plugins must launch implementations from the repository that owns the implementation;
  do not duplicate MCP source here.
- Portable launchers derive sibling repository paths and fail with actionable messages.
- `codex/marketplace.json` is the repository marketplace catalog.

## Migration Provenance

The initial development/architecture/API skill set and Components plugin were mirrored
from `CanDoItAll`. Their obsolete source mirrors under `CanDoItAll/codex` and
`CanDoItAll/plugins` were removed after the shared packages were validated; product-owned
runtime templates and execution evidence remain in `CanDoItAll`. The CFO skill set was
mirrored from `CanDoItAll.Economy`, which remains unchanged until a separate cleanup phase
is approved.
