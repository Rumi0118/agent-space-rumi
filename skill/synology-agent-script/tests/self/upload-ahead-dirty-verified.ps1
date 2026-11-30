#requires -Version 5.1
# git-sync-upload-ahead dirty-worktree result (v1.11.0): the upload is already verified (verify-published) before the local dirty
# check, so the dirty-worktree result carries verified = $true and says the local clone was not aligned; a stale index stat is
# refreshed (git update-index -q --refresh) before both status --porcelain checks so it is not reported as dirty.
# Offline: AST / text checks of the wrapper source, SKILL.md and README.md. The behaviour itself is tested in
# tests/git-sync-upload-ahead.tests.ps1 (-Only dirty-worktree-aborts | stale-stat-not-dirty).
$ErrorActionPreference = 'Stop'
$assetRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$src = Join-Path $assetRoot 'script\synology-agent-script.ps1'
$skillPath = Join-Path $assetRoot 'SKILL.md'
$readmePath = Join-Path $assetRoot 'README.md'
foreach ($p in @($src, $skillPath, $readmePath)) { if (-not (Test-Path -LiteralPath $p)) { Write-Host "FAIL: missing $p"; exit 1 } }
$tokens = $null; $errs = $null
$ast = [System.Management.Automation.Language.Parser]::ParseFile($src, [ref]$tokens, [ref]$errs)
if ($errs -and $errs.Count) { Write-Host "FAIL: parse errors: $($errs[0].Message)"; exit 1 }
$fail = @()
function FindFn([string]$name) { return $ast.Find({ param($n) $n -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $n.Name -eq $name }, $true) }
function VerNewer([string]$text) {
    # true when the first v<a>.<b>.<c> in $text is greater than v1.10.0
    $m = [regex]::Match($text, 'v(\d+)\.(\d+)\.(\d+)')
    if (-not $m.Success) { return $false }
    $a = [int]$m.Groups[1].Value; $b = [int]$m.Groups[2].Value
    return (($a -gt 1) -or ($a -eq 1 -and $b -gt 10))
}

# (a) the dirty-worktree failure result of Complete-UploadAlignment carries verified = $true
$cua = FindFn 'Complete-UploadAlignment'
if (-not $cua) { $fail += 'Complete-UploadAlignment not found' }
else {
    $body = $cua.Body.Extent.Text
    $i = $body.IndexOf("'dirty-worktree'")
    if ($i -lt 0) { $fail += "no 'dirty-worktree' result in Complete-UploadAlignment" }
    else {
        $tail = $body.Substring($i)
        $j = $tail.IndexOf('return $r')
        if ($j -lt 0) { $fail += 'dirty-worktree result is not returned through $r' }
        else {
            $seg = $tail.Substring(0, $j)
            if ($seg -notmatch 'verified\s*=\s*\$true') { $fail += 'dirty-worktree result does not carry verified = $true' }
            if ($seg -notmatch 'local_aligned\s*=\s*\$false') { $fail += 'dirty-worktree result does not carry local_aligned = $false' }
        }
    }
}

# (b) update-index and --refresh come before status --porcelain, in both functions that check for a dirty tree
foreach ($n in @('Complete-UploadAlignment', 'Invoke-DivergedRebase')) {
    $fn = FindFn $n
    if (-not $fn) { $fail += "$n not found"; continue }
    $b = $fn.Body.Extent.Text
    $iu = $b.IndexOf("'update-index'")
    $ir = $b.IndexOf("'--refresh'")
    $is = $b.IndexOf("'status', '--porcelain'")
    if ($iu -lt 0 -or $ir -lt 0) { $fail += "$n does not run git update-index --refresh"; continue }
    if ($is -lt 0) { $fail += "$n has no status --porcelain check"; continue }
    if (-not ($iu -lt $is -and $ir -lt $is)) { $fail += "$n runs update-index/--refresh after status --porcelain" }
}

# (c) version: wrapper header, describe and SKILL.md frontmatter are the same and newer than v1.10.0
$lines = Get-Content -LiteralPath $src
$hv = [regex]::Match($lines[0], 'synology-agent-script\.ps1\s+(v\d+\.\d+\.\d+)').Groups[1].Value
if (-not $hv -or -not (VerNewer $hv)) { $fail += "wrapper header version is not newer than v1.10.0: $($lines[0])" }
$desc = FindFn 'Do-Describe'
$dv = ''
if ($desc) { $dv = [regex]::Match($desc.Body.Extent.Text, "version\s*=\s*'(v\d+\.\d+\.\d+)'").Groups[1].Value }
if (-not $dv -or -not (VerNewer $dv)) { $fail += "describe version is not newer than v1.10.0: '$dv'" }
$skill = Get-Content -Raw -LiteralPath $skillPath
$sv = [regex]::Match($skill, '(?m)^version:\s*(v\d+\.\d+\.\d+)\s*$').Groups[1].Value
if (-not $sv -or -not (VerNewer $sv)) { $fail += "SKILL.md frontmatter version is not newer than v1.10.0: '$sv'" }
if ($hv -and $dv -and $sv -and -not (($hv -eq $dv) -and ($dv -eq $sv))) { $fail += "versions differ: header $hv describe $dv SKILL.md $sv" }

# (d) SKILL.md and README.md say the dirty-worktree result carries verified and that update-index refreshes the index
$readme = Get-Content -Raw -LiteralPath $readmePath
foreach ($doc in @(@('SKILL.md', $skill), @('README.md', $readme))) {
    $name = $doc[0]; $text = [string]$doc[1]
    if ($text -notmatch 'update-index') { $fail += "$name does not mention update-index" }
    $ok = $false
    foreach ($l in ($text -split "`n")) { if ($l -match 'dirty-worktree' -and $l -match 'verified') { $ok = $true } }
    if (-not $ok) { $fail += "$name has no line tying dirty-worktree to verified" }
}

if ($fail.Count -gt 0) { $fail | ForEach-Object { Write-Host "FAIL: $_" }; exit 1 }
Write-Host 'PASS: upload-ahead dirty-worktree result is verified, index refreshed before status, docs and versions in step'
exit 0
