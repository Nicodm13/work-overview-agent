$ErrorActionPreference = 'Stop'
$tokens = $null; $errors = $null
$ast = [Management.Automation.Language.Parser]::ParseFile((Join-Path $PSScriptRoot 'seed-graph-test-data.ps1'), [ref]$tokens, [ref]$errors)
$assignment = $ast.Find({ param($n) $n -is [Management.Automation.Language.AssignmentStatementAst] -and $n.Left.Extent.Text -eq '$emailWork' }, $true)
$emailThreads = @{}
foreach ($id in @('thread1', 'thread2')) {
    $emailThreads[$id] = [Collections.Generic.List[object]]::new()
    $emailThreads[$id].Add([pscustomobject]@{ id = "$id-parent" })
    $emailThreads[$id].Add([pscustomobject]@{ id = "$id-reply" })
}
. ([scriptblock]::Create($assignment.Extent.Text))
if ($emailWork.Count -ne 2) { throw 'Incorrect thread count.' }
foreach ($work in $emailWork) {
    if ($work.Records.Count -ne 2 -or $work.Records[0].id -notlike '*-parent' -or $work.Records[1].id -notlike '*-reply') { throw 'Thread grouping or reply order was lost.' }
}
Write-Output 'Email worker preparation tests passed.'
