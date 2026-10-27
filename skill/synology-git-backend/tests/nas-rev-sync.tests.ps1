# nas-rev-sync.tests.ps1
# Mode: Offline
# SPEC-8.8  read-only action and its output parsing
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

    # Case 4 (b6r): the upstream section is a clean 40-hex sha; the OLD shapes (raw ls-remote line `<sha><TAB>refs/heads/<b>`,
    # or the glued `<sha>refs/heads/<b>` the b8 live publish printed) parse to just the sha. COUNT_UNKNOWN with upstream == head is
    # not "unknown": the commit is the tip, so 0/0 and known.
    $sha = '6dbd463af7fa96241487e2de6446a6afab150374'
    $other = '1111111111111111111111111111111111111111'
    $raw4 = @('DIRTY_START','DIRTY_END','HEAD_START',$sha,'HEAD_END','UPSTREAM_START',$sha,'UPSTREAM_END','COUNT_START',"0`t0",'COUNT_END')
    $r4 = ConvertTo-RevSyncResult -RawLines $raw4 -Branch 'master' -UpstreamRemote 'origin'
    Assert-Equal $r4.upstream_sha $sha 'case4 upstream_sha (clean)'
    Assert-Equal $r4.counts_known $true 'case4 counts_known'
    $raw4b = @('DIRTY_START','DIRTY_END','HEAD_START',$sha,'HEAD_END','UPSTREAM_START',($sha + "`trefs/heads/master"),'UPSTREAM_END','COUNT_START',"0`t0",'COUNT_END')
    $r4b = ConvertTo-RevSyncResult -RawLines $raw4b -Branch 'master' -UpstreamRemote 'origin'
    Assert-Equal $r4b.upstream_sha $sha 'case4b upstream_sha (sha TAB ref)'
    $raw4c = @('DIRTY_START','DIRTY_END','HEAD_START',$sha,'HEAD_END','UPSTREAM_START',($sha + 'refs/heads/master'),'UPSTREAM_END','COUNT_UNKNOWN')
    $r4c = ConvertTo-RevSyncResult -RawLines $raw4c -Branch 'master' -UpstreamRemote 'origin'
    Assert-Equal $r4c.upstream_sha $sha 'case4c upstream_sha (glued ref name, the b8 live output)'
    Assert-Equal $r4c.behind 0 'case4c behind (upstream == head)'
    Assert-Equal $r4c.ahead 0 'case4c ahead'
    Assert-Equal $r4c.counts_known $true 'case4c counts_known (upstream == head)'

    # Case 5: tip object really unknown -> counts_known false, ahead 0, behind 1, upstream_sha still just the sha
    $raw5 = @('DIRTY_START','DIRTY_END','HEAD_START',$sha,'HEAD_END','UPSTREAM_START',($other + "`trefs/heads/master"),'UPSTREAM_END','COUNT_UNKNOWN')
    $r5 = ConvertTo-RevSyncResult -RawLines $raw5 -Branch 'master' -UpstreamRemote 'origin'
    Assert-Equal $r5.counts_known $false 'case5 counts_known'
    Assert-Equal $r5.ahead 0 'case5 ahead'
    Assert-Equal $r5.behind 1 'case5 behind'
    Assert-Equal $r5.upstream_sha $other 'case5 upstream_sha'
}

if ($failures.Count -gt 0) {
    Write-Host ("[FAIL] " + $failures.Count + " issue(s):")
    foreach ($f in $failures) { Write-Host ("  - " + $f) }
    exit 1
}
Write-Host "[PASS] nas-rev-sync is read-only and its output parser classifies dirty/head/ahead-behind correctly"
exit 0
