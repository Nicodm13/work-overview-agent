$ErrorActionPreference = 'Stop'
$tokens = $null; $errors = $null
$ast = [Management.Automation.Language.Parser]::ParseFile((Join-Path $PSScriptRoot 'seed-graph-test-data.ps1'), [ref]$tokens, [ref]$errors)
$definition = $ast.Find({ param($n) $n -is [Management.Automation.Language.FunctionDefinitionAst] -and $n.Name -eq 'Complete-SeedMigration' }, $true)
. ([scriptblock]::Create($definition.Extent.Text))
function Start-Sleep { param($Seconds) }
function Invoke-Graph {
    param($Method, $Uri)
    if ($Method -eq 'POST') { $script:posts++; throw "Microsoft Graph POST request failed (HTTP $script:status). $script:message" }
    $script:reads++
    [pscustomobject]@{ Body = @{ migrationMode = $script:mode } }
}
$script:status = 400
$script:message = 'Chat has already completed migration.'
$script:mode = 'inProgress'
$script:posts = 0; $script:reads = 0
$warnings = @()
$result = @(Complete-SeedMigration -ThreadUri 'https://example.invalid/chats/chat' -WarningVariable warnings -WarningAction SilentlyContinue)
if ($script:posts -ne 1 -or $script:reads -ne 8) { throw 'Completion was retried or verification was not bounded.' }
if ($warnings.Count -ne 1 -or $warnings[0] -notmatch 'unconfirmed') { throw 'Unresolved migration state was not reported.' }
if ($result.Count) { throw 'Diagnostic output contaminated worker results.' }
$script:mode = 'completed'; $script:reads = 0
Complete-SeedMigration -ThreadUri 'https://example.invalid/chats/chat'
if ($script:reads -ne 2) { throw 'Stable completed state was not confirmed.' }
$script:status = 403; $script:message = 'Forbidden'
$failed = $false
try { Complete-SeedMigration -ThreadUri 'https://example.invalid/chats/chat' } catch { $failed = $true }
if (-not $failed) { throw 'Authorization error was swallowed.' }
Write-Output 'Migration recovery tests passed.'
