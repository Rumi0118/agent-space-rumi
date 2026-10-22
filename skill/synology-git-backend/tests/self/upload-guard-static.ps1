#requires -Version 5.1
# Upload guard wiring (v2.22.0), offline AST check. Every action that uploads a whole file must call
# Assert-UploadBasedOnUpstream before its upload and outside any force-conditional, the function itself must not read
# the force switch, and the param block must declare -BaseCommit. The end-to-end refusals are in tests/upload-guard.tests.ps1.
$ErrorActionPreference = 'Stop'
$assetRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$tool = 'synology-git-' + 'backend'
$src = Join-Path $assetRoot ($tool + '.ps1')
if (-not (Test-Path -LiteralPath $src)) { Write-Host "FAIL: $tool.ps1 missing"; exit 1 }
$tokens = $null; $errs = $null
$ast = [System.Management.Automation.Language.Parser]::ParseFile($src, [ref]$tokens, [ref]$errs)
if ($errs -and $errs.Count) { Write-Host "FAIL: parse errors: $($errs[0].Message)"; exit 1 }
$fail = @()
$guard = 'Assert-UploadBasedOnUpstream'
$copyTool = 'sc' + 'p'

# param block declares -BaseCommit
$declared = @($ast.ParamBlock.Parameters | ForEach-Object { $_.Name.VariablePath.UserPath })
if ($declared -notcontains 'BaseCommit') { $fail += 'param block does not declare -BaseCommit' }

# the guard function exists and does not read the force switch
$fn = $ast.Find({ param($n) $n -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $n.Name -eq $guard }, $true)
if (-not $fn) { $fail += "$guard is not defined" }
else {
    $reads = $fn.Body.FindAll({ param($n) $n -is [System.Management.Automation.Language.VariableExpressionAst] -and $n.VariablePath.UserPath -eq 'Force' }, $true)
    if ($reads.Count) { $fail += "$guard reads `$Force (the guard must not be waivable by the force switch)" }
}

# per action: guard call before the first upload command, not inside a force-conditional
$sw = $ast.Find({ param($n) $n -is [System.Management.Automation.Language.SwitchStatementAst] -and $n.Condition.Extent.Text.Trim() -eq '$Action' }, $true)
if (-not $sw) { $fail += 'the action switch was not found' }
else {
    foreach ($action in @('write', 'write-commit', 'push-files', 'sync-upload-ahead', 'archive-plan')) {
        $clause = $sw.Clauses | Where-Object { $_.Item1.Extent.Text.Trim().Trim("'").Trim('"') -eq $action } | Select-Object -First 1
        if (-not $clause) { $fail += "action '$action' not found in the switch"; continue }
        $body = $clause.Item2
        $uploads = @($body.FindAll({
            param($n)
            if ($n -isnot [System.Management.Automation.Language.CommandAst]) { return $false }
            $e = $n.CommandElements
            if ($e.Count -lt 2 -or $e[0].Extent.Text -ne $copyTool) { return $false }
            return ($e[$e.Count - 1].Extent.Text -match 'RemoteHost\}:')
        }, $true))
        if (-not $uploads.Count) { $fail += "action '$action': no upload command found (static check cannot anchor)"; continue }
        $firstUpload = ($uploads | Sort-Object { $_.Extent.StartOffset } | Select-Object -First 1)
        $calls = @($body.FindAll({ param($n) $n -is [System.Management.Automation.Language.CommandAst] -and $n.GetCommandName() -eq $guard }, $true))
        if (-not $calls.Count) { $fail += "action '$action' never calls $guard"; continue }
        $before = @($calls | Where-Object { $_.Extent.StartOffset -lt $firstUpload.Extent.StartOffset })
        if (-not $before.Count) { $fail += "action '$action' calls $guard only after its first upload"; continue }
        $waivable = $true
        foreach ($c in $before) {
            $p = $c.Parent; $inForce = $false
            while ($p -and $p -ne $body) {
                if ($p -is [System.Management.Automation.Language.IfStatementAst]) {
                    foreach ($cl in $p.Clauses) { if ($cl.Item1.Extent.Text -match '\$Force') { $inForce = $true } }
                }
                $p = $p.Parent
            }
            if (-not $inForce) { $waivable = $false }
        }
        if ($waivable) { $fail += "action '$action': every call to $guard before the upload sits inside a force-conditional" }
    }
}
if ($fail.Count) { Write-Host ('FAIL: ' + ($fail -join '; ')); exit 1 }
Write-Host 'PASS'
exit 0
