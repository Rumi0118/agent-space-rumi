# nas-rev-sync.tests.ps1
# Assert synology-git-backend.ps1's nas-rev-sync action is read-only (not in
# $mutatingActions) and that its output parser classifies dirty/clean,
# head sha, and ahead/behind counts correctly from canned remote output.
#
# Exit: 0 pass, 1 fail

$ErrorActionPreference = 'Stop'
$root = Join-Path $PSScriptRoot '..'
$failures = @()

$scriptPath = Join-Path $root 'synology-git-backend.ps1'
$parserPath = Join-Path $root 'nas-rev-sync-parser.ps1'

if (-not (Test-Path -LiteralPath $scriptPath)) {
    $failures += "synology-git-backend.ps1 missing: $scriptPath"
}
if (-not (Test-Path -LiteralPath $parserPath)) {
    $failures += "nas-rev-sync-parser.ps1 missing: $parserPath"
}

if ($failures.Count -eq 0) {
    $src = Get-Content -Raw -Encoding UTF8 $scriptPath

    if ($src -notmatch "'nas-rev-sync'") {
        $failures += "synology-git-backend.ps1 does not mention 'nas-rev-sync' anywhere (ValidateSet/switch case missing)"
    }
    if ($src -notmatch "\`$mutatingActions\s*=\s*@\(([^)]*)\)") {
        $failures += "could not locate `$mutatingActions definition in synology-git-backend.ps1"
    } elseif ($Matches[1] -match "'nas-rev-sync'") {
        $failures += "'nas-rev-sync' must NOT be a member of `$mutatingActions (it is read-only)"
    }

    . $parserPath

    function Assert-Equal($actual, $expected, $label) {
        if ("$actual" -ne "$expected") {
            $script:failures += "$label -- expected [$expected] got [$actual]"
        }
    }

    # Case 1: clean, up-to-date remote
    $raw1 = @('DIRTY_START','DIRTY_END','HEAD_START','abc123def456','HEAD_END','COUNT_START',"0`t0",'COUNT_END')
    $r1 = ConvertTo-RevSyncResult -RawLines $raw1 -Branch 'master' -UpstreamRemote 'origin'
    Assert-Equal $r1.dirty       $false 'case1 dirty'
    Assert-Equal $r1.head_sha    'abc123def456' 'case1 head_sha'
    Assert-Equal $r1.ahead       0 'case1 ahead'
    Assert-Equal $r1.behind      0 'case1 behind'
    Assert-Equal $r1.branch          'master' 'case1 branch'
    Assert-Equal $r1.upstream_remote 'origin' 'case1 upstream_remote'
    if ($r1.dirty_files.Count -ne 0) { $failures += "case1 dirty_files -- expected empty, got $($r1.dirty_files.Count) entries" }

    # Case 2: dirty remote with two porcelain lines
    $raw2 = @('DIRTY_START',' M some/path/file.ps1','?? new-file.txt','DIRTY_END','HEAD_START','deadbeef','HEAD_END','COUNT_START',"0`t0",'COUNT_END')
    $r2 = ConvertTo-RevSyncResult -RawLines $raw2 -Branch 'master' -UpstreamRemote 'origin'
    Assert-Equal $r2.dirty $true 'case2 dirty'
    if ($r2.dirty_files.Count -ne 2) { $failures += "case2 dirty_files -- expected 2, got $($r2.dirty_files.Count)" }
    if ($r2.dirty_files.Count -ge 1 -and ($r2.dirty_files[0] -notmatch 'file\.ps1')) {
        $failures += "case2 dirty_files[0] -- expected to match 'file.ps1', got [$($r2.dirty_files[0])]"
    }

    # Case 3: nonzero ahead/behind
    $raw3 = @('DIRTY_START','DIRTY_END','HEAD_START','cafef00d','HEAD_END','COUNT_START',"2`t5",'COUNT_END')
    $r3 = ConvertTo-RevSyncResult -RawLines $raw3 -Branch 'master' -UpstreamRemote 'origin'
    Assert-Equal $r3.ahead  2 'case3 ahead'
    Assert-Equal $r3.behind 5 'case3 behind'
}

if ($failures.Count -gt 0) {
    Write-Host ("[FAIL] " + $failures.Count + " issue(s):")
    foreach ($f in $failures) { Write-Host ("  - " + $f) }
    exit 1
}
Write-Host "[PASS] nas-rev-sync is read-only and its output parser classifies dirty/head/ahead-behind correctly"
exit 0
