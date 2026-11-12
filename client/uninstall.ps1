[CmdletBinding()]
param(
    [string]$ServerName = 'work-overview-agent',

    [switch]$InstructionsOnly,

    [switch]$DryRun
)

$ErrorActionPreference = 'Stop'
$codexHome = if ([string]::IsNullOrWhiteSpace($env:CODEX_HOME)) {
    Join-Path $env:USERPROFILE '.codex'
} else {
    $env:CODEX_HOME
}
$codexHome = [IO.Path]::GetFullPath($codexHome)
$beginMarker = '<!-- BEGIN WORK OVERVIEW CLIENT -->'
$endMarker = '<!-- END WORK OVERVIEW CLIENT -->'

$instructionTargets = @(
    (Join-Path $codexHome 'AGENTS.md'),
    (Join-Path $codexHome 'AGENTS.override.md')
)
$instructionUpdates = foreach ($target in $instructionTargets) {
    if (-not (Test-Path -LiteralPath $target -PathType Leaf)) { continue }
    $existing = [IO.File]::ReadAllText($target)
    $beginCount = [regex]::Matches($existing, [regex]::Escape($beginMarker)).Count
    $endCount = [regex]::Matches($existing, [regex]::Escape($endMarker)).Count
    if ($beginCount -ne $endCount -or $beginCount -gt 1) {
        throw "Incomplete or duplicated Work Overview installation markers in $target. No files were changed."
    }
    if ($beginCount -eq 0) { continue }

    $start = $existing.IndexOf($beginMarker, [StringComparison]::Ordinal)
    $end = $existing.IndexOf($endMarker, [StringComparison]::Ordinal)
    if ($end -lt $start) { throw "Reversed Work Overview installation markers in $target. No files were changed." }
    $updated = $existing.Substring(0, $start) + $existing.Substring($end + $endMarker.Length)
    [pscustomobject]@{ Path = $target; Updated = $updated }
}

$skillsRoot = Join-Path $PSScriptRoot '.agents/skills'
$ownedSkillFiles = foreach ($skillFile in (Get-ChildItem -LiteralPath $skillsRoot -Recurse -File -Filter SKILL.md | Sort-Object FullName)) {
    $destination = Join-Path (Join-Path $codexHome 'skills') ('work-overview-' + $skillFile.Directory.Name)
    $ownershipFile = Join-Path $destination '.work-overview-client'
    $installedSkill = Join-Path $destination 'SKILL.md'
    if (Test-Path -LiteralPath $ownershipFile -PathType Leaf) {
        [pscustomobject]@{ Directory = $destination; Skill = $installedSkill; Ownership = $ownershipFile }
    } elseif (Test-Path -LiteralPath $destination) {
        Write-Warning "Leaving unmanaged skill directory unchanged: $destination"
    }
}

if ($DryRun) {
    if (-not $InstructionsOnly) {
        Write-Output "Would sign out and remove Codex MCP server '$ServerName' if registered."
    }
    foreach ($update in $instructionUpdates) {
        if ([string]::IsNullOrWhiteSpace($update.Updated)) {
            Write-Output "Would remove $($update.Path), which contains only the managed Work Overview block."
        } else {
            Write-Output "Would remove the managed Work Overview block from $($update.Path), preserving other instructions."
        }
    }
    foreach ($skill in $ownedSkillFiles) {
        Write-Output "Would remove the installer-owned skill file and ownership marker from $($skill.Directory)."
    }
    if ($instructionUpdates.Count -eq 0 -and $ownedSkillFiles.Count -eq 0) {
        Write-Output 'No installed Work Overview instructions or owned skills were found.'
    }
    exit 0
}

if (-not $InstructionsOnly) {
    $codex = Get-Command codex -ErrorAction SilentlyContinue
    if (-not $codex) {
        throw 'Codex CLI was not found. No local instructions or skills were removed. Install Codex CLI or use -InstructionsOnly to remove only the local Work Overview instructions and skills.'
    }

    $null = & $codex.Source mcp get $ServerName --json 2>$null
    if ($LASTEXITCODE -eq 0) {
        & $codex.Source mcp logout $ServerName *> $null
        & $codex.Source mcp remove $ServerName | Out-Null
        if ($LASTEXITCODE -ne 0) {
            throw "Codex could not remove MCP server '$ServerName' (exit code $LASTEXITCODE). Local instructions and skills were left in place."
        }
        Write-Output "Removed Codex MCP server '$ServerName'."
    } else {
        Write-Output "Codex MCP server '$ServerName' is not registered; skipping it."
    }
}

foreach ($update in $instructionUpdates) {
    if ([string]::IsNullOrWhiteSpace($update.Updated)) {
        Remove-Item -LiteralPath $update.Path
        Write-Output "Removed $($update.Path), which contained only the managed Work Overview block."
    } else {
        [IO.File]::WriteAllText($update.Path, $update.Updated, [Text.UTF8Encoding]::new($false))
        Write-Output "Removed the managed Work Overview block from $($update.Path)."
    }
}

foreach ($skill in $ownedSkillFiles) {
    if (Test-Path -LiteralPath $skill.Skill -PathType Leaf) { Remove-Item -LiteralPath $skill.Skill }
    if (Test-Path -LiteralPath $skill.Ownership -PathType Leaf) { Remove-Item -LiteralPath $skill.Ownership }
    if ((Test-Path -LiteralPath $skill.Directory -PathType Container) -and
        @(Get-ChildItem -LiteralPath $skill.Directory -Force).Count -eq 0) {
        Remove-Item -LiteralPath $skill.Directory
    }
    Write-Output "Removed the installer-owned skill files from $($skill.Directory); preserved any other files."
}

if ($instructionUpdates.Count -eq 0 -and $ownedSkillFiles.Count -eq 0) {
    Write-Output 'No installed Work Overview instructions or owned skills were found.'
}
