$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'graph-parallel.ps1')

# Load functions only: never execute tenant authentication or live mutations.
foreach ($file in @('remove-graph-test-data.ps1', 'seed-graph-test-data.ps1')) {
    $tokens = $null; $errors = $null
    $ast = [Management.Automation.Language.Parser]::ParseFile((Join-Path $PSScriptRoot $file), [ref]$tokens, [ref]$errors)
    if ($errors.Count) { throw ($errors | Out-String) }
    foreach ($definition in $ast.FindAll({ param($n) $n -is [Management.Automation.Language.FunctionDefinitionAst] }, $true)) {
        . ([scriptblock]::Create($definition.Extent.Text))
    }
    $definitions = @{}
    foreach ($definition in $ast.FindAll({ param($n) $n -is [Management.Automation.Language.FunctionDefinitionAst] }, $true)) { $definitions[$definition.Name] = $definition }
    foreach ($call in $ast.FindAll({ param($n) $n -is [Management.Automation.Language.CommandAst] -and $n.GetCommandName() -eq 'Invoke-GraphParallel' }, $true)) {
        $elements = $call.CommandElements
        for ($i = 0; $i -lt $elements.Count; $i++) {
            if ($elements[$i].Extent.Text -ne '-Functions') { continue }
            $names = @($elements[$i + 1].FindAll({ param($n) $n -is [Management.Automation.Language.StringConstantExpressionAst] }, $true) | ForEach-Object Value)
            foreach ($name in $names) {
                foreach ($dependency in $definitions[$name].FindAll({ param($n) $n -is [Management.Automation.Language.CommandAst] }, $true)) {
                    $dependencyName = $dependency.GetCommandName()
                    if ($dependencyName -and $definitions.ContainsKey($dependencyName) -and $dependencyName -notin $names) { throw "$file worker missing dependency $dependencyName required by $name" }
                }
            }
        }
    }
}

$results = @(Invoke-GraphParallel -Items @(1, 2, 3, 4) -MaxConcurrency 2 -Functions @() -Worker {
    param($item)
    $start = [DateTime]::UtcNow
    Start-Sleep -Milliseconds 300
    [pscustomobject]@{ Item = $item; Start = $start; End = [DateTime]::UtcNow }
})
if ($results.Count -ne 4) { throw 'Lost worker results.' }
$overlap = $false
foreach ($point in $results) {
    $active = @($results | Where-Object { $_.Start -le $point.Start -and $_.End -gt $point.Start }).Count
    if ($active -gt 2) { throw 'Exceeded concurrency limit.' }
    if ($active -eq 2) { $overlap = $true }
}
if (-not $overlap) { throw 'Workers did not overlap.' }

$status = [hashtable]::Synchronized(@{ Finished = $false; ReportedWhileRunning = $false; Reports = 0 })
$output = @(Invoke-GraphParallel -Items @($status) -MaxConcurrency 1 -Functions @() -ProgressCallback {
    param($elapsed)
    $status.Reports++
    if (-not $status.Finished) { $status.ReportedWhileRunning = $true }
} -Worker {
    param($status)
    Start-Sleep -Milliseconds 500
    $status.Finished = $true
    return 7
})
if (-not $status.ReportedWhileRunning -or $status.Reports -lt 2) { throw 'Progress did not report during execution and at completion.' }
if ($output.Count -ne 1 -or $output[0] -ne 7) { throw 'Progress contaminated worker output.' }

$failureWarnings = @()
$failed = $false
try {
    Invoke-GraphParallel -Items @(1) -Functions @() -WarningVariable failureWarnings -WarningAction SilentlyContinue -Worker {
        Write-Warning 'Retry attempt 2 of 5'
        Write-Warning 'Retry attempt 5 of 5'
        throw 'Simulated persistent timeout'
    }
}
catch { $failed = $true }
if (-not $failed -or $failureWarnings.Count -ne 2) { throw 'Failed worker hid its retry warnings.' }

function Get-AllGraphItems {
    param($Uri, $AccessToken)
    if ($Uri -match '/teams\?') { return [pscustomobject]@{ id = 'team' } }
    if ($Uri -match '/channels\?') { return [pscustomobject]@{ id = 'channel' } }
    if ($Uri -match '/replies') { return }
    [pscustomobject]@{ id = 'message'; messageType = 'message'; from = @{ user = @{ id = 'author' } }; body = @{ content = 'test' } }
}
$MaxConcurrency = 2
$targets = @(Get-TeamsMessageTargets -Chats @([pscustomobject]@{ Id = 'chat1' }, [pscustomobject]@{ Id = 'chat2' }) -ChatSessions @{ chat1 = @{ AccessToken = 'fake' }; chat2 = @{ AccessToken = 'fake' } })
if ($targets.Count -ne 3) { throw "Expected 3 inventory targets, got $($targets.Count)." }
if (@($targets | Where-Object Source -eq 'chat').Count -ne 2) { throw 'Chat inventory lost results.' }
Write-Output 'Parallel execution, concurrency limit, and chat/channel inventory tests passed.'
