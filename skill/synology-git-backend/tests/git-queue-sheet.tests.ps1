# git-queue-sheet.tests.ps1 -- offline tests of the git queue sheet (git-queue-sheet.ps1, v2.32.0).
# Mode: Offline
# SPEC-8.6  concurrent operations: several machines publish the same repo through the git queue sheet, FIFO per repo
# The sheet is a file-backed fake (SGB_QUEUE_FAKE_FILE); the NAS is the offline fixture (ssh/scp stubs). Nothing leaves the machine.
# Part A runs the backend end to end (OK, FAIL, LOCK_TIMEOUT, PUSHED_UNDER, queue-hold/-QueueToken/queue-release, CUT_IN,
# SHEET_DOWN + backlog flush, QUEUE_OFF, ARGUMENT_INVALID). Part B dot-sources the module and drives the row checks directly
# (ROW_LOST, ROW_CHANGED, STOLEN, STALE_TAKEOVER, FIFO order per repo, OTHER). ASCII only. PS 5.1 compatible.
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

# labels and JSON writer come from the module itself
. $module
$QL = $script:SgbQL

function Write-Sheet([string]$Path, $Rows) {
    $all = New-Object System.Collections.ArrayList
    [void]$all.Add([object[]]$QL.Header)
    foreach ($r in $Rows) { [void]$all.Add([object[]]@($r)) }
    [IO.File]::WriteAllText($Path, (ConvertTo-SgbQJson ([ordered]@{ values = $all })), $u8)
}
function Read-Sheet([string]$Path) {
    $out = New-Object System.Collections.ArrayList
    if (-not (Test-Path -LiteralPath $Path)) { return , $out }
    $j = [IO.File]::ReadAllText($Path, [Text.Encoding]::UTF8) | ConvertFrom-Json
    foreach ($row in $j.values) {
        $c = @(@($row) | ForEach-Object { [string]$_ })
        $raw = $c.Count
        while ($c.Count -lt 13) { $c += '' }
        if ($c[0] -eq $QL.Header[0]) { continue }
        [void]$out.Add([pscustomobject]@{ Token = $c[0]; Machine = $c[1]; Repo = $c[2]; Action = $c[3]; Status = $c[4]; Enter = $c[5]; Beat = $c[6]; Result = $c[7]
                Summary = $c[8]; Detail = $c[9]; Held = $c[10]; Note = $c[11]; Version = $c[12]; RawCount = $raw })
    }
    return , $out
}
function Rows-Of($Rows, [string]$Repo, [string]$Action) { return @($Rows | Where-Object { $_.Repo -eq $Repo -and $_.Action -eq $Action }) }
$now = Get-SgbQNow

# ======================= Part A: end to end =======================
$fx = New-OfflineFixture -SeedFiles @{ 'README.md' = "seed`n" } -Name 'gq'
try {
    $sheet = Join-Path $fx.Root 'sheet.json'
    $backlog = Join-Path $fx.Root 'backlog.jsonl'
    $qe = @{ SGB_QUEUE_FAKE_FILE = $sheet; SGB_QUEUE_POLL_SEC = '1'; SGB_QUEUE_BACKLOG = $backlog; SGB_QUEUE_NOTE = 'job-x' }
    $repo = $fx.RemoteRoot
    $seedSha = (Invoke-OfflineGit $fx.Clone rev-parse HEAD | Select-Object -First 1).Trim()

    # A1 OK: another repo holds its row; ours is not blocked by it and ends done + "OK <sha7>"
    Write-Sheet $sheet @(, @('other:1:aaaa', 'PC-X', '/other/repo', 'publish', $QL.Hold, $now, $now, ''))
    [IO.File]::WriteAllText((Join-Path $fx.Nas 'a.txt'), "A`n", $u8)
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action publish -BackendArgs @('-Paths', 'a.txt', '-Message', 'add a', '-IgnoreNoise', '-LockTimeoutSec', '20') -Env $qe
    $rows = Read-Sheet $sheet
    $mine = @(Rows-Of $rows $repo 'publish')
    Check 'A1 publish with the queue on succeeds' ($r.ExitCode -eq 0 -and (Get-Result $r).status -eq 'COMPLETED') "exit=$($r.ExitCode) $(Txt $r)"
    Check 'A1 one row for our repo, status done, result OK <sha7>' ($mine.Count -eq 1 -and $mine[0].Status -eq $QL.Done -and $mine[0].Result -match '^OK [0-9a-f]{7}$') "raw=$([IO.File]::ReadAllText($sheet)) repo=$repo"
    Check 'A1 the other repo hold row is untouched' (@($rows | Where-Object { $_.Token -eq 'other:1:aaaa' -and $_.Status -eq $QL.Hold }).Count -eq 1)
    Check 'A1 entered/heartbeat are UTC yyyy-MM-ddTHH:mm:ssZ' ($mine.Count -eq 1 -and $mine[0].Enter -match '^\d{4}-\d\d-\d\dT\d\d:\d\d:\d\dZ$' -and $mine[0].Beat -match 'Z$')
    $a1 = if ($mine.Count -ge 1) { $mine[0] } else { $null }
    Check 'C0 own row has 13 cells A-M and H stays a short code' ($a1 -and $a1.RawCount -eq 13 -and $a1.Result -match '^OK [0-9a-f]{7}$') "raw=$($a1.RawCount) result=$($a1.Result)"
    Check 'C1 OK row: I (summary) is blank' ($a1 -and $a1.Summary -eq '') "I=$($a1.Summary)"
    Check 'C2 OK row: J has branch= and commit=<sha7>' ($a1 -and $a1.Detail -match '(^| )branch=\S+' -and $a1.Detail -match '(^| )commit=[0-9a-f]{7}( |$)') "J=$($a1.Detail)"
    Check 'C3 K (held-at) is a UTC timestamp' ($a1 -and $a1.Held -match '^\d{4}-\d\d-\d\dT\d\d:\d\d:\d\dZ$') "K=$($a1.Held)"
    Check 'C4 L (job note) is SGB_QUEUE_NOTE' ($a1 -and $a1.Note -eq 'job-x') "L=$($a1.Note)"
    Check 'C5 M (version) is the backend version 2.36.0' ($a1 -and $a1.Version -match '^2\.(3[6-9]|[4-9][0-9])\.[0-9]+$') "M=$($a1.Version)"
    # README changes upstream after the seed (used by A4's stale-base write)
    [IO.File]::WriteAllText((Join-Path $fx.Nas 'README.md'), "changed upstream`n", $u8)
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action publish -BackendArgs @('-Paths', 'README.md', '-Message', 'readme', '-IgnoreNoise', '-LockTimeoutSec', '20') -Env $qe
    Check 'A1 second publish also ends OK' ((Get-Result $r).status -eq 'COMPLETED' -and @(Rows-Of (Read-Sheet $sheet) $repo 'publish').Count -eq 2) (Txt $r)

    # A2 FAIL: ssh unreachable -> result FAIL:<code>
    [IO.File]::WriteAllText((Join-Path $fx.Nas 'b.txt'), "B`n", $u8)
    $env2 = $qe.Clone(); $env2['SGB_STUB_FAIL'] = 'ssh'
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action publish -BackendArgs @('-Paths', 'b.txt', '-Message', 'add b', '-LockTimeoutSec', '3') -Env $env2
    $rows = Read-Sheet $sheet
    $f = @(Rows-Of $rows $repo 'publish') | Select-Object -Last 1
    Check 'A2 failed publish closes its row done with FAIL:<code>' ($r.ExitCode -ne 0 -and $f.Status -eq $QL.Done -and $f.Result -like 'FAIL:*') "result=$($f.Result) $(Txt $r)"
    Check 'C1 FAIL row: I holds a one-line message of at most 200 chars' ($f.Summary -ne '' -and $f.Summary.Length -le 200 -and $f.Summary -notmatch "[`r`n]") "I=$($f.Summary)"
    Check 'C1 FAIL row: H stays a short code (no message text)' ($f.Result -match '^FAIL:[A-Z_]+$') "H=$($f.Result)"

    # A3 queue-hold -> token; a publish without the token waits behind it and times out: LOCK_TIMEOUT:<holder>
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action queue-hold -BackendArgs @('-LockTimeoutSec', '10') -Env $qe
    $t1 = ''; foreach ($l in $r.Output) { if ($l -match '^QUEUE_TOKEN (\S+)$') { $t1 = $Matches[1] } }
    $res = Get-Result $r
    $rows = Read-Sheet $sheet
    Check 'A3 queue-hold prints QUEUE_TOKEN and COMPLETED QUEUE_HELD' ($t1 -and $res.status -eq 'COMPLETED' -and $res.code -eq 'QUEUE_HELD') (Txt $r)
    Check 'A3 queue-hold row is hold' (@($rows | Where-Object { $_.Token -eq $t1 -and $_.Status -eq $QL.Hold }).Count -eq 1)
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action publish -BackendArgs @('-Paths', 'b.txt', '-Message', 'add b', '-IgnoreNoise', '-LockTimeoutSec', '3') -Env $qe
    $res = Get-Result $r
    $rows = Read-Sheet $sheet
    $w = @(Rows-Of $rows $repo 'publish') | Select-Object -Last 1
    Check 'A3 publish behind the hold row is BLOCKED LOCK_TIMEOUT' ($r.ExitCode -ne 0 -and $res.code -eq 'LOCK_TIMEOUT') (Txt $r)
    Check 'A3 its row is done with LOCK_TIMEOUT:<holder token>' ($w.Status -eq $QL.Done -and $w.Result -eq "LOCK_TIMEOUT:$t1") "result=$($w.Result)"

    # A4 -QueueToken: a stale-based write inside the span -> PUSHED_UNDER, the row stays hold; queue-hold -QueueToken = heartbeat
    $f4 = Join-Path $fx.Clone 'README.md'; [IO.File]::WriteAllText($f4, "mine`n", $u8)
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action write -BackendArgs @('-RemotePath', 'README.md', '-LocalFile', $f4, '-BaseCommit', $seedSha, '-QueueToken', $t1) -Env $qe
    $res = Get-Result $r
    $rows = Read-Sheet $sheet
    $h = @($rows | Where-Object { $_.Token -eq $t1 })
    Check 'A4 stale-based write is BLOCKED UPLOAD_BASE_STALE' ($r.ExitCode -ne 0 -and $res.code -eq 'UPLOAD_BASE_STALE') (Txt $r)
    Check 'A4 token row stays hold (one row) with FAIL:UPLOAD_BASE_STALE and PUSHED_UNDER:<sha author>' ($h.Count -eq 1 -and $h[0].Status -eq $QL.Hold -and $h[0].Result -match 'FAIL:UPLOAD_BASE_STALE' -and $h[0].Result -match 'PUSHED_UNDER:[0-9a-f]{7} fixture') "rows=$($h.Count) result=$($h[0].Result)"
    Check 'C2 token row after a -BaseCommit write: J has base=<first 7 of -BaseCommit>' ($h.Count -eq 1 -and $h[0].Detail -match ('(^| )base=' + $seedSha.Substring(0, 7) + '( |$)')) "J=$($h[0].Detail)"
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action queue-hold -BackendArgs @('-QueueToken', $t1) -Env $qe
    $res = Get-Result $r
    Check 'A4 queue-hold -QueueToken refreshes the heartbeat: COMPLETED QUEUE_HEARTBEAT, still one hold row' ($res.code -eq 'QUEUE_HEARTBEAT' -and @((Read-Sheet $sheet) | Where-Object { $_.Token -eq $t1 -and $_.Status -eq $QL.Hold }).Count -eq 1) (Txt $r)

    # A5 queue-release without a token -> ARGUMENT_INVALID; with the token -> done
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action queue-release -Env $qe
    $res = Get-Result $r
    Check 'A5 queue-release without -QueueToken is BLOCKED ARGUMENT_INVALID' ($r.ExitCode -ne 0 -and $res.code -eq 'ARGUMENT_INVALID') (Txt $r)
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action queue-release -BackendArgs @('-QueueToken', $t1) -Env $qe
    $res = Get-Result $r
    $h = @((Read-Sheet $sheet) | Where-Object { $_.Token -eq $t1 })
    Check 'A5 queue-release closes the token row done, keeps its history' ($res.code -eq 'QUEUE_RELEASED' -and $h.Count -eq 1 -and $h[0].Status -eq $QL.Done -and $h[0].Result -match 'PUSHED_UNDER') "result=$($h[0].Result) $(Txt $r)"

    # A6 CUT_IN: first in the queue but the NAS lock is held by someone outside the queue
    $bash = Get-OfflineGitBash
    $lockDir = '/tmp/.sgb-lock-' + ($repo -replace '[^a-zA-Z0-9]', '_')
    & $bash -c "mkdir -p '$lockDir' && printf intruder-77 > '$lockDir/owner'" | Out-Null
    try {
        $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action publish -BackendArgs @('-Paths', 'b.txt', '-Message', 'add b', '-IgnoreNoise', '-LockTimeoutSec', '3') -Env $qe
    } finally { & $bash -c "rm -rf '$lockDir'" | Out-Null }
    $c = @(Rows-Of (Read-Sheet $sheet) $repo 'publish') | Select-Object -Last 1
    Check 'A6 lock held outside the queue: row done with LOCK_TIMEOUT:intruder-77 and CUT_IN:intruder-77' ($c.Status -eq $QL.Done -and $c.Result -match 'LOCK_TIMEOUT:intruder-77' -and $c.Result -match 'CUT_IN:intruder-77') "result=$($c.Result) $(Txt $r)"

    # A7 SHEET_DOWN: the sheet fails -> one WARN, publish goes on with the NAS lock, the result goes to the backlog
    $before = (Read-Sheet $sheet).Count
    $env7 = $qe.Clone(); $env7['SGB_QUEUE_FAKE_FAIL'] = '1'
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action publish -BackendArgs @('-Paths', 'b.txt', '-Message', 'add b', '-IgnoreNoise', '-LockTimeoutSec', '20') -Env $env7
    $warn = @($r.Output | Where-Object { $_ -match '^WARN: git queue sheet unavailable .*SHEET_DOWN$' })
    $bl = @(if (Test-Path -LiteralPath $backlog) { [IO.File]::ReadAllLines($backlog) | Where-Object { $_.Trim() } })
    Check 'A7 sheet down: publish still succeeds' ($r.ExitCode -eq 0) (Txt $r)
    Check 'A7 exactly one SHEET_DOWN WARN line' ($warn.Count -eq 1) (Txt $r)
    Check 'A7 one backlog line with OK <sha7>; SHEET_DOWN' ($bl.Count -eq 1 -and $bl[0] -match 'OK [0-9a-f]{7}; SHEET_DOWN') "backlog=$($bl -join ' / ')"
    Check 'A7 the sheet was not touched' ((Read-Sheet $sheet).Count -eq $before)
    $blo = $null; if ($bl.Count -eq 1) { try { $blo = $bl[0] | ConvertFrom-Json } catch { } }
    Check 'C8 backlog line carries i/j/k/l/v' ($blo -and $blo.PSObject.Properties['i'] -and $blo.PSObject.Properties['j'] -and $blo.PSObject.Properties['k'] -and $blo.l -eq 'job-x' -and $blo.v -match '^2\.(3[6-9]|[4-9][0-9])\.[0-9]+$') "backlog=$($bl -join ' / ')"
    Check 'C8 SHEET_DOWN row with no other message: i holds the SHEET_DOWN reason' ($blo -and [string]$blo.i -match 'fake sheet failure' -and ([string]$blo.i).Length -le 200) "i=$($blo.i)"
    # the next call with a working sheet appends the backlog as a done row and empties the backlog
    [IO.File]::WriteAllText((Join-Path $fx.Nas 'c.txt'), "C`n", $u8)
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action publish -BackendArgs @('-Paths', 'c.txt', '-Message', 'add c', '-IgnoreNoise', '-LockTimeoutSec', '20') -Env $qe
    $rows = Read-Sheet $sheet
    $flushed = @($rows | Where-Object { $_.Status -eq $QL.Done -and $_.Result -match 'SHEET_DOWN' })
    Check 'A7 next call flushes the backlog into a done row and removes the file' ($r.ExitCode -eq 0 -and $flushed.Count -eq 1 -and -not (Test-Path -LiteralPath $backlog)) "flushed=$($flushed.Count) $(Txt $r)"
    Check 'C8 flushed row writes I-M back from the backlog' ($flushed.Count -eq 1 -and $flushed[0].Summary -match 'fake sheet failure' -and $flushed[0].Note -eq 'job-x' -and $flushed[0].Version -match '^2\.(3[6-9]|[4-9][0-9])\.[0-9]+$' -and $flushed[0].Held -match 'Z$' -and $flushed[0].Detail -match 'commit=') "I=$($flushed[0].Summary) J=$($flushed[0].Detail) K=$($flushed[0].Held) L=$($flushed[0].Note) M=$($flushed[0].Version)"

    # A8 SGB_QUEUE=off: publishing ignores the sheet; queue actions say QUEUE_OFF
    $before = (Read-Sheet $sheet).Count
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action queue-hold -Env @{ SGB_QUEUE = 'off'; SGB_QUEUE_FAKE_FILE = $sheet }
    $res = Get-Result $r
    Check 'A8 SGB_QUEUE=off: queue-hold is BLOCKED QUEUE_OFF and the sheet is untouched' ($res.code -eq 'QUEUE_OFF' -and (Read-Sheet $sheet).Count -eq $before) (Txt $r)
} finally { Remove-OfflineFixture $fx }

# ======================= Part B: module row checks =======================
$tmpRoot = Join-Path ([IO.Path]::GetTempPath().TrimEnd('\')) ('sgb-offline-gqunit-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Path $tmpRoot | Out-Null
$savedEnv = @{}; foreach ($n in @('SGB_QUEUE', 'SGB_QUEUE_FAKE_FILE', 'SGB_QUEUE_FAKE_FAIL', 'SGB_QUEUE_POLL_SEC', 'SGB_QUEUE_BACKLOG', 'SGB_QUEUE_TAB', 'SGB_QUEUE_NOTE')) { $savedEnv[$n] = [Environment]::GetEnvironmentVariable($n, 'Process') }
function Reset-Q([string]$Name) {
    foreach ($n in $savedEnv.Keys) { [Environment]::SetEnvironmentVariable($n, $null, 'Process') }
    $p = Join-Path $tmpRoot "$Name.json"
    $env:SGB_QUEUE_FAKE_FILE = $p
    $env:SGB_QUEUE_POLL_SEC = '1'
    $env:SGB_QUEUE_BACKLOG = Join-Path $tmpRoot "$Name.backlog"
    . $module
    $script:SgbQ.On = $true; $script:SgbQ.Token = 'me:1:0001'; $script:SgbQ.Repo = '/r'; $script:SgbQ.Action = 'publish'
    return $p
}
$old = '2020-01-01T00:00:00Z'
try {
    # B1 ROW_LOST: our row is gone -> code ROW_LOST, row appended again
    $p = Reset-Q 'lost'; Write-Sheet $p @()
    Sync-SgbQOwnRow @($QL.Wait) $QL.Hold
    $m = @((Read-Sheet $p) | Where-Object { $_.Token -eq 'me:1:0001' })
    Check 'B1 lost row: re-appended as hold with ROW_LOST' ($m.Count -eq 1 -and $m[0].Status -eq $QL.Hold -and $m[0].Result -eq 'ROW_LOST') "result=$($m[0].Result)"

    # B2 ROW_CHANGED: someone edited our status -> fixed in place
    $p = Reset-Q 'changed'; Write-Sheet $p @(, @('me:1:0001', 'PC', '/r', 'publish', 'typo', $now, $now, ''))
    Sync-SgbQOwnRow @($QL.Wait) $QL.Hold
    $m = @((Read-Sheet $p) | Where-Object { $_.Token -eq 'me:1:0001' })
    Check 'B2 changed row: fixed in place (still one row) with ROW_CHANGED:typo' ($m.Count -eq 1 -and $m[0].Status -eq $QL.Hold -and $m[0].Result -eq 'ROW_CHANGED:typo') "rows=$($m.Count) result=$($m[0].Result)"

    # B3 STOLEN: our row was marked stale by another caller -> STOLEN:<who>, a new row is appended
    $p = Reset-Q 'stolen'; Write-Sheet $p @(, @('me:1:0001', 'PC', '/r', 'publish', $QL.Stale, $old, $old, 'STALE_TAKEOVER:thief:9:beef'))
    Sync-SgbQOwnRow @($QL.Wait) $QL.Hold
    $m = @((Read-Sheet $p) | Where-Object { $_.Token -eq 'me:1:0001' })
    Check 'B3 stolen row: STOLEN:thief:9:beef recorded on a new hold row' ($m.Count -eq 2 -and $m[1].Status -eq $QL.Hold -and $m[1].Result -eq 'STOLEN:thief:9:beef') "rows=$($m.Count) result=$($m[-1].Result)"

    # B4 STALE_TAKEOVER: a same-repo row ahead with no heartbeat for > 600 s is marked stale and we go first
    $p = Reset-Q 'stale'; Write-Sheet $p @(, @('dead:2:0002', 'PC-D', '/r', 'publish', $QL.Hold, $old, $old, ''))
    $threw = $false; try { Enter-SgbQueue -Repo '/r' -ActionName 'publish' -TimeoutSec 5 } catch { $threw = $true }
    $rows = Read-Sheet $p
    $d = @($rows | Where-Object { $_.Token -eq 'dead:2:0002' })
    $tok = $script:SgbQ.Token
    Check 'B4 dead row ahead: we pass (no timeout)' (-not $threw -and -not $script:SgbQ.Down)
    Check 'B4 dead row marked stale with STALE_TAKEOVER:<our token>' ($d[0].Status -eq $QL.Stale -and $d[0].Result -eq "STALE_TAKEOVER:$tok") "status=$($d[0].Status) result=$($d[0].Result)"

    # B5 FIFO per repo: a live same-repo row ahead blocks us (LOCK_TIMEOUT:<its token>); another repo's live row does not
    $p = Reset-Q 'fifo'; Write-Sheet $p @(
        @('first:3:0003', 'PC-A', '/r', 'publish', $QL.Wait, $now, (Get-SgbQNow), ''),
        @('else:4:0004', 'PC-B', '/other', 'publish', $QL.Hold, $now, (Get-SgbQNow), ''))
    $err = $null; try { Enter-SgbQueue -Repo '/r' -ActionName 'publish' -TimeoutSec 2 } catch { $err = $_.TargetObject; if (-not $err) { $err = $_.Exception } }
    $o = if ($err -and $err.PSObject.Properties['Owner']) { $err.Owner } else { "$err" }
    Check 'B5 same-repo live row ahead: LOCK_TIMEOUT owned by it' ($err -and $err.PSObject.Properties['Type'] -and $err.Type -eq 'LOCK_TIMEOUT' -and $o -eq 'first:3:0003') "got=$o"
    $p = Reset-Q 'fifo2'; Write-Sheet $p @(, @('else:4:0004', 'PC-B', '/other', 'publish', $QL.Hold, $now, (Get-SgbQNow), ''))
    $threw = $false; try { Enter-SgbQueue -Repo '/r' -ActionName 'publish' -TimeoutSec 2 } catch { $threw = $true }
    Check 'B5 other repo live row: not blocked' (-not $threw)
    # the row ahead finishes while we wait -> we go next
    $p = Reset-Q 'fifo3'; Write-Sheet $p @(, @('first:5:0005', 'PC-A', '/r', 'publish', $QL.Hold, $now, (Get-SgbQNow), ''))
    $job = Start-Job -ScriptBlock {
        param($mod, $path)
        $env:SGB_QUEUE_FAKE_FILE = $path
        . $mod
        Start-Sleep -Seconds 2
        $cells = @('first:5:0005', 'PC-A', '/r', 'publish', $script:SgbQL.Done, '', '', 'OK 1234567')
        [void](Invoke-SgbQSheet -Op 'update' -Range (Get-SgbQRange 'A2:H2') -Values @(, $cells))
    } -ArgumentList $module, $p
    $sw = [Diagnostics.Stopwatch]::StartNew()
    $threw = $false; try { Enter-SgbQueue -Repo '/r' -ActionName 'publish' -TimeoutSec 20 } catch { $threw = $true }
    $el = $sw.Elapsed.TotalSeconds
    Receive-Job $job -Wait -ErrorAction SilentlyContinue | Out-Null; Remove-Job $job -Force
    Check 'B5 row ahead finishes: we go after it (waited, no timeout)' (-not $threw -and $el -ge 1.5 -and $el -lt 15) "elapsed=$el"

    # B6 OTHER: a status that is neither success nor failure is recorded as OTHER:<status> <code>
    [void](Reset-Q 'other')
    $script:SgbLastStatus = 'PARTIAL'; $script:SgbLastCode = 'SOME_CODE'
    Check 'B6 PARTIAL -> OTHER:PARTIAL SOME_CODE' ((Get-SgbQPrimary) -eq 'OTHER:PARTIAL SOME_CODE') "got=$(Get-SgbQPrimary)"
    $script:SgbLastStatus = ''; $script:SgbLastCode = ''
    Check 'B6 no result at all -> OTHER:NO_RESULT' ((Get-SgbQPrimary) -eq 'OTHER:NO_RESULT')

    # B8 empty sheet: the header is written before our first row (header is row 1)
    $p = Reset-Q 'empty'; [IO.File]::WriteAllText($p, '{"values":[]}', $u8)
    $threw = $false; try { Enter-SgbQueue -Repo '/r' -ActionName 'publish' -TimeoutSec 5 } catch { $threw = $true }
    $first = @((([IO.File]::ReadAllText($p, [Text.Encoding]::UTF8) | ConvertFrom-Json).values)[0])
    Check 'B8 empty sheet: header is row 1, our row after it' (-not $threw -and [string]$first[0] -eq $QL.Header[0] -and (Read-Sheet $p).Count -eq 1) "row1=$($first -join ',')"

    # B7 quoted tab range: a tab name with a space/CJK is quoted for the CLI
    [void](Reset-Q 'range')
    Check 'B7 default tab range is quoted' ((Get-SgbQRange) -eq ("'" + $QL.Tab + "'!A:M"))

    # C6 old 8-column sheet: an old header and an 8-cell row are read (missing cells blank) and the header becomes 13 cells
    $p = Reset-Q 'oldhdr'
    $oldHdr = @($QL.Header | Select-Object -First 8)
    $oldAll = New-Object System.Collections.ArrayList
    [void]$oldAll.Add([object[]]$oldHdr)
    [void]$oldAll.Add([object[]]@('old:7:0007', 'PC-O', '/r', 'publish', $QL.Done, $old, $old, 'OK abcdef1'))
    [IO.File]::WriteAllText($p, (ConvertTo-SgbQJson ([ordered]@{ values = $oldAll })), $u8)
    $qr = Get-SgbQRows
    $o7 = @($qr | Where-Object { $_.Token -eq 'old:7:0007' })
    $hdr = @((([IO.File]::ReadAllText($p, [Text.Encoding]::UTF8) | ConvertFrom-Json).values)[0])
    Check 'C6 old 8-column row read with blank I-M' ($o7.Count -eq 1 -and $o7[0].Result -eq 'OK abcdef1' -and $null -ne $o7[0].PSObject.Properties['Summary'] -and [string]$o7[0].Summary -eq '' -and [string]$o7[0].Version -eq '') "n=$($o7.Count)"
    Check 'C6 old header upgraded to 13 cells' ($hdr.Count -eq 13 -and [string]$hdr[12] -eq [string]$QL.Header[12] -and $QL.Header.Count -eq 13) "hdr=$($hdr.Count)"

    # C7 stale takeover keeps the dead row's I-M cells
    $p = Reset-Q 'stale13'; Write-Sheet $p @(, @('dead:8:0008', 'PC-D', '/r', 'publish', $QL.Hold, $old, $old, '', 'sumX', 'detX', $old, 'noteX', '2.32.0'))
    $threw = $false; try { Enter-SgbQueue -Repo '/r' -ActionName 'publish' -TimeoutSec 5 } catch { $threw = $true }
    $d = @((Read-Sheet $p) | Where-Object { $_.Token -eq 'dead:8:0008' })
    Check 'C7 stale takeover keeps I-M' (-not $threw -and $d.Count -eq 1 -and $d[0].Status -eq $QL.Stale -and $d[0].Summary -eq 'sumX' -and $d[0].Detail -eq 'detX' -and $d[0].Held -eq $old -and $d[0].Note -eq 'noteX' -and $d[0].Version -eq '2.32.0') "sum=$($d[0].Summary) det=$($d[0].Detail) ver=$($d[0].Version)"
} finally {
    foreach ($n in $savedEnv.Keys) { [Environment]::SetEnvironmentVariable($n, $savedEnv[$n], 'Process') }
    Remove-Item -LiteralPath $tmpRoot -Recurse -Force -ErrorAction SilentlyContinue
}

if ($fails -eq 0) { Write-Output 'PASS git-queue-sheet.tests'; exit 0 }
Write-Output "FAIL git-queue-sheet.tests ($fails failed)"; exit 1
