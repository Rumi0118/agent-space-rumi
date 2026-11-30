#requires -Version 5.1
# executions-audit action (README bullet on executions-audit): lists, from the COMPLETE records of
# _audit.log, the executions artifact directories that are cleanup candidates; with -Archive each
# candidate goes through the existing archive-move flow only. Cases: describe/dispatch, list,
# fail-closed, archive, no-overwrite, no direct delete in the action source, docs.
# Portable: resolves paths via $PSScriptRoot, builds throwaway fixtures under $env:TEMP.
$ErrorActionPreference = 'Stop'

$skillRoot = Join-Path $PSScriptRoot '..\..'
$scriptPath = Join-Path $skillRoot 'script\synology-agent-script.ps1'
$failures = @()

function Run-Sas {
    param([string[]]$ArgList)
    $prev = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    $o = & powershell -NoProfile -ExecutionPolicy Bypass -File $scriptPath @ArgList 2>&1 | Out-String
    $code = $LASTEXITCODE
    $ErrorActionPreference = $prev
    return [pscustomobject]@{ Out = $o; Code = $code }
}

function New-Fixture {
    param([string]$Root)
    $ex = Join-Path $Root 'executions'
    New-Item -ItemType Directory -Path $ex -Force | Out-Null
    $log = @(
        "2026-01-01T00:00:00Z`texec-A`tCOMPLETE`titems=1",
        "2026-01-02T00:00:00Z`texec-B`tCOMPLETE`titems=1",
        "2026-01-03T00:00:00Z`texec-C`tREDESIGNING`titems=1",
        "this line is malformed"
    )
    [System.IO.File]::WriteAllLines((Join-Path $ex '_audit.log'), $log)
    foreach ($d in @('exec-A', 'cov-artifacts\exec-A', 'artifacts\exec-B', 'exec-C', 'other')) {
        $p = Join-Path $ex $d
        New-Item -ItemType Directory -Path $p -Force | Out-Null
        Set-Content -LiteralPath (Join-Path $p 'f.txt') -Value "data-$d"
    }
    Set-Content -LiteralPath (Join-Path $ex 'exec-B') -Value 'a file named like a COMPLETE id'
    return $ex
}

$suffix = [guid]::NewGuid().ToString('N')
$base = Join-Path $env:TEMP "executions-audit-test-$suffix"
New-Item -ItemType Directory -Path $base -Force | Out-Null
$work = Join-Path $env:TEMP "executions-audit-cwd-$suffix"
New-Item -ItemType Directory -Path $work -Force | Out-Null

try {
    # --- case 1: describe + dispatch ---
    $d = Run-Sas @('-Action', 'describe')
    try { $m = $d.Out | ConvertFrom-Json } catch { $m = $null }
    if (-not $m) { $failures += "describe output is not JSON: $($d.Out)" }
    else {
        if (@($m.actions) -notcontains 'executions-audit') { $failures += 'describe actions[] lacks executions-audit' }
        if ($m.version -notmatch '^v1\.1[01]\.\d+$') { $failures += "describe version is not v1.10.x/v1.11.x (got $($m.version))" }
    }
    $src = Get-Content -Raw -LiteralPath $scriptPath
    if ($src -notmatch "(?m)^\s*'executions-audit'\s*\{") { $failures += 'switch has no dispatch entry for executions-audit' }

    # --- case 2: list ---
    $ex = New-Fixture -Root (Join-Path $base 'list')
    $r = Run-Sas @('-Action', 'executions-audit', '-ExecutionsDir', $ex)
    $cand = @($r.Out -split "`r?`n" | Where-Object { $_ -match '^CANDIDATE ' })
    if ($r.Code -ne 0) { $failures += "list: exit code $($r.Code): $($r.Out)" }
    if ($cand.Count -ne 3) { $failures += "list: expected 3 CANDIDATE lines, got $($cand.Count): $($r.Out)" }
    foreach ($want in @((Join-Path $ex 'exec-A'), (Join-Path $ex 'cov-artifacts\exec-A'), (Join-Path $ex 'artifacts\exec-B'))) {
        if (@($cand | Where-Object { $_ -eq "CANDIDATE $want" }).Count -ne 1) { $failures += "list: missing CANDIDATE $want" }
    }
    if ($r.Out -match 'exec-C' -or $r.Out -match 'other') { $failures += 'list: a non-COMPLETE or unrelated entry was listed' }
    if ($r.Out -notmatch '(?m)^EXECUTIONS-AUDIT complete=2 candidates=3\s*$') { $failures += "list: summary line wrong: $($r.Out)" }
    foreach ($keep in @('exec-A', 'cov-artifacts\exec-A', 'artifacts\exec-B', 'exec-C', 'other', 'exec-B')) {
        if (-not (Test-Path -LiteralPath (Join-Path $ex $keep))) { $failures += "list: fixture path removed: $keep" }
    }

    # --- case 3: fail-closed ---
    $missingDir = Join-Path $base 'no-such-dir'
    $r = Run-Sas @('-Action', 'executions-audit', '-ExecutionsDir', $missingDir)
    if ($r.Code -eq 0) { $failures += 'fail-closed: missing dir exited 0' }
    if (($r.Out -replace '\s','') -notlike "*$($missingDir -replace '\s','')*") { $failures += 'fail-closed: error does not name the missing dir' }
    if ($r.Out -match 'CANDIDATE ') { $failures += 'fail-closed: CANDIDATE printed for a missing dir' }
    $noLog = Join-Path $base 'nolog'
    New-Item -ItemType Directory -Path (Join-Path $noLog 'exec-A') -Force | Out-Null
    $r = Run-Sas @('-Action', 'executions-audit', '-ExecutionsDir', $noLog)
    if ($r.Code -eq 0) { $failures += 'fail-closed: missing _audit.log exited 0' }
    if (($r.Out -replace '\s','') -notlike "*$($noLog -replace '\s','')*") { $failures += 'fail-closed: error does not name the dir lacking _audit.log' }
    if ($r.Out -match 'CANDIDATE ') { $failures += 'fail-closed: CANDIDATE printed without _audit.log' }

    # --- case 4: archive ---
    $ex = New-Fixture -Root (Join-Path $base 'arch')
    $dest = Join-Path $base 'arch-dest'
    New-Item -ItemType Directory -Path $dest -Force | Out-Null
    Push-Location -LiteralPath $work
    try { $r = Run-Sas @('-Action', 'executions-audit', '-ExecutionsDir', $ex, '-Archive', '-DestShare', $dest) } finally { Pop-Location }
    if ($r.Code -ne 0) { $failures += "archive: exit code $($r.Code): $($r.Out)" }
    $exName = Split-Path $ex -Leaf
    foreach ($z in @("$exName\exec-A.zip", 'cov-artifacts\exec-A.zip', 'artifacts\exec-B.zip')) {
        if (-not (Test-Path -LiteralPath (Join-Path $dest $z))) { $failures += "archive: missing zip $z" }
    }
    foreach ($gone in @('exec-A', 'cov-artifacts\exec-A', 'artifacts\exec-B')) {
        if (Test-Path -LiteralPath (Join-Path $ex $gone)) { $failures += "archive: candidate still present: $gone" }
    }
    foreach ($keep in @('exec-C', 'other', 'exec-B')) {
        if (-not (Test-Path -LiteralPath (Join-Path $ex $keep))) { $failures += "archive: non-candidate removed: $keep" }
    }
    if ($r.Out -notmatch 'archived=3') { $failures += "archive: summary lacks archived=3: $($r.Out)" }

    # --- case 5: no overwrite ---
    $ex = New-Fixture -Root (Join-Path $base 'skip')
    $dest = Join-Path $base 'skip-dest'
    $exName = Split-Path $ex -Leaf
    New-Item -ItemType Directory -Path (Join-Path $dest 'cov-artifacts') -Force | Out-Null
    $pre = Join-Path $dest 'cov-artifacts\exec-A.zip'
    [System.IO.File]::WriteAllBytes($pre, [byte[]](1, 2, 3, 4, 5))
    $preHash = (Get-FileHash -LiteralPath $pre -Algorithm SHA256).Hash
    Push-Location -LiteralPath $work
    try { $r = Run-Sas @('-Action', 'executions-audit', '-ExecutionsDir', $ex, '-Archive', '-DestShare', $dest) } finally { Pop-Location }
    if ($r.Code -ne 0) { $failures += "skip: exit code $($r.Code): $($r.Out)" }
    if ($r.Out -notmatch ('(?m)^SKIP-EXISTS ' + [regex]::Escape((Join-Path $ex 'cov-artifacts\exec-A')))) { $failures += "skip: no SKIP-EXISTS line: $($r.Out)" }
    if (-not (Test-Path -LiteralPath (Join-Path $ex 'cov-artifacts\exec-A'))) { $failures += 'skip: skipped candidate directory was removed' }
    if ((Get-FileHash -LiteralPath $pre -Algorithm SHA256).Hash -ne $preHash) { $failures += 'skip: existing zip was overwritten' }
    if (-not (Test-Path -LiteralPath (Join-Path $dest "$exName\exec-A.zip"))) { $failures += 'skip: other candidate was not archived' }
    if ($r.Out -notmatch 'skipped=1') { $failures += "skip: summary lacks skipped=1: $($r.Out)" }

    # --- case 6: no direct delete in the action source ---
    $lines = @(Get-Content -LiteralPath $scriptPath)
    $b = -1; $e = -1
    for ($i = 0; $i -lt $lines.Count; $i++) {
        if ($lines[$i] -match '^\s*# executions-audit begin\s*$') { $b = $i }
        if ($lines[$i] -match '^\s*# executions-audit end\s*$') { $e = $i }
    }
    if ($b -lt 0 -or $e -le $b) { $failures += 'source: executions-audit begin/end markers missing or out of order' }
    else {
        $blk = ($lines[($b + 1)..($e - 1)]) -join "`n"
        foreach ($bad in @('Remove-Item', 'Remove-Variable', 'rmdir', 'Delete(')) {
            if ($blk.Contains($bad)) { $failures += "source: block contains $bad" }
        }
        if (-not $blk.Contains('Do-ArchiveMove')) { $failures += 'source: block does not call Do-ArchiveMove' }
    }

    # --- case 7: docs ---
    $skill = Get-Content -Raw -LiteralPath (Join-Path $skillRoot 'SKILL.md')
    $readme = Get-Content -Raw -LiteralPath (Join-Path $skillRoot 'README.md')
    if ($skill -notmatch '(?m)^version:\s*v1\.1[01]\.\d+\s*$') { $failures += 'docs: SKILL.md version is not v1.10.x/v1.11.x' }
    if ($skill -notmatch '(?m)^#+\s.*executions-audit') { $failures += 'docs: SKILL.md has no executions-audit section' }
    foreach ($kw in @('-ExecutionsDir', '-Archive', 'archive-move', 'SKIP-EXISTS', 'COMPLETE', 'execution_id')) {
        if (-not $skill.Contains($kw)) { $failures += "docs: SKILL.md executions-audit text lacks $kw" }
    }
    if ($readme -notmatch 'executions-audit') { $failures += 'docs: README.md has no executions-audit bullet' }
} finally {
    Set-Location -LiteralPath $env:TEMP
    Remove-Item -LiteralPath $base -Recurse -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue
}

if ($failures.Count -gt 0) {
    Write-Host ("[FAIL] " + $failures.Count + " issue(s):")
    foreach ($f in $failures) { Write-Host ("  - " + $f) }
    exit 1
}
Write-Host "[PASS] executions-audit"
exit 0
