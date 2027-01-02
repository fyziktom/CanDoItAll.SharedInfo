# CanDoItAll.SharedInfo

[![CI](https://github.com/fyziktom/CanDoItAll.SharedInfo/actions/workflows/ci.yml/badge.svg?branch=main&event=push)](https://github.com/fyziktom/CanDoItAll.SharedInfo/actions/workflows/ci.yml)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

The source of truth for conventions and cross-repository developer assets shared by the
CanDoItAll repository family.

This repository is deliberately separate from product source. Changes are prepared and
reviewed here first; adoption in sibling repositories is a later, explicit operation.

For **0.6.1-beta.1**, see the [integration guide](docs/inventory/2026-12-27-beta-0.6.1.md)
for the application and library versions, a packaging preview and the HTTP
client changes. The [API support package](codex/skills/_candoitall-api-shared/README.md)
records the application revision used to generate the current contract.

## What Lives Here

| Area | Purpose |
|---|---|
| [`docs/standards`](docs/standards) | Canonical repository, documentation, licensing, Git, .NET, Docker, tooling, NuGet, and Codex conventions |
| [`docs/inventory`](docs/inventory) | Evidence-backed snapshots of the repository family |
| [`templates/repository`](templates/repository) | Copy-ready starting points for repository-owned files |
| [`tools`](tools) | Cross-repository discovery, installation, packaging orchestration, and validation |
| [`config/repositories.json`](config/repositories.json) | Machine-readable repository catalog and shared entry-point contracts |
| [`codex/skills`](codex/skills) | Maintained reusable Codex skills |
| [`codex/agents`](codex/agents) | Optional reusable Codex agent profiles |
| [`codex/plugins`](codex/plugins) | Maintained Codex plugin sources |
| [`codex/marketplace.json`](codex/marketplace.json) | Repository marketplace catalog for the shared plugins |

For HTTP clients, choose the [API contract for the target host](codex/README.md#api-contract-support).
The [Collaboration skill](codex/skills/candoitall-api-collaboration/SKILL.md)
covers private direct and group messaging on Shared workspaces.

## Operating Model

1. Record a convention in `docs/standards`.
2. Provide a template when repositories need a concrete file.
3. Put executable cross-repository behavior in the appropriate `tools/<area>` folder.
4. Validate this repository.
5. Review the proposed standard.
6. Update sibling repositories only in a separately authorized adoption phase.

Repository-specific implementation remains in the repository that owns it. For example,
each NuGet-producing repository owns
`tools/deployment/nugets/Build-NuGets.ps1`; this repository owns the compatible template
and the orchestrator that calls all such entry points.

## Quick Checks

Inspect the current sibling-repository state without changing it:

```powershell
.\tools\inventory\Get-CanDoItAllRepositoryInventory.ps1
```

Preview a coordinated NuGet build:

```powershell
.\tools\deployment\nugets\Invoke-CanDoItAllNuGetBuilds.ps1 -WhatIf
```

Validate this repository:

```powershell
.\tools\validation\Test-SharedInfo.ps1
```

GitHub CI runs this validation, including the OpenAPI/skill route parity and NuGet
orchestration regression checks, plus the task-updater tests on pull requests,
pushes to `development` and `main`, and manual dispatches.

Preview installation of the maintained Codex skills:

```powershell
.\tools\install\codex\Install-CodexSkills.ps1 -WhatIf
```

Preview one exact package without touching unrelated installed skills:

```powershell
.\tools\install\codex\Install-CodexSkills.ps1 `
    -PackageName apply-candoitall-shared-standards `
    -WhatIf
```

Validate a repository's Docker/Compose baseline without starting containers:

```powershell
.\tools\validation\Test-DockerConventions.ps1 -RepositoryPath ..\CanDoItAll.Ledger
```

See [`docs/architecture/source-of-truth.md`](docs/architecture/source-of-truth.md) for
ownership boundaries, [`docs/architecture/candoitall-owner-contracts.md`](docs/architecture/candoitall-owner-contracts.md)
for the CanDoItAll product's owner map and the contracts that UI and integration work must
use, the [API documentation standard](docs/standards/api-documentation.md) and the
[API domain glossary](docs/architecture/candoitall-api-domain-glossary.md) for HTTP API
descriptions and vocabulary, and [`docs/inventory/2026-07-24-baseline.md`](docs/inventory/2026-07-24-baseline.md)
for the initial consolidation evidence. The
[`Docker baseline`](docs/inventory/2026-07-24-docker-baseline.md) records current
container usage and adoption dependencies.

## License

SharedInfo uses the [MIT License](LICENSE).

Third-party copyrights and license notices must remain accurate whenever a repository
vendors, wraps, or redistributes external material. See the
[licensing and third-party notices standard](docs/standards/licensing.md).
