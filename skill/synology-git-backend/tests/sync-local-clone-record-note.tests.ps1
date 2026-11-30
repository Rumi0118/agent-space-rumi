# sync-local-clone-record-note.tests.ps1 -- offline tests of the record-note and sync-local-clone actions (v2.36.0).
# Mode: Offline
# SPEC-8.6  concurrent operations / git queue sheet: record-note writes one NOTE row; sync-local-clone failures are written to the sheet
# The sheet is a file-backed fake (SGB_QUEUE_FAKE_FILE); the NAS is the offline fixture (ssh/scp stubs). Nothing leaves the machine.
# ASCII only. PS 5.1 compatible.
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'fixtures\offline-fixture.ps1')
$assetDir = Split-Path $PSScriptRoot -Parent
$backend = Join-Path $assetDir 'synology-git-backend.ps1'
$module = Join-Path $assetDir 'git-queue-sheet.ps1'
$u8 = [Text.UTF8Encoding]::new($false)
$fails = 0
function Check([string]$name, [bool]$ok, [string]$detail = '') {
    if ($ok) { Write-Output "  ok   $name" } else { Write-Output "  FAIL $name $detail"; $script:fails++ }
}
function Txt($r) { return ($r.Output -join ' | ') }
function Get-Result($r) {
    $l = @($r.Output | Where-Object { $_ -match '^\s*\{.*"status"' }) | Select-Object -Last 1
    if (-not $l) { return $null }
    try { return ($l | ConvertFrom-Json) } catch { return $null }
}
. $module
$QL = $script:SgbQL
function Read-Sheet([string]$Path) {
    $out = New-Object System.Collections.ArrayList
    if (-not (Test-Path -LiteralPath $Path)) { return , $out }
    $j = [IO.File]::ReadAllText($Path, [Text.Encoding]::UTF8) | ConvertFrom-Json
    foreach ($row in $j.values) {
        $c = @(@($row) | ForEach-Object { [string]$_ })
        $raw = $c.Count
        while ($c.Count -lt 13) { $c += '' }
        if ($c[0] -eq $QL.Header[0]) { continue }
        [void]$out.Add([pscustomobject]@{ Token = $c[0]; Repo = $c[2]; Action = $c[3]; Status = $c[4]; Result = $c[7]
                Summary = $c[8]; Detail = $c[9]; Held = $c[10]; Note = $c[11]; Version = $c[12]; RawCount = $raw })
    }
    return , $out
}

# ======================= describe / ValidateSet (criteria 1, 9) =======================
$src = [IO.File]::ReadAllText($backend)
$vs = [regex]::Match($src, "\[ValidateSet\(([^)]*)\)\]\s*\[string\]\`$Action").Groups[1].Value
Check 'D1 ValidateSet has record-note' ($vs -match "'record-note'")
$fx = New-OfflineFixture -SeedFiles @{ 'README.md' = "seed`n" } -Name 'rn'
try {
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action describe
    $t = Txt $r
    Check 'D2 describe capabilities list record-note' ($t -match 'record-note') $t

    # ======================= record-note (criteria 2-4) =======================
    $sheet = Join-Path $fx.Root 'rn-sheet.json'
    $backlog = Join-Path $fx.Root 'rn-backlog.jsonl'
    $qe = @{ SGB_QUEUE_FAKE_FILE = $sheet; SGB_QUEUE_POLL_SEC = '1'; SGB_QUEUE_BACKLOG = $backlog; SGB_QUEUE_NOTE = 'job-n' }
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action record-note -BackendArgs @('-Summary', 'reset went wrong', '-Detail', 'clone went back to an old commit') -Env $qe
    $rows = Read-Sheet $sheet
    $notes = @($rows | Where-Object { $_.Action -eq 'record-note' })
    Check 'N1 record-note exits 0 with COMPLETED' ($r.ExitCode -eq 0 -and (Get-Result $r).status -eq 'COMPLETED') "exit=$($r.ExitCode) $(Txt $r)"
    Check 'N2 exactly one NOTE row' ($notes.Count -eq 1 -and $notes[0].Result -match '^NOTE') "n=$($notes.Count)"
    $n = if ($notes.Count -ge 1) { $notes[0] } else { $null }
    Check 'N3 row has 13 cells and status done' ($n -and $n.RawCount -eq 13 -and $n.Status -eq $QL.Done)
    Check 'N4 I is the summary and J the detail' ($n -and $n.Summary -eq 'reset went wrong' -and $n.Detail -eq 'clone went back to an old commit') "I=$($n.Summary) J=$($n.Detail)"
    Check 'N5 L is SGB_QUEUE_NOTE and M the version' ($n -and $n.Note -eq 'job-n' -and $n.Version -eq $script:SgbQVersion) "L=$($n.Note) M=$($n.Version)"
    Check 'N6 K is a UTC timestamp' ($n -and $n.Held -match '^\d{4}-\d\d-\d\dT\d\d:\d\d:\d\dZ$') "K=$($n.Held)"

    # secrets masked
    $sheet2 = Join-Path $fx.Root 'rn-sheet2.json'
    $qe2 = @{ SGB_QUEUE_FAKE_FILE = $sheet2; SGB_QUEUE_POLL_SEC = '1'; SGB_QUEUE_BACKLOG = (Join-Path $fx.Root 'rn-backlog2.jsonl') }
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action record-note -BackendArgs @('-Summary', 'login password=hunter2 failed', '-Detail', 'used token: abc123 on host') -Env $qe2
    $raw2 = if (Test-Path $sheet2) { [IO.File]::ReadAllText($sheet2) } else { '' }
    $n2 = @(Read-Sheet $sheet2 | Where-Object { $_.Action -eq 'record-note' })
    Check 'M1 secrets are not in the sheet' ($n2.Count -eq 1 -and $raw2 -notmatch 'hunter2' -and $raw2 -notmatch 'abc123') $raw2
    Check 'M2 masked markers present' ($n2.Count -eq 1 -and $n2[0].Summary -match 'password=\*\*\*' -and $n2[0].Detail -match 'token: \*\*\*')

    # missing arguments
    $sheet3 = Join-Path $fx.Root 'rn-sheet3.json'
    $qe3 = @{ SGB_QUEUE_FAKE_FILE = $sheet3; SGB_QUEUE_POLL_SEC = '1'; SGB_QUEUE_BACKLOG = (Join-Path $fx.Root 'rn-backlog3.jsonl') }
    $r1 = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action record-note -BackendArgs @('-Detail', 'only detail') -Env $qe3
    $r2 = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action record-note -BackendArgs @('-Summary', 'only summary') -Env $qe3
    $cnt3 = @(Read-Sheet $sheet3 | Where-Object { $_.Action -eq 'record-note' }).Count
    Check 'A1 missing -Summary refused non-zero' ($r1.ExitCode -ne 0 -and (Get-Result $r1).code -eq 'ARGUMENT_INVALID') "exit=$($r1.ExitCode) $(Txt $r1)"
    Check 'A2 missing -Detail refused non-zero' ($r2.ExitCode -ne 0 -and (Get-Result $r2).code -eq 'ARGUMENT_INVALID') "exit=$($r2.ExitCode) $(Txt $r2)"
    Check 'A3 no row written on refusal' ($cnt3 -eq 0) "rows=$cnt3"

    # sheet down -> backlog, no throw
    $bl4 = Join-Path $fx.Root 'rn-backlog4.jsonl'
    $qe4 = @{ SGB_QUEUE_FAKE_FILE = (Join-Path $fx.Root 'rn-sheet4.json'); SGB_QUEUE_FAKE_FAIL = '1'; SGB_QUEUE_POLL_SEC = '1'; SGB_QUEUE_BACKLOG = $bl4 }
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action record-note -BackendArgs @('-Summary', 'down case', '-Detail', 'sheet unreachable') -Env $qe4
    $blTxt = if (Test-Path $bl4) { [IO.File]::ReadAllText($bl4) } else { '' }
    Check 'S1 sheet down does not fail the caller, code SHEET_DOWN' ($r.ExitCode -eq 0 -and (Get-Result $r).code -eq 'SHEET_DOWN') "exit=$($r.ExitCode) $(Txt $r)"
    Check 'S2 the note went to the backlog' ($blTxt -match 'record-note' -and $blTxt -match 'down case') $blTxt

    # queue off
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action record-note -BackendArgs @('-Summary', 's', '-Detail', 'd') -Env @{ SGB_QUEUE = 'off' }
    Check 'Q1 queue off is BLOCKED QUEUE_OFF, not an exception' ((Get-Result $r).code -eq 'QUEUE_OFF' -and (Get-Result $r).status -eq 'BLOCKED') "exit=$($r.ExitCode) $(Txt $r)"

    # -Result FAIL:<CODE> (v2.36.0)
    $sheet5 = Join-Path $fx.Root 'rn-sheet5.json'
    $qe5 = @{ SGB_QUEUE_FAKE_FILE = $sheet5; SGB_QUEUE_POLL_SEC = '1'; SGB_QUEUE_BACKLOG = (Join-Path $fx.Root 'rn-backlog5.jsonl') }
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action record-note -BackendArgs @('-Summary', 'precheck failed', '-Detail', 'branch=master blocked=a.txt', '-Result', 'FAIL:DIRTY_WORKTREE_AFTER_UPLOAD') -Env $qe5
    $n5 = @(Read-Sheet $sheet5 | Where-Object { $_.Action -eq 'record-note' })
    Check 'R1 -Result FAIL:<CODE> exits 0, one row with H = the value, I/J as given' ($r.ExitCode -eq 0 -and $n5.Count -eq 1 -and $n5[0].Result -ceq 'FAIL:DIRTY_WORKTREE_AFTER_UPLOAD' -and $n5[0].Summary -eq 'precheck failed' -and $n5[0].Detail -match 'blocked=a.txt') "exit=$($r.ExitCode) rows=$($n5.Count) $(Txt $r)"
    foreach ($bad in @('OK abc1234', 'NOTE', 'fail:x', 'FAIL:', 'FAIL:lower', 'FAIL:A B')) {
        $sh = Join-Path $fx.Root ('rn-bad-' + [Math]::Abs($bad.GetHashCode()) + '.json')
        $qb = @{ SGB_QUEUE_FAKE_FILE = $sh; SGB_QUEUE_POLL_SEC = '1'; SGB_QUEUE_BACKLOG = (Join-Path $fx.Root 'rn-backlog-bad.jsonl') }
        $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action record-note -BackendArgs @('-Summary', 's', '-Detail', 'd', '-Result', $bad) -Env $qb
        $g = Get-Result $r
        $cb = @(Read-Sheet $sh | Where-Object { $_.Action -eq 'record-note' }).Count
        Check "R2 bad -Result '$bad' is BLOCKED ARGUMENT_INVALID, exit non-zero, no row" ($r.ExitCode -ne 0 -and $g.status -eq 'BLOCKED' -and $g.code -eq 'ARGUMENT_INVALID' -and $cb -eq 0) "exit=$($r.ExitCode) rows=$cb $(Txt $r)"
    }
    $bl6 = Join-Path $fx.Root 'rn-backlog6.jsonl'
    $qe6 = @{ SGB_QUEUE_FAKE_FILE = (Join-Path $fx.Root 'rn-sheet6.json'); SGB_QUEUE_FAKE_FAIL = '1'; SGB_QUEUE_POLL_SEC = '1'; SGB_QUEUE_BACKLOG = $bl6 }
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action record-note -BackendArgs @('-Summary', 'down fail', '-Detail', 'd', '-Result', 'FAIL:REBASE_CONFLICT_ABORTED') -Env $qe6
    $bl6Txt = if (Test-Path $bl6) { [IO.File]::ReadAllText($bl6) } else { '' }
    Check 'R3 sheet down: -Result row goes to the backlog with the FAIL:<CODE> result, not NOTE' ($r.ExitCode -eq 0 -and $bl6Txt -match '"s":"FAIL:REBASE_CONFLICT_ABORTED"' -and $bl6Txt -notmatch '"s":"NOTE"') $bl6Txt
} finally { Remove-OfflineFixture $fx }

# ======================= sync-local-clone (criteria 1, 5-8) =======================
function Git-Head($d) { return ((Invoke-OfflineGit $d rev-parse HEAD) -join '').Trim() }
function New-Published($fx, [string]$File, [string]$Text) {
    # a commit made in a throwaway clone of the upstream and pushed there = "the published sha"
    $c2 = Join-Path $fx.Root ('c2-' + [guid]::NewGuid().ToString('N').Substring(0, 6))
    Invoke-OfflineGit $fx.Root -c core.autocrlf=false clone -q $fx.Upstream $c2 | Out-Null
    Invoke-OfflineGit $c2 config user.email 'fixture@test.invalid' | Out-Null
    Invoke-OfflineGit $c2 config user.name 'fixture' | Out-Null
    [IO.File]::WriteAllText((Join-Path $c2 $File), $Text, $u8)
    Invoke-OfflineGit $c2 add -A | Out-Null
    Invoke-OfflineGit $c2 commit -q -m "pub $File" | Out-Null
    Invoke-OfflineGit $c2 push -q origin master | Out-Null
    return (Git-Head $c2)
}
function New-LocalOnly($fx, [string]$File, [string]$Text) {
    [IO.File]::WriteAllText((Join-Path $fx.Clone $File), $Text, $u8)
    Invoke-OfflineGit $fx.Clone add -A | Out-Null
    Invoke-OfflineGit $fx.Clone commit -q -m "local $File" | Out-Null
    return (Git-Head $fx.Clone)
}
function Run-Sync($fx, [string]$Sha, [string]$Sheet) {
    $e = @{ SGB_QUEUE_FAKE_FILE = $Sheet; SGB_QUEUE_POLL_SEC = '1'; SGB_QUEUE_BACKLOG = ($Sheet + '.bl') }
    return (Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action sync-local-clone -BackendArgs @('-LocalRepo', $fx.Clone, '-Commit', $Sha) -Env $e)
}
function Sync-Row($sheet) { return @(Read-Sheet $sheet | Where-Object { $_.Action -eq 'sync-local-clone' }) }
function Backups($fx) { return @((Invoke-OfflineGit $fx.Clone branch --list 'backup/*') | ForEach-Object { $_.Trim().TrimStart('*').Trim() } | Where-Object { $_ }) }

$vs2 = [regex]::Match($src, "\[ValidateSet\(([^)]*)\)\]\s*\[string\]\`$Action").Groups[1].Value
Check 'D3 ValidateSet has sync-local-clone' ($vs2 -match "'sync-local-clone'")

# success: order realign -> verify -> backup -> reset
$fx2 = New-OfflineFixture -SeedFiles @{ 'README.md' = "seed`n" } -Name 'sc1'
try {
    $pub = New-Published $fx2 'pub.txt' "published`n"
    $loc = New-LocalOnly $fx2 'loc.txt' "local only`n"
    $nasBefore = Git-Head $fx2.Nas
    $sh = Join-Path $fx2.Root 'sc-sheet.json'
    $r = Run-Sync $fx2 $pub $sh
    $res = Get-Result $r
    $t = Txt $r
    Check 'D4 describe lists sync-local-clone' ((Txt (Invoke-FixtureBackend -Fixture $fx2 -Backend $backend -Action describe)) -match 'sync-local-clone')
    Check 'C1 success exits 0 COMPLETED' ($r.ExitCode -eq 0 -and $res -and $res.status -eq 'COMPLETED') "exit=$($r.ExitCode) $t"
    Check 'C2 NAS main tree was aligned to the upstream tip (realign ran)' ((Git-Head $fx2.Nas) -eq $pub -and $nasBefore -ne $pub)
    Check 'C3 local clone reset to origin/master' ((Git-Head $fx2.Clone) -eq $pub) "head=$(Git-Head $fx2.Clone)"
    $bk = @(Backups $fx2)
    Check 'C4 exactly one backup branch with a timestamp name' ($bk.Count -eq 1 -and $bk[0] -match '^backup/sync-local-clone-\d{14}') "bk=$($bk -join ',')"
    $bkSha = if ($bk.Count -ge 1) { ((Invoke-OfflineGit $fx2.Clone rev-parse $bk[0]) -join '').Trim() } else { '' }
    Check 'C5 backup points to the pre-reset local HEAD' ($bkSha -eq $loc) "bk=$bkSha loc=$loc"
    Check 'C6 output names the backup branch and before/after sha' ($bk.Count -ge 1 -and $t -match [regex]::Escape($bk[0]) -and $t -match $loc -and $t -match $pub) $t
    $se = if ($res) { ($res.side_effects -join ' | ') } else { '' }
    Check 'C7 side_effects list reset and backup' ($se -match 'reset' -and $se -match 'backup') $se
    Check 'C8 result commit is the new HEAD' ($res -and $res.commit -eq $pub) "commit=$($res.commit)"
} finally { Remove-OfflineFixture $fx2 }

# failure 1: realign fails (NAS main tree has an uncommitted tracked change)
$fx3 = New-OfflineFixture -SeedFiles @{ 'README.md' = "seed`n" } -Name 'sc2'
try {
    $pub = New-Published $fx3 'pub.txt' "published`n"
    $loc = New-LocalOnly $fx3 'loc.txt' "local only`n"
    [IO.File]::WriteAllText((Join-Path $fx3.Nas 'README.md'), "dirty nas`n", $u8)
    $sh = Join-Path $fx3.Root 'sc-sheet.json'
    $r = Run-Sync $fx3 $pub $sh; $res = Get-Result $r
    Check 'F1 realign failure stops non-zero' ($r.ExitCode -ne 0 -and $res -and $res.status -in @('BLOCKED', 'FAILED')) "exit=$($r.ExitCode) $(Txt $r)"
    Check 'F2 local HEAD unchanged, no backup' ((Git-Head $fx3.Clone) -eq $loc -and (Backups $fx3).Count -eq 0)
    $rw = Sync-Row $sh
    Check 'F3 sheet row names the failed step realign' ($rw.Count -eq 1 -and $rw[0].Summary -match 'realign') "n=$($rw.Count) I=$($rw[0].Summary)"
} finally { Remove-OfflineFixture $fx3 }

# failure 2: published sha is not in origin/master
$fx4 = New-OfflineFixture -SeedFiles @{ 'README.md' = "seed`n" } -Name 'sc3'
try {
    $pub = New-Published $fx4 'pub.txt' "published`n"
    $loc = New-LocalOnly $fx4 'loc.txt' "local only`n"
    $sh = Join-Path $fx4.Root 'sc-sheet.json'
    $r = Run-Sync $fx4 $loc $sh; $res = Get-Result $r
    Check 'F4 unpublished sha stops non-zero' ($r.ExitCode -ne 0 -and $res -and $res.status -in @('BLOCKED', 'FAILED')) "exit=$($r.ExitCode) $(Txt $r)"
    Check 'F5 local HEAD unchanged, no backup' ((Git-Head $fx4.Clone) -eq $loc -and (Backups $fx4).Count -eq 0)
    $rw = Sync-Row $sh
    Check 'F6 sheet row names the failed step verify' ($rw.Count -eq 1 -and $rw[0].Summary -match 'origin/master') "I=$($rw[0].Summary)"
} finally { Remove-OfflineFixture $fx4 }

# failure 3: backup branch cannot be created (a ref named backup blocks backup/...)
$fx5 = New-OfflineFixture -SeedFiles @{ 'README.md' = "seed`n" } -Name 'sc4'
try {
    $pub = New-Published $fx5 'pub.txt' "published`n"
    $loc = New-LocalOnly $fx5 'loc.txt' "local only`n"
    Invoke-OfflineGit $fx5.Clone branch backup | Out-Null
    $sh = Join-Path $fx5.Root 'sc-sheet.json'
    $r = Run-Sync $fx5 $pub $sh; $res = Get-Result $r
    Check 'F7 backup failure stops non-zero' ($r.ExitCode -ne 0 -and $res -and $res.status -in @('BLOCKED', 'FAILED')) "exit=$($r.ExitCode) $(Txt $r)"
    Check 'F8 local HEAD unchanged' ((Git-Head $fx5.Clone) -eq $loc)
    $rw = Sync-Row $sh
    Check 'F9 sheet row names the failed step backup' ($rw.Count -eq 1 -and $rw[0].Summary -match 'backup') "I=$($rw[0].Summary)"
    Check 'F10 result has safe_next_action' ($res -and $res.safe_next_action)
} finally { Remove-OfflineFixture $fx5 }

# dirty local clone is refused, nothing touched
$fx6 = New-OfflineFixture -SeedFiles @{ 'README.md' = "seed`n" } -Name 'sc5'
try {
    $pub = New-Published $fx6 'pub.txt' "published`n"
    $loc = New-LocalOnly $fx6 'loc.txt' "local only`n"
    [IO.File]::WriteAllText((Join-Path $fx6.Clone 'README.md'), "my unsaved work`n", $u8)
    $nasBefore = Git-Head $fx6.Nas
    $sh = Join-Path $fx6.Root 'sc-sheet.json'
    $r = Run-Sync $fx6 $pub $sh; $res = Get-Result $r
    Check 'G1 dirty clone refused BLOCKED non-zero' ($r.ExitCode -ne 0 -and $res -and $res.status -eq 'BLOCKED') "exit=$($r.ExitCode) $(Txt $r)"
    Check 'G2 HEAD and the edited file unchanged' ((Git-Head $fx6.Clone) -eq $loc -and ([IO.File]::ReadAllText((Join-Path $fx6.Clone 'README.md')) -eq "my unsaved work`n"))
    Check 'G3 no backup branch and NAS tree untouched' ((Backups $fx6).Count -eq 0 -and (Git-Head $fx6.Nas) -eq $nasBefore)
    $rw = Sync-Row $sh
    Check 'G4 sheet row written for the refusal' ($rw.Count -eq 1 -and $rw[0].Summary -match 'uncommitted') "I=$($rw[0].Summary)"
} finally { Remove-OfflineFixture $fx6 }

# ======================= version v2.36.0 (criterion 9) =======================
$hdr = [regex]::Match($src, '^# synology-git-backend\.ps1\s+\(v([0-9.]+)\)').Groups[1].Value
Check 'V1 header version comment is at least 2.36.0' ($hdr -match '^2\.(3[6-9]|[4-9][0-9])\.[0-9]+$') "header=$hdr"
$qsrc = [IO.File]::ReadAllText($module)
$qv = [regex]::Match($qsrc, "SgbQVersion\s*=\s*'([0-9.]+)'").Groups[1].Value
Check 'V2 SgbQVersion is at least 2.36.0' ($qv -match '^2\.(3[6-9]|[4-9][0-9])\.[0-9]+$') "SgbQVersion=$qv"
$fxv = New-OfflineFixture -SeedFiles @{ 'README.md' = "seed`n" } -Name 'ver'
try {
    $dv = Txt (Invoke-FixtureBackend -Fixture $fxv -Backend $backend -Action describe)
    Check 'V3 describe version is at least 2.36.0' ($dv -match '"version":"2\.(3[6-9]|[4-9][0-9])\.[0-9]+"') $dv
} finally { Remove-OfflineFixture $fxv }

if ($fails -gt 0) { Write-Output "sync-local-clone-record-note.tests: $fails FAIL"; exit 1 }
Write-Output 'sync-local-clone-record-note.tests: all ok'
exit 0
