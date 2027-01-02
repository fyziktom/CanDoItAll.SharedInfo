[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'

$repositoryRoot = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
$failures = [System.Collections.Generic.List[string]]::new()

function Add-Failure {
    param([string]$Message)
    $script:failures.Add($Message)
}

$requiredPaths = @(
    'README.md',
    'LICENSE',
    'AGENTS.md',
    '.editorconfig',
    '.gitattributes',
    '.gitignore',
    'config/repositories.json',
    'codex/marketplace.json',
    'docs/architecture/source-of-truth.md',
    'docs/architecture/candoitall-api-domain-glossary.md',
    'docs/standards/api-documentation.md',
    'docs/standards/repository-layout.md',
    'docs/standards/documentation.md',
    'docs/standards/licensing.md',
    'docs/standards/git.md',
    'docs/standards/dotnet.md',
    'docs/standards/tooling.md',
    'docs/standards/nuget-packaging.md',
    'docs/standards/codex.md',
    'docs/standards/docker.md',
    'docs/inventory/2026-07-24-docker-baseline.md',
    'docs/inventory/2026-07-31-dotnet-10.0.302-baseline.md',
    'codex/skills/_candoitall-api-shared/README.md',
    'codex/skills/_candoitall-api-shared/manifest.json',
    'codex/skills/_candoitall-api-shared/collaboration-manifest.json',
    'codex/skills/_candoitall-api-shared/references/candoitall-collaboration.openapi.json',
    'codex/skills/candoitall-api-collaboration/SKILL.md',
    'codex/skills/candoitall-api-collaboration/agents/openai.yaml',
    'codex/skills/candoitall-api-collaboration/references/private-conversations.md',
    'codex/skills/_candoitall-api-shared/references/live-transcription.md',
    'codex/skills/candoitall-api-inference/SKILL.md',
    'codex/skills/candoitall-api-inference/agents/openai.yaml',
    'codex/skills/candoitall-api-shared-providers/references/assigned-services.md',
    'codex/skills/_candoitall-api-shared/references/candoitall-web.openapi.json',
    'codex/skills/candoitall-api-processes/references/durable-run-records.md',
    'codex/skills/candoitall-api-prompt-firewall/SKILL.md',
    'codex/skills/candoitall-api-prompt-firewall/references/rules.md',
    'codex/skills/candoitall-api-prompt-firewall/agents/openai.yaml',
    'templates/repository/docker/.dockerignore',
    'templates/repository/docker/.env.example',
    'templates/repository/docker/compose.yaml',
    'templates/repository/docker/compose.override.yaml.example',
    'templates/repository/docker/compose.production.yaml.example',
    'templates/repository/docker/Dockerfile.dotnet',
    'templates/repository/docker/README.md',
    'templates/repository/AGENTS.md',
    'templates/repository/CONTRIBUTING.md',
    'templates/repository/LICENSE',
    'templates/repository/THIRD-PARTY-NOTICES.md',
    'templates/repository/README.md',
    'templates/repository/docs/package-icon.png',
    'templates/repository/dotnet/global.json.template',
    'templates/repository/dotnet/Directory.Build.props',
    'templates/repository/dotnet/Directory.Build.targets',
    'templates/repository/tools/deployment/nugets/Build-NuGets.ps1',
    'templates/repository/tools/validation/Test-Docker.ps1',
    'codex/skills/apply-candoitall-shared-standards/SKILL.md',
    'codex/skills/apply-candoitall-shared-standards/agents/openai.yaml',
    'codex/skills/apply-candoitall-shared-standards/references/standards-map.md',
    'codex/skills/apply-candoitall-shared-standards/scripts/Find-CanDoItAllSharedInfo.ps1',
    'tools/deployment/nugets/Invoke-CanDoItAllNuGetBuilds.ps1',
    'tools/deployment/nugets/tests/Test-Invoke-CanDoItAllNuGetBuilds.ps1',
    'tools/install/codex/Install-CodexSkills.ps1',
    'tools/install/repositories/Clone-CanDoItAllRepositories.ps1',
    'tools/inventory/Get-CanDoItAllRepositoryInventory.ps1',
    'tools/validation/Test-CanDoItAllWebOpenApi.ps1',
    'tools/validation/Test-DockerConventions.ps1'
)

foreach ($relativePath in $requiredPaths) {
    if (-not (Test-Path -LiteralPath (Join-Path $repositoryRoot $relativePath))) {
        Add-Failure "Missing required path: $relativePath"
    }
}

foreach ($relativePath in @('config/repositories.json', 'codex/marketplace.json')) {
    $path = Join-Path $repositoryRoot $relativePath
    if (Test-Path -LiteralPath $path) {
        try {
            Get-Content -Raw -LiteralPath $path | ConvertFrom-Json | Out-Null
        }
        catch {
            Add-Failure "Invalid JSON in $relativePath`: $($_.Exception.Message)"
        }
    }
}

$openApiValidatorPath = Join-Path (
    $repositoryRoot
) 'tools\validation\Test-CanDoItAllWebOpenApi.ps1'
if (Test-Path -LiteralPath $openApiValidatorPath -PathType Leaf) {
    foreach ($surface in 'Personal', 'Collaboration') {
        try {
            $openApiResult = & $openApiValidatorPath -Surface $surface
            if (-not $openApiResult -or
                $openApiResult.Status -ne 'Passed' -or
                $openApiResult.FailureCount -ne 0) {
                Add-Failure "$surface OpenAPI validation did not report a passing result."
            }
        }
        catch {
            Add-Failure "$surface OpenAPI validation failed: $($_.Exception.Message)"
        }
    }
}

$skillInstallerPath = Join-Path (
    $repositoryRoot
) 'tools\install\codex\Install-CodexSkills.ps1'
if (Test-Path -LiteralPath $skillInstallerPath -PathType Leaf) {
    try {
        $requiredPackages = @(
            '_candoitall-api-shared',
            'candoitall-api-agents',
            'candoitall-api-collaboration',
            'candoitall-api-inference',
            'candoitall-api-shared-providers',
            'candoitall-api-prompt-firewall'
        )
        $installerPreview = @(
            & $skillInstallerPath `
                -CodexHome (Join-Path $repositoryRoot '.validation\codex-preview') `
                -PackageName $requiredPackages `
                -WhatIf
        )
        $previewNames = @($installerPreview | Select-Object -ExpandProperty Name)
        if ($installerPreview.Count -ne $requiredPackages.Count -or
            @($requiredPackages | Where-Object { $_ -notin $previewNames }).Count -gt 0 -or
            @($installerPreview | Where-Object Status -ne 'Preview').Count -gt 0) {
            Add-Failure (
                'Codex installer did not preview the requested API skills and underscore ' +
                'support package.'
            )
        }
    }
    catch {
        Add-Failure "Codex installer support-package preview failed: $($_.Exception.Message)"
    }
}

$sharedContractChecks = @(
    [pscustomobject]@{
        Path = 'docs/standards/dotnet.md'
        RequiredText = @(
            '11.0.101',
            '11.0.1',
            'latestPatch',
            'allowPrerelease: false',
            'repository root as',
            'working directory',
            'Development Build And Fixture Reuse',
            'Never create bundle-',
            'Serialize builds',
            'Reuse dotnetwatch',
            'provision a Docker stack per bundle or stage'
        )
    },
    [pscustomobject]@{
        Path = 'docs/standards/codex.md'
        RequiredText = @('Development Resource Policy', 'development-build-and-fixture-reuse')
    },
    [pscustomobject]@{
        Path = 'docs/standards/docker.md'
        RequiredText = @('Development And Bundle Fixtures', 'does not itself require a new Docker stack', 'last required use')
    },
    [pscustomobject]@{
        Path = 'templates/repository/AGENTS.md'
        RequiredText = @('Development Build And Fixture Reuse', 'standard `Debug` and `Release`', 'Docker stack per bundle or stage', 'cleanup after its last use')
    },
    [pscustomobject]@{
        Path = 'codex/skills/bundles/candoitall-bundle-execution/SKILL.md'
        RequiredText = @('Development Build And Fixture Reuse', 'standard Debug/Release', 'dotnetwatch', 'does not require a new Docker stack')
    },
    [pscustomobject]@{
        Path = 'codex/skills/bundles/candoitall-bundle-preparation/SKILL.md'
        RequiredText = @('Development Resource Planning', 'standard Debug/Release', 'does not justify', 'a Docker stack')
    },
    [pscustomobject]@{
        Path = 'templates/repository/dotnet/global.json.template'
        RequiredText = @(
            '"version": "11.0.101"',
            '"rollForward": "latestPatch"',
            '"allowPrerelease": false'
        )
    },
    [pscustomobject]@{
        Path = 'templates/repository/docker/Dockerfile.dotnet'
        RequiredText = @(
            'ARG DOTNET_SDK_VERSION=11.0.101',
            'ARG DOTNET_RUNTIME_VERSION=11.0.1',
            'dotnet/sdk:${DOTNET_SDK_VERSION}',
            'dotnet/aspnet:${DOTNET_RUNTIME_VERSION}'
        )
    },
    [pscustomobject]@{
        Path = 'docs/standards/nuget-packaging.md'
        RequiredText = @(
            'https://aicandoitall.com',
            'PackageProjectUrl',
            'RepositoryUrl',
            '-Version',
            'version override',
            'PackageIcon',
            'package-icon.png',
            'stacked logo',
            'PackageIconUrl',
            'artifacts/packages/<version>_<yyyyMMdd-HHmmssfff>',
            'PackageLicenseExpression',
            '<license type="expression">MIT</license>',
            'THIRD-PARTY-NOTICES.md',
            'repository root as the working',
            '`global.json`'
        )
    },
    [pscustomobject]@{
        Path = 'templates/repository/tools/deployment/nugets/Build-NuGets.ps1'
        RequiredText = @(
            '[string]$Version',
            '-p:Version=',
            'PackageVersion',
            '[switch]$CreateRunDirectory',
            'yyyyMMdd-HHmmssfff',
            "Join-Path `$repositoryRoot 'global.json'",
            'Push-Location -LiteralPath $repositoryRoot'
        )
    },
    [pscustomobject]@{
        Path = 'tools/deployment/nugets/Invoke-CanDoItAllNuGetBuilds.ps1'
        RequiredText = @(
            '[string]$Version',
            '-Version',
            'PackageVersion',
            'yyyyMMdd-HHmmssfff',
            'committed-versions'
        )
    },
    [pscustomobject]@{
        Path = 'templates/repository/dotnet/Directory.Build.props'
        RequiredText = @(
            'https://aicandoitall.com',
            'PackageProjectUrl'
        )
    },
    [pscustomobject]@{
        Path = (
            'codex/skills/apply-candoitall-shared-standards/' +
            'references/standards-map.md'
        )
        RequiredText = @(
            'https://aicandoitall.com',
            'PackageProjectUrl',
            'RepositoryUrl',
            'accept `-Version`',
            '11.0.101',
            '11.0.1'
        )
    },
    [pscustomobject]@{
        Path = 'LICENSE'
        RequiredText = @(
            'MIT License',
            'Copyright (c) 2026 fyziktom',
            'Permission is hereby granted, free of charge',
            'The above copyright notice and this permission notice shall be included',
            'THE SOFTWARE IS PROVIDED "AS IS"'
        )
    },
    [pscustomobject]@{
        Path = 'docs/standards/licensing.md'
        RequiredText = @(
            'unmodified **MIT License**',
            'https://aicandoitall.com',
            'PackageLicenseExpression',
            'Do not set `PackageLicenseFile`',
            'PackageProjectUrl',
            'RepositoryUrl',
            'THIRD-PARTY-NOTICES.md',
            'wrapped JavaScript/CSS'
        )
    },
    [pscustomobject]@{
        Path = 'docs/standards/documentation.md'
        RequiredText = @(
            'README Badges',
            'one or, at most, two NuGet packages',
            'Abstractions',
            'license badge must link to the repository-owned `LICENSE` file and say `MIT`',
            'accepted only from partners who have been explicitly approved',
            'Unsolicited pull requests are not accepted',
            'fyziktom'
        )
    },
    [pscustomobject]@{
        Path = 'templates/repository/CONTRIBUTING.md'
        RequiredText = @(
            'accepts code contributions only from partners who have been',
            'explicitly approved by the maintainer',
            'Unsolicited pull requests are not',
            'fyziktom',
            'wait for approval before preparing or',
            'Open a pull request only after partner approval'
        )
    },
    [pscustomobject]@{
        Path = 'templates/repository/LICENSE'
        RequiredText = @(
            'MIT License',
            'Copyright (c) ${COPYRIGHT_YEAR} ${COPYRIGHT_OWNER}',
            'Permission is hereby granted, free of charge',
            'The above copyright notice and this permission notice shall be included',
            'THE SOFTWARE IS PROVIDED "AS IS"'
        )
    },
    [pscustomobject]@{
        Path = 'templates/repository/THIRD-PARTY-NOTICES.md'
        RequiredText = @(
            'exact version or source revision',
            'upstream project and source URL',
            'copyright holder',
            'SPDX license identifier',
            'complete required license or notice text'
        )
    },
    [pscustomobject]@{
        Path = 'templates/repository/README.md'
        RequiredText = @(
            'actions/workflows/${CI_WORKFLOW_FILE}/badge.svg',
            'img.shields.io/nuget/v/${PRIMARY_USER_PACKAGE_ID}',
            'img.shields.io/nuget/dt/${PRIMARY_USER_PACKAGE_ID}',
            'img.shields.io/nuget/v/${SECONDARY_USER_PACKAGE_ID}',
            'img.shields.io/nuget/dt/${SECONDARY_USER_PACKAGE_ID}',
            'license-MIT-blue.svg',
            '[MIT License](LICENSE)',
            'THIRD-PARTY-NOTICES.md',
            'Code contributions are limited to partners approved by the maintainer',
            'fyziktom'
        )
    },
    [pscustomobject]@{
        Path = 'templates/repository/dotnet/Directory.Build.targets'
        RequiredText = @(
            'PackageLicenseExpression',
            '>MIT</PackageLicenseExpression>',
            'PackageLicenseFile',
            'PackageIcon',
            'package-icon.png',
            'THIRD-PARTY-NOTICES.md',
            'ValidateCanDoItAllPackageLegalAndIconMetadata',
            'Copy the approved SharedInfo package icon'
        )
    },
    [pscustomobject]@{
        Path = (
            'codex/skills/apply-candoitall-shared-standards/' +
            'references/standards-map.md'
        )
        RequiredText = @(
            'docs/standards/licensing.md',
            'user-facing package',
            'unmodified MIT License',
            'PackageLicenseExpression',
            'artifacts/packages/<version>_<yyyyMMdd-HHmmssfff>',
            'package-icon.png',
            'THIRD-PARTY-NOTICES.md',
            'Code contributions are accepted only from partners explicitly approved',
            'Unsolicited pull requests are not accepted',
            'fyziktom'
        )
    },
    [pscustomobject]@{
        Path = 'docs/standards/api-documentation.md'
        RequiredText = @(
            'candoitall-api-domain-glossary.md',
            'published contract',
            'GenerateDocumentationFile',
            'ignores `private` handlers',
            'Required and nullable are independent',
            'Only a type''s `<summary>`',
            'overwrites the request-body description',
            'not an agent runtime tool'
        )
    },
    [pscustomobject]@{
        Path = 'docs/architecture/candoitall-api-domain-glossary.md'
        RequiredText = @(
            'single maintained copy',
            'Not the same as',
            'PROJ-005',
            'WIRE-003'
        )
    },
    [pscustomobject]@{
        Path = (
            'codex/skills/apply-candoitall-shared-standards/' +
            'references/standards-map.md'
        )
        RequiredText = @(
            'docs/standards/api-documentation.md',
            'docs/architecture/candoitall-api-domain-glossary.md'
        )
    },
    [pscustomobject]@{
        Path = 'codex/skills/apply-candoitall-shared-standards/SKILL.md'
        RequiredText = @(
            'selected-partner contribution policy',
            'package-icon contract',
            'READMEs',
            'CONTRIBUTING.md'
        )
    },
    [pscustomobject]@{
        Path = 'README.md'
        RequiredText = @(
            'license-MIT-blue.svg',
            '[MIT License](LICENSE)',
            'licensing and third-party notices standard'
        )
    },
    [pscustomobject]@{
        Path = 'AGENTS.md'
        RequiredText = @(
            'family MIT license',
            'selected-partner contribution',
            'README badge contract',
            'package-icon',
            'NuGet',
            'third-party'
        )
    }
)
foreach ($sharedContractCheck in $sharedContractChecks) {
    $sharedContractPath = Join-Path $repositoryRoot $sharedContractCheck.Path
    if (-not (Test-Path -LiteralPath $sharedContractPath -PathType Leaf)) {
        continue
    }

    $sharedContractContents = Get-Content -Raw -LiteralPath $sharedContractPath
    foreach ($requiredText in $sharedContractCheck.RequiredText) {
        if (-not $sharedContractContents.Contains($requiredText)) {
            Add-Failure (
                "Shared contract text '$requiredText' is missing from " +
                "$($sharedContractCheck.Path)."
            )
        }
    }
}

$packageIconPath = Join-Path (
    $repositoryRoot
) 'templates\repository\docs\package-icon.png'
if (Test-Path -LiteralPath $packageIconPath -PathType Leaf) {
    try {
        $packageIconBytes = [System.IO.File]::ReadAllBytes($packageIconPath)
        $packageIconHash = (Get-FileHash -LiteralPath $packageIconPath -Algorithm SHA256).Hash
        $expectedPackageIconHash = (
            '02B338424A63193ECE3E25BC7E15A1E8F382E3E64C6DF80D24279C0C0FDA130E'
        )
        if ($packageIconHash -ne $expectedPackageIconHash) {
            Add-Failure 'The package-icon template is not the approved corporate favicon.'
        }
        if ($packageIconBytes.Length -gt 1MB) {
            Add-Failure 'The package-icon template exceeds the NuGet 1 MB limit.'
        }
        if ($packageIconBytes.Length -lt 24) {
            Add-Failure 'The package-icon template is too short to be a valid PNG.'
        }
        else {
            $pngSignature = (
                $packageIconBytes[0..7] |
                    ForEach-Object { $_.ToString('X2') }
            ) -join ''
            if ($pngSignature -ne '89504E470D0A1A0A') {
                Add-Failure 'The package-icon template is not a PNG file.'
            }

            $packageIconWidth = (
                ([int]$packageIconBytes[16] -shl 24) -bor
                ([int]$packageIconBytes[17] -shl 16) -bor
                ([int]$packageIconBytes[18] -shl 8) -bor
                [int]$packageIconBytes[19]
            )
            $packageIconHeight = (
                ([int]$packageIconBytes[20] -shl 24) -bor
                ([int]$packageIconBytes[21] -shl 16) -bor
                ([int]$packageIconBytes[22] -shl 8) -bor
                [int]$packageIconBytes[23]
            )
            if ($packageIconWidth -ne 256 -or $packageIconHeight -ne 256) {
                Add-Failure (
                    'The package-icon template must be the 256x256 corporate favicon; ' +
                    "found ${packageIconWidth}x${packageIconHeight}."
                )
            }
        }
    }
    catch {
        Add-Failure "Package-icon template validation failed: $($_.Exception.Message)"
    }
}

$licenseContractPaths = @('LICENSE', 'templates/repository/LICENSE')
foreach ($licenseContractPath in $licenseContractPaths) {
    $licenseContractContents = Get-Content -Raw -LiteralPath (
        Join-Path $repositoryRoot $licenseContractPath
    )
    foreach ($forbiddenLicenseText in @(
        'MIT-Derived',
        'website link requirement',
        'https://aicandoitall.com',
        'Any redistribution of the Software',
        'One such link satisfies'
    )) {
        if ($licenseContractContents.Contains($forbiddenLicenseText)) {
            Add-Failure (
                "$licenseContractPath contains non-MIT condition text " +
                "'$forbiddenLicenseText'."
            )
        }
    }
}

$pureMitContractPaths = @(
    'README.md',
    'AGENTS.md',
    'docs/standards/licensing.md',
    'docs/standards/documentation.md',
    'docs/standards/nuget-packaging.md',
    'templates/repository/README.md',
    'templates/repository/dotnet/Directory.Build.targets',
    'codex/skills/apply-candoitall-shared-standards/SKILL.md',
    'codex/skills/apply-candoitall-shared-standards/references/standards-map.md'
)
foreach ($pureMitContractPath in $pureMitContractPaths) {
    $pureMitContents = Get-Content -Raw -LiteralPath (
        Join-Path $repositoryRoot $pureMitContractPath
    )
    foreach ($forbiddenSharedText in @(
        'MIT-derived',
        'MIT--derived',
        'website-link requirement',
        'website link requirement'
    )) {
        if ($pureMitContents.Contains($forbiddenSharedText)) {
            Add-Failure (
                "$pureMitContractPath still contains obsolete license text " +
                "'$forbiddenSharedText'."
            )
        }
    }
}

$skillRoot = Join-Path $repositoryRoot 'codex\skills'
if (Test-Path -LiteralPath $skillRoot) {
    $seenSkillNames = @{}
    $skillFiles = @(
        Get-ChildItem -LiteralPath $skillRoot -Filter 'SKILL.md' -File -Recurse -Force |
            Where-Object { $_.FullName -notmatch '[\\/](tests|fixtures)[\\/]' }
    )

    foreach ($skillFile in $skillFiles) {
        $contents = Get-Content -Raw -LiteralPath $skillFile.FullName
        $frontmatter = [regex]::Match(
            $contents,
            '\A---\r?\n(?<yaml>.*?)\r?\n---',
            [System.Text.RegularExpressions.RegexOptions]::Singleline
        )
        if (-not $frontmatter.Success) {
            Add-Failure "Skill has invalid frontmatter: $($skillFile.FullName)"
            continue
        }

        $frontmatterContents = $frontmatter.Groups['yaml'].Value
        $frontmatterLines = @($frontmatterContents -split '\r?\n')
        $frontmatterValues = @{}
        foreach ($frontmatterLine in $frontmatterLines) {
            if ([string]::IsNullOrWhiteSpace($frontmatterLine) -or
                $frontmatterLine.TrimStart().StartsWith('#')) {
                continue
            }

            $fieldMatch = [regex]::Match(
                $frontmatterLine,
                '^(?<field>[a-z][a-z0-9_-]*):\s*(?<value>.*)$'
            )
            if (-not $fieldMatch.Success) {
                Add-Failure (
                    "Skill frontmatter supports only single-line name and description fields: " +
                    "$($skillFile.FullName)"
                )
                continue
            }

            $fieldName = $fieldMatch.Groups['field'].Value
            if ($fieldName -notin @('name', 'description')) {
                Add-Failure (
                    "Unsupported skill frontmatter field '$fieldName' in $($skillFile.FullName)."
                )
                continue
            }
            if ($frontmatterValues.ContainsKey($fieldName)) {
                Add-Failure (
                    "Duplicate skill frontmatter field '$fieldName' in $($skillFile.FullName)."
                )
                continue
            }

            $fieldValue = $fieldMatch.Groups['value'].Value.Trim()
            if ($fieldValue.Length -ge 2 -and
                (($fieldValue.StartsWith('"') -and $fieldValue.EndsWith('"')) -or
                    ($fieldValue.StartsWith("'") -and $fieldValue.EndsWith("'")))) {
                $fieldValue = $fieldValue.Substring(1, $fieldValue.Length - 2)
            }
            $frontmatterValues[$fieldName] = $fieldValue.Trim()
        }

        if (-not $frontmatterValues.ContainsKey('name') -or
            [string]::IsNullOrWhiteSpace($frontmatterValues['name'])) {
            Add-Failure "Skill has no name: $($skillFile.FullName)"
            continue
        }
        if (-not $frontmatterValues.ContainsKey('description') -or
            [string]::IsNullOrWhiteSpace($frontmatterValues['description'])) {
            Add-Failure "Skill has no description: $($skillFile.FullName)"
        }

        $skillName = $frontmatterValues['name']
        if ($skillName.Length -gt 64 -or
            $skillName -notmatch '^[a-z0-9]+(?:-[a-z0-9]+)*$') {
            Add-Failure (
                "Skill name '$skillName' must be at most 64 lowercase letters, numbers, " +
                "and single hyphens."
            )
        }
        if ($skillFile.Directory.Name -ne $skillName) {
            Add-Failure "Skill folder '$($skillFile.Directory.Name)' does not match '$skillName'."
        }
        if ($seenSkillNames.ContainsKey($skillName)) {
            Add-Failure "Duplicate skill name '$skillName'."
        }
        else {
            $seenSkillNames[$skillName] = $skillFile.FullName
        }

        if ($skillName -like 'candoitall-api-*') {
            $contractLinks = if ($skillName -eq 'candoitall-api-collaboration') {
                '../_candoitall-api-shared/references/candoitall-collaboration.openapi.json'
                '../_candoitall-api-shared/collaboration-manifest.json'
            }
            else {
                '../_candoitall-api-shared/references/candoitall-web.openapi.json'
                '../_candoitall-api-shared/manifest.json'
            }
            foreach ($sharedApiSupportLink in $contractLinks) {
                if (-not $contents.Contains($sharedApiSupportLink)) {
                    Add-Failure (
                        "API skill '$skillName' does not reference shared contract support " +
                        "'$sharedApiSupportLink'."
                    )
                }
            }
        }

        if ($contents -match '(?im)^\s*\[TODO(?::|\])') {
            Add-Failure "Skill still contains scaffold TODO text: $($skillFile.FullName)"
        }

        $agentPath = Join-Path $skillFile.Directory.FullName 'agents\openai.yaml'
        if (Test-Path -LiteralPath $agentPath -PathType Leaf) {
            $agentContents = Get-Content -Raw -LiteralPath $agentPath
            if ($agentContents -notmatch '(?m)^interface:\s*$') {
                Add-Failure "Skill agent metadata has no interface block: $agentPath"
            }

            $interfaceValues = @{}
            foreach ($interfaceField in @(
                'display_name',
                'short_description',
                'default_prompt'
            )) {
                $interfaceMatch = [regex]::Match(
                    $agentContents,
                    "(?m)^  $interfaceField" +
                    ":\s*(?<quoted>`"(?:[^`"\\]|\\.)*`"|'(?:[^']|'')*')\s*$"
                )
                if (-not $interfaceMatch.Success) {
                    Add-Failure (
                        "Skill agent metadata must contain quoted interface.$interfaceField`: " +
                        $agentPath
                    )
                    continue
                }

                $quotedValue = $interfaceMatch.Groups['quoted'].Value
                $interfaceValue = $quotedValue.Substring(1, $quotedValue.Length - 2)
                if ($quotedValue.StartsWith("'")) {
                    $interfaceValue = $interfaceValue.Replace("''", "'")
                }
                $interfaceValues[$interfaceField] = $interfaceValue
            }

            if ($interfaceValues.ContainsKey('display_name') -and
                [string]::IsNullOrWhiteSpace($interfaceValues['display_name'])) {
                Add-Failure "Skill agent display_name is empty: $agentPath"
            }
            if ($interfaceValues.ContainsKey('short_description')) {
                $shortDescriptionLength = $interfaceValues['short_description'].Length
                if ($shortDescriptionLength -lt 25 -or $shortDescriptionLength -gt 64) {
                    Add-Failure (
                        "Skill agent short_description must be 25-64 characters " +
                        "($shortDescriptionLength found): $agentPath"
                    )
                }
            }
            if ($interfaceValues.ContainsKey('default_prompt') -and
                $interfaceValues['default_prompt'] -notmatch
                    [regex]::Escape("`$$skillName")) {
                Add-Failure (
                    "Skill agent default_prompt must mention `$$skillName`: $agentPath"
                )
            }
        }
    }

    if ($skillFiles.Count -eq 0) {
        Add-Failure 'No Codex skills found.'
    }
}
else {
    Add-Failure 'Missing codex/skills.'
}

$powerShellFiles = @(
    Get-ChildItem -LiteralPath $repositoryRoot -Filter '*.ps1' -File -Recurse -Force |
        Where-Object { $_.FullName -notmatch '[\\/]\.git[\\/]' }
)
foreach ($powerShellFile in $powerShellFiles) {
    $tokens = $null
    $parseErrors = $null
    [System.Management.Automation.Language.Parser]::ParseFile(
        $powerShellFile.FullName,
        [ref]$tokens,
        [ref]$parseErrors
    ) | Out-Null
    foreach ($parseError in $parseErrors) {
        Add-Failure "PowerShell parse error in $($powerShellFile.FullName): $($parseError.Message)"
    }
}

$markdownFiles = @(
    Get-ChildItem -LiteralPath $repositoryRoot -Filter '*.md' -File -Recurse -Force |
        Where-Object { $_.FullName -notmatch '[\\/]\.git[\\/]' }
)
foreach ($markdownFile in $markdownFiles) {
    $contents = Get-Content -Raw -LiteralPath $markdownFile.FullName
    $links = [regex]::Matches($contents, '\[[^\]]*\]\((?<target>[^)]+)\)')
    foreach ($link in $links) {
        $rawTarget = $link.Groups['target'].Value.Trim().Trim('<', '>')
        if ($rawTarget -match '^(https?://|mailto:|#)' -or $rawTarget -match '\$\{') {
            continue
        }

        $relativeTarget = ($rawTarget -split '#', 2)[0]
        if (-not $relativeTarget) {
            continue
        }

        $resolvedTarget = [System.IO.Path]::GetFullPath(
            (Join-Path $markdownFile.DirectoryName $relativeTarget)
        )
        if (-not (Test-Path -LiteralPath $resolvedTarget)) {
            $source = $markdownFile.FullName.Substring($repositoryRoot.Length + 1)
            Add-Failure "Missing relative Markdown link from '$source' to '$rawTarget'."
        }
    }
}

$pluginRoot = Join-Path $repositoryRoot 'codex\plugins'
if (Test-Path -LiteralPath $pluginRoot) {
    foreach ($plugin in Get-ChildItem -LiteralPath $pluginRoot -Directory) {
        $manifestPath = Join-Path $plugin.FullName '.codex-plugin\plugin.json'
        if (-not (Test-Path -LiteralPath $manifestPath)) {
            Add-Failure "Plugin '$($plugin.Name)' has no .codex-plugin/plugin.json."
            continue
        }

        try {
            $manifest = Get-Content -Raw -LiteralPath $manifestPath | ConvertFrom-Json
            if ($manifest.name -ne $plugin.Name) {
                Add-Failure "Plugin folder '$($plugin.Name)' does not match manifest name '$($manifest.name)'."
            }

            foreach ($declarationName in @('mcpServers', 'apps')) {
                $declaration = $manifest.PSObject.Properties[$declarationName]
                if (-not $declaration) {
                    continue
                }

                $declaredPaths = @()
                if ($declaration.Value -is [string]) {
                    $declaredPaths += [string]$declaration.Value
                }
                elseif ($declaration.Value -is [System.Collections.IEnumerable]) {
                    foreach ($declaredValue in $declaration.Value) {
                        if ($declaredValue -is [string]) {
                            $declaredPaths += [string]$declaredValue
                        }
                        elseif ($declaredValue.PSObject.Properties['path']) {
                            $declaredPaths += [string]$declaredValue.path
                        }
                    }
                }
                elseif ($declaration.Value.PSObject.Properties['path']) {
                    $declaredPaths += [string]$declaration.Value.path
                }

                foreach ($declaredPath in $declaredPaths) {
                    if ([string]::IsNullOrWhiteSpace($declaredPath)) {
                        Add-Failure (
                            "Plugin '$($plugin.Name)' declares an empty $declarationName path."
                        )
                        continue
                    }

                    $resolvedDeclaredPath = if (
                        [System.IO.Path]::IsPathRooted($declaredPath)
                    ) {
                        [System.IO.Path]::GetFullPath($declaredPath)
                    }
                    else {
                        [System.IO.Path]::GetFullPath(
                            (Join-Path $plugin.FullName $declaredPath)
                        )
                    }
                    if (-not (Test-Path -LiteralPath $resolvedDeclaredPath)) {
                        Add-Failure (
                            "Plugin '$($plugin.Name)' declares missing " +
                            "$declarationName path '$declaredPath'."
                        )
                    }
                }
            }
        }
        catch {
            Add-Failure "Invalid plugin manifest for '$($plugin.Name)': $($_.Exception.Message)"
        }
    }
}
else {
    Add-Failure 'Missing codex/plugins.'
}

$marketplacePath = Join-Path $repositoryRoot 'codex\marketplace.json'
if (Test-Path -LiteralPath $marketplacePath -PathType Leaf) {
    try {
        $marketplace = Get-Content -Raw -LiteralPath $marketplacePath | ConvertFrom-Json
        foreach ($marketplacePlugin in @($marketplace.plugins)) {
            if (-not $marketplacePlugin.name) {
                Add-Failure 'Marketplace contains a plugin with no name.'
                continue
            }
            if (-not $marketplacePlugin.source -or
                $marketplacePlugin.source.source -ne 'local' -or
                -not $marketplacePlugin.source.path) {
                continue
            }

            $marketplaceSource = [System.IO.Path]::GetFullPath(
                (Join-Path (Split-Path -Parent $marketplacePath) $marketplacePlugin.source.path)
            )
            if (-not (Test-Path -LiteralPath $marketplaceSource -PathType Container)) {
                Add-Failure (
                    "Marketplace plugin '$($marketplacePlugin.name)' has missing local " +
                    "source '$($marketplacePlugin.source.path)'."
                )
            }
        }
    }
    catch {
        Add-Failure "Cannot validate marketplace plugin sources: $($_.Exception.Message)"
    }
}

$dockerValidatorPath = Join-Path $repositoryRoot 'tools\validation\Test-DockerConventions.ps1'
$dockerTemplatePath = Join-Path $repositoryRoot 'templates\repository\docker'
if ((Test-Path -LiteralPath $dockerValidatorPath -PathType Leaf) -and
    (Test-Path -LiteralPath $dockerTemplatePath -PathType Container)) {
    try {
        $dockerTemplateResult = & $dockerValidatorPath `
            -RepositoryPath $dockerTemplatePath `
            -ComposeFile 'compose.yaml' `
            -EnvFile '.env.example' `
            -TemplateMode
        if ($dockerTemplateResult.FailureCount -gt 0) {
            Add-Failure (
                "Shared Docker template has $($dockerTemplateResult.FailureCount) " +
                'effective Docker convention failure(s).'
            )
        }

        $productionEnvironment = [ordered]@{
            PRODUCTION_API_IMAGE = (
                'registry.example.invalid/candoitall-sample-api:1.0.0@sha256:' +
                ('a' * 64)
            )
            PRODUCTION_POSTGRES_IMAGE = 'postgres:17-alpine@sha256:' + ('b' * 64)
            DB_PASSWORD_FILE = Join-Path (
                Join-Path $dockerTemplatePath '.validation'
            ) 'db-password'
            DB_VOLUME_NAME = 'candoitall-sample-validation-db-data'
        }
        $previousEnvironment = @{}
        try {
            foreach ($entry in $productionEnvironment.GetEnumerator()) {
                $previousEnvironment[$entry.Key] = [Environment]::GetEnvironmentVariable(
                    $entry.Key,
                    [EnvironmentVariableTarget]::Process
                )
                [Environment]::SetEnvironmentVariable(
                    $entry.Key,
                    $entry.Value,
                    [EnvironmentVariableTarget]::Process
                )
            }

            $dockerProductionResult = & $dockerValidatorPath `
                -RepositoryPath $dockerTemplatePath `
                -ComposeFile @('compose.yaml', 'compose.production.yaml.example') `
                -EnvFile '.env.example' `
                -TemplateMode `
                -Production
            if ($dockerProductionResult.FailureCount -gt 0) {
                Add-Failure (
                    "Shared production Docker template has " +
                    "$($dockerProductionResult.FailureCount) effective convention failure(s)."
                )
            }
        }
        finally {
            foreach ($entry in $previousEnvironment.GetEnumerator()) {
                [Environment]::SetEnvironmentVariable(
                    $entry.Key,
                    $entry.Value,
                    [EnvironmentVariableTarget]::Process
                )
            }
        }
    }
    catch {
        Add-Failure "Shared Docker template validation failed: $($_.Exception.Message)"
    }
}

$nugetTestPath = Join-Path (
    $repositoryRoot
) 'tools\deployment\nugets\tests\Test-Invoke-CanDoItAllNuGetBuilds.ps1'
if (Test-Path -LiteralPath $nugetTestPath -PathType Leaf) {
    try {
        $nugetTestLiteral = "'$($nugetTestPath.Replace("'", "''"))'"
        $nugetChildCommand = @"
`$ErrorActionPreference = 'Stop'
try {
    & $nugetTestLiteral | ConvertTo-Json -Compress
    exit 0
}
catch {
    [Console]::Error.WriteLine(`$_.Exception.ToString())
    exit 1
}
"@
        $nugetEncodedCommand = [Convert]::ToBase64String(
            [Text.Encoding]::Unicode.GetBytes($nugetChildCommand)
        )
        $nugetStartInfo = [Diagnostics.ProcessStartInfo]::new()
        $nugetStartInfo.FileName = (Get-Process -Id $PID).Path
        $nugetStartInfo.Arguments = (
            "-NoLogo -NoProfile -NonInteractive -EncodedCommand $nugetEncodedCommand"
        )
        $nugetStartInfo.UseShellExecute = $false
        $nugetStartInfo.CreateNoWindow = $true
        $nugetStartInfo.RedirectStandardOutput = $true
        $nugetStartInfo.RedirectStandardError = $true

        $nugetProcess = [Diagnostics.Process]::new()
        $nugetProcess.StartInfo = $nugetStartInfo
        try {
            if (-not $nugetProcess.Start()) {
                throw 'PowerShell did not start for NuGet orchestration regression tests.'
            }
            $nugetStandardOutputTask = $nugetProcess.StandardOutput.ReadToEndAsync()
            $nugetStandardErrorTask = $nugetProcess.StandardError.ReadToEndAsync()
            $nugetProcess.WaitForExit()
            $nugetStandardOutput = $nugetStandardOutputTask.GetAwaiter().GetResult()
            $nugetStandardError = $nugetStandardErrorTask.GetAwaiter().GetResult()
            if ($nugetProcess.ExitCode -ne 0) {
                throw (
                    "NuGet regression child process exited with code " +
                    "$($nugetProcess.ExitCode): $($nugetStandardError.Trim())"
                )
            }
        }
        finally {
            $nugetProcess.Dispose()
        }

        $nugetResultJson = @(
            $nugetStandardOutput -split '\r?\n' |
                Where-Object { $_.Trim() -match '^\{.*\}$' }
        ) | Select-Object -Last 1
        if (-not $nugetResultJson) {
            throw 'NuGet regression child process returned no JSON result.'
        }
        $nugetTestResult = $nugetResultJson | ConvertFrom-Json
        if (-not $nugetTestResult -or
            $nugetTestResult.Status -ne 'Passed' -or
            $nugetTestResult.AssertionCount -lt 1) {
            Add-Failure 'NuGet orchestration regression tests did not report a passing result.'
        }
    }
    catch {
        Add-Failure "NuGet orchestration regression tests failed: $($_.Exception.Message)"
    }
}

[pscustomobject]@{
    Repository = $repositoryRoot
    SkillCount = if (Test-Path -LiteralPath $skillRoot) { $skillFiles.Count } else { 0 }
    MarkdownFileCount = $markdownFiles.Count
    PowerShellFileCount = $powerShellFiles.Count
    FailureCount = $failures.Count
}

if ($failures.Count -gt 0) {
    $failures | ForEach-Object { Write-Error $_ -ErrorAction Continue }
    throw "SharedInfo validation failed with $($failures.Count) error(s)."
}
