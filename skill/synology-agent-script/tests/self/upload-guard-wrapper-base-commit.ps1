#requires -Version 5.1
# The wrapper's git-sync-upload-ahead always calls the backend with the force switch, so the only upstream protection
# left is the backend's upload guard (v2.22.0), which needs the commit the upload was edited from. The wrapper must pass
# -BaseCommit (the origin/<branch> tip it just fetched and proved an ancestor of HEAD). Offline AST check of the wrapper
# source; the behavior with a stub backend is in tests/git-sync-upload-ahead.tests.ps1 (base-commit-forwarded).
$ErrorActionPreference = 'Stop'
$assetRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$src = Join-Path $assetRoot 'script\synology-agent-script.ps1'
if (-not (Test-Path -LiteralPath $src)) { Write-Host 'FAIL: wrapper script missing'; exit 1 }
$tokens = $null; $errs = $null
$ast = [System.Management.Automation.Language.Parser]::ParseFile($src, [ref]$tokens, [ref]$errs)
if ($errs -and $errs.Count) { Write-Host "FAIL: parse errors: $($errs[0].Message)"; exit 1 }
$fail = @()
$fn = $ast.Find({ param($n) $n -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $n.Name -eq 'Do-GitSyncUploadAhead' }, $true)
if (-not $fn) { Write-Host 'FAIL: Do-GitSyncUploadAhead not found'; exit 1 }
$assign = $fn.Body.Find({
    param($n)
    $n -is [System.Management.Automation.Language.AssignmentStatementAst] -and $n.Left.Extent.Text -eq '$backendArgs'
}, $true)
if (-not $assign) { $fail += '$backendArgs assignment not found' }
else {
    $ht = $assign.Right.Find({ param($n) $n -is [System.Management.Automation.Language.HashtableAst] }, $true)
    $keys = @($ht.KeyValuePairs | ForEach-Object { $_.Item1.Extent.Text.Trim("'").Trim('"') })
    $inline = $keys -contains 'BaseCommit'
    $later = @($fn.Body.FindAll({
        param($n)
        $n -is [System.Management.Automation.Language.AssignmentStatementAst] -and $n.Left.Extent.Text -match "^\`$backendArgs\[\s*['""]BaseCommit['""]\s*\]$"
    }, $true)).Count -gt 0
    if (-not ($inline -or $later)) { $fail += 'the backend argument table never carries BaseCommit' }
}
# the value comes from the fetched origin ref, not from HEAD or a constant
$body = $fn.Body.Extent.Text
if ($body -notmatch 'rev-parse[^\r\n]*origin/\$Branch') { $fail += 'BaseCommit is not derived from origin/$Branch with rev-parse' }
if ($fail.Count) { Write-Host ('FAIL: ' + ($fail -join '; ')); exit 1 }
Write-Host 'PASS'
exit 0
