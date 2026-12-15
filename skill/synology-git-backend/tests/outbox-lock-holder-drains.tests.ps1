# outbox-lock-holder-drains.tests.ps1 -- offline tests of "the lock holder drains" (SPEC section 11 ob-2, ob-3).
# Mode: Offline
# SPEC-8.6  concurrent operations: no dedicated drainer; whoever holds the NAS lock drains every pending row of the repo until none is
#           left before it releases the lock (ob-2); after the release it checks the sheet once more and, when rows are pending, tries
#           the lock again (ob-3).
# A row that appears while a drain runs is simulated with the ssh stub hook: a row is hidden (status changed) before the drain starts and
# a hook script puts it back to pending when the drain issues a matching ssh command (SGB_STUB_HOOK_MATCH / SGB_STUB_HOOK_FILE).
# The sheet is a file-backed fake (SGB_QUEUE_FAKE_FILE); the NAS is the offline fixture. Nothing leaves the machine.
# ASCII only. PS 5.1 compatible.
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'fixtures\offline-fixture.ps1')
$assetDir = Split-Path $PSScriptRoot -Parent
$backend = Join-Path $assetDir 'synology-git-backend.ps1'
$module = Join-Path $assetDir 'git-queue-sheet.ps1'
$fails = 0
function Check([string]$name, [bool]$ok, [string]$detail = '') {
    if ($ok) { Write-Host "  ok   $name" } else { Write-Host "  FAIL $name $detail"; $script:fails++ }
}
function Txt($r) { return ($r.Output -join ' | ') }
function Get-Results($r) {
    $out = @()
    foreach ($l in @($r.Output | Where-Object { $_ -match '^\s*\{.*"status"' })) { try { $out += , ($l | ConvertFrom-Json) } catch { } }
    return $out
}
. $module
$QL = $script:SgbQL
function Read-Sheet([string]$Path) {
    $out = New-Object System.Collections.ArrayList
    if (-not (Test-Path -LiteralPath $Path)) { return , $out }
    $j = [IO.File]::ReadAllText($Path, [Text.Encoding]::UTF8) | ConvertFrom-Json
    foreach ($row in $j.values) {
        $c = @(@($row) | ForEach-Object { [string]$_ })
        while ($c.Count -lt 13) { $c += '' }
        if ($c[0] -eq $QL.Header[0]) { continue }
        [void]$out.Add([pscustomobject]@{ Token = $c[0]; Repo = $c[2]; Action = $c[3]; Status = $c[4]; Result = $c[7]; Detail = $c[9] })
    }
    return , $out
}
function Get-OutboxRows([string]$Path) { return @((Read-Sheet $Path).ToArray() | Where-Object { $_.Action -eq 'outbox' }) }
function New-FileCommit($Fx, [string]$Name, [string]$Text) {
    [IO.File]::WriteAllText((Join-Path $Fx.Clone $Name), $Text)
    Invoke-OfflineGit $Fx.Clone add $Name | Out-Null
    Invoke-OfflineGit $Fx.Clone commit -q -m "edit $Name" | Out-Null
    return [string]@(Invoke-OfflineGit $Fx.Clone rev-parse HEAD)[0]
}
function Reset-Client($Fx) { Invoke-OfflineGit $Fx.Clone reset -q --hard origin/master | Out-Null }
function Submit($Fx, $Env, [string]$Sha) {
    return (Invoke-FixtureBackend -Fixture $Fx -Backend $backend -Action outbox-submit -BackendArgs @('-LocalRepo', $Fx.Clone, '-Commit', $Sha, '-BranchName', 'master', '-LockTimeoutSec', '3') -Env $Env)
}
# Writes a ps1 that sets the status cell of one sheet row (found by its token) to a literal word, or to the pending word.
function Write-SetStatusScript([string]$ScriptPath, [string]$Sheet, [string]$Token, [string]$Word) {
    $w = if ($Word -eq 'PENDING') { '[string]::new([char[]]@(0x5F85,0x8655,0x7406))' } else { "'$Word'" }
    $t = @"
`$ErrorActionPreference = 'Stop'
`$p = '$Sheet'; `$tok = '$Token'
`$j = [IO.File]::ReadAllText(`$p, [Text.Encoding]::UTF8) | ConvertFrom-Json
`$out = @()
foreach (`$r in `$j.values) { `$c = @(@(`$r) | ForEach-Object { [string]`$_ }); if (`$c[0] -eq `$tok) { `$c[4] = $w }; `$out += ,`$c }
`$o = [ordered]@{ values = `$out }
[IO.File]::WriteAllText(`$p, (`$o | ConvertTo-Json -Depth 4 -Compress), [Text.UTF8Encoding]::new(`$false))
"@
    [IO.File]::WriteAllText($ScriptPath, $t, [Text.UTF8Encoding]::new($false))
}
function Set-Lock($Fx, [bool]$Held) {
    $san = $Fx.RemoteRoot -replace '[^a-zA-Z0-9]', '_'
    $bash = Get-OfflineGitBash
    if ($Held) { & $bash -c "mkdir -p '/tmp/.sgb-lock-$san' && printf '%s' other-session:1:1:abcd1234 > '/tmp/.sgb-lock-$san/owner'" | Out-Null }
    else { & $bash -c "rm -f '/tmp/.sgb-lock-$san/owner'; rmdir '/tmp/.sgb-lock-$san' 2>/dev/null; true" | Out-Null }
}

function Invoke-Scenario([string]$Label, [string]$HookMatch) {
    $fx = New-OfflineFixture -SeedFiles @{ 'README.md' = "seed`n" } -Name 'lh'
    try {
        $sheet = Join-Path $fx.Root 'lh-sheet.json'
        $qe = @{ SGB_QUEUE_FAKE_FILE = $sheet; SGB_QUEUE_POLL_SEC = '1'; SGB_QUEUE_BACKLOG = (Join-Path $fx.Root 'lh-backlog.jsonl') }
        # two sessions register while another session holds the NAS lock, then the lock is free
        Set-Lock $fx $true
        $shaA = New-FileCommit $fx 'a.txt' "from A`n"; $rA = Submit $fx $qe $shaA; Reset-Client $fx
        $shaB = New-FileCommit $fx 'b.txt' "from B`n"; $rB = Submit $fx $qe $shaB; Reset-Client $fx
        Set-Lock $fx $false
        Check "$Label-0 both rows registered and pending" ($rA.ExitCode -eq 0 -and $rB.ExitCode -eq 0 -and @((Get-OutboxRows $sheet) | Where-Object { $_.Status -eq $QL.Pending }).Count -eq 2) "$(Txt $rA) $(Txt $rB)"
        $rowB = @(Get-OutboxRows $sheet | Where-Object { $_.Detail -match $shaB })[0]
        # row B is hidden from the drain's first look and shows up (pending) while the drain is running
        $hide = Join-Path $fx.Root 'hide.ps1'; $show = Join-Path $fx.Root 'show.ps1'
        Write-SetStatusScript $hide $sheet $rowB.Token 'hidden'
        Write-SetStatusScript $show $sheet $rowB.Token 'PENDING'
        & powershell -NoProfile -File $hide | Out-Null
        $env2 = @{}; foreach ($k in $qe.Keys) { $env2[$k] = $qe[$k] }
        $env2['SGB_STUB_HOOK_MATCH'] = $HookMatch; $env2['SGB_STUB_HOOK_FILE'] = $show
        $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action outbox-drain -Env $env2
        $res = @(Get-Results $r)
        $rows = Get-OutboxRows $sheet
        $a = @($rows | Where-Object { $_.Detail -match $shaA })[0]; $b = @($rows | Where-Object { $_.Detail -match $shaB })[0]
        Check "$Label-1 the drain call exits 0 and its last result is COMPLETED" ($r.ExitCode -eq 0 -and $res.Count -ge 1 -and $res[-1].status -eq 'COMPLETED') "exit=$($r.ExitCode) $(Txt $r)"
        Check "$Label-2 row A is done with a published sha" ($a -and $a.Status -eq $QL.Done -and $a.Result -match '^done [0-9a-f]{40}$') "A=$($a.Result)"
        Check "$Label-3 row B (appeared during the drain) is done in the same call" ($b -and $b.Status -eq $QL.Done -and $b.Result -match '^done [0-9a-f]{40}$') "B=$($b.Status) $($b.Result) :: $(Txt $r)"
        $subjects = @(Invoke-OfflineGit $fx.Upstream log --format=%s master) -join ','
        Check "$Label-4 upstream has both commits" ($subjects -match 'edit b.txt' -and $subjects -match 'edit a.txt') $subjects
        $lockDir = Join-Path ([IO.Path]::GetTempPath()) ('.sgb-lock-' + ($fx.RemoteRoot -replace '[^a-zA-Z0-9]', '_'))
        Check "$Label-5 the NAS lock is released at the end" (-not (Test-Path -LiteralPath $lockDir))
        return $res
    } finally { Remove-OfflineFixture $fx }
}

# E: ob-2 -- a row registered after the drain took its first look is worked in the same locked run (re-query before release)
$null = Invoke-Scenario 'E' 'HEAD:refs/heads'
# F: ob-3 -- a row registered after the last re-query, just before the lock release, is picked up by the re-check after the release
$resF = Invoke-Scenario 'F' 'then rm -rf'
Check 'F-6 the second round after the release reports its own result (two drain results)' (@($resF | Where-Object { $_.action -eq 'outbox-drain' }).Count -ge 2) "n=$(@($resF).Count)"

# G: ob-2/ob-3 -- an ordinary mutating call that held the lock is a lock holder too: after it released the lock it hands the pending row
# to a quiet drain; its own result stays the last stdout line and its exit code is its own
$fxG = New-OfflineFixture -SeedFiles @{ 'README.md' = "seed`
" } -Name 'lhg'
try {
    $sheetG = Join-Path $fxG.Root 'g-sheet.json'
    $qeG = @{ SGB_QUEUE_FAKE_FILE = $sheetG; SGB_QUEUE_POLL_SEC = '1'; SGB_QUEUE_BACKLOG = (Join-Path $fxG.Root 'g-backlog.jsonl') }
    Set-Lock $fxG $true
    $shaG = New-FileCommit $fxG 'g.txt' "from G`n"; $rG = Submit $fxG $qeG $shaG; Reset-Client $fxG
    Set-Lock $fxG $false
    Check 'G-0 the row is registered and pending' ($rG.ExitCode -eq 0 -and @((Get-OutboxRows $sheetG) | Where-Object { $_.Status -eq $QL.Pending }).Count -eq 1) (Txt $rG)
    $lf = Join-Path $fxG.Root 'w.txt'; [IO.File]::WriteAllText($lf, "written`n")
    $rw = Invoke-FixtureBackend -Fixture $fxG -Backend $backend -Action write -BackendArgs @('-RemotePath', 'w.txt', '-LocalFile', $lf, '-Message', 'write w') -Env $qeG
    $resW = @(Get-Results $rw)
    $rowG = @(Get-OutboxRows $sheetG | Where-Object { $_.Detail -match $shaG })[0]
    Check 'G-1 the ordinary call keeps its own result as the last result line and exit code 0' ($rw.ExitCode -eq 0 -and $resW.Count -ge 1 -and $resW[-1].action -eq 'write') "exit=$($rw.ExitCode) $(Txt $rw)"
    Check 'G-2 the pending row was drained by the lock holder after its release' ($rowG -and $rowG.Status -eq $QL.Done -and $rowG.Result -match '^done [0-9a-f]{40}$') "row=$($rowG.Status) $($rowG.Result) :: $(Txt $rw)"
    $subG = @(Invoke-OfflineGit $fxG.Upstream log --format=%s master) -join ','
    Check 'G-3 upstream has the drained commit' ($subG -match 'edit g.txt') $subG
} finally { Remove-OfflineFixture $fxG }

# H: ob-2/ob-3 -- a lock holder whose own result is not a success (here merge-ff of a branch that does not exist) is still a lock holder:
# it hands the pending row to the quiet drain, and its own exit code and result stay as they were
$fxH = New-OfflineFixture -SeedFiles @{ 'README.md' = "seed`n" } -Name 'lhh'
try {
    $sheetH = Join-Path $fxH.Root 'h-sheet.json'
    $qeH = @{ SGB_QUEUE_FAKE_FILE = $sheetH; SGB_QUEUE_POLL_SEC = '1'; SGB_QUEUE_BACKLOG = (Join-Path $fxH.Root 'h-backlog.jsonl') }
    Set-Lock $fxH $true
    $shaH = New-FileCommit $fxH 'h.txt' "from H`n"; $rH = Submit $fxH $qeH $shaH; Reset-Client $fxH
    Set-Lock $fxH $false
    Check 'H-0 the row is registered and pending' ($rH.ExitCode -eq 0 -and @((Get-OutboxRows $sheetH) | Where-Object { $_.Status -eq $QL.Pending }).Count -eq 1) (Txt $rH)
    $rf = Invoke-FixtureBackend -Fixture $fxH -Backend $backend -Action merge-ff -BackendArgs @('-BranchName', 'no-such-branch') -Env $qeH
    $rowH = @(Get-OutboxRows $sheetH | Where-Object { $_.Detail -match $shaH })[0]
    Check 'H-1 the failing holder keeps a non-zero exit code' ($rf.ExitCode -ne 0) "exit=$($rf.ExitCode) $(Txt $rf)"
    Check 'H-2 the pending row was drained by the failing lock holder after its release' ($rowH -and $rowH.Status -eq $QL.Done -and $rowH.Result -match '^done [0-9a-f]{40}$') "row=$($rowH.Status) $($rowH.Result) :: $(Txt $rf)"
    $subH = @(Invoke-OfflineGit $fxH.Upstream log --format=%s master) -join ','
    Check 'H-3 upstream has the drained commit' ($subH -match 'edit h.txt') $subH
} finally { Remove-OfflineFixture $fxH }

# I: ob-3 -- an outbox-drain that found nothing pending at its first look still re-checks the table after it released the lock:
# a row that shows up just before the release is picked up
$fxI = New-OfflineFixture -SeedFiles @{ 'README.md' = "seed`n" } -Name 'lhi'
try {
    $sheetI = Join-Path $fxI.Root 'i-sheet.json'
    $qeI = @{ SGB_QUEUE_FAKE_FILE = $sheetI; SGB_QUEUE_POLL_SEC = '1'; SGB_QUEUE_BACKLOG = (Join-Path $fxI.Root 'i-backlog.jsonl') }
    Set-Lock $fxI $true
    $shaI = New-FileCommit $fxI 'i.txt' "from I`n"; $rI = Submit $fxI $qeI $shaI; Reset-Client $fxI
    Set-Lock $fxI $false
    $rowI0 = @(Get-OutboxRows $sheetI | Where-Object { $_.Detail -match $shaI })[0]
    $hideI = Join-Path $fxI.Root 'hide.ps1'; $showI = Join-Path $fxI.Root 'show.ps1'
    Write-SetStatusScript $hideI $sheetI $rowI0.Token 'hidden'
    Write-SetStatusScript $showI $sheetI $rowI0.Token 'PENDING'
    & powershell -NoProfile -File $hideI | Out-Null
    Check 'I-0 nothing is pending at the first look' (@((Get-OutboxRows $sheetI) | Where-Object { $_.Status -eq $QL.Pending }).Count -eq 0)
    $envI = @{}; foreach ($k in $qeI.Keys) { $envI[$k] = $qeI[$k] }
    $envI['SGB_STUB_HOOK_MATCH'] = 'then rm -rf'; $envI['SGB_STUB_HOOK_FILE'] = $showI
    $ri = Invoke-FixtureBackend -Fixture $fxI -Backend $backend -Action outbox-drain -Env $envI
    $rowI = @(Get-OutboxRows $sheetI | Where-Object { $_.Detail -match $shaI })[0]
    Check 'I-1 the drain exits 0' ($ri.ExitCode -eq 0) "exit=$($ri.ExitCode) $(Txt $ri)"
    Check 'I-2 the row that appeared before the release was drained by the re-check' ($rowI -and $rowI.Status -eq $QL.Done -and $rowI.Result -match '^done [0-9a-f]{40}$') "row=$($rowI.Status) $($rowI.Result) :: $(Txt $ri)"
    $subI = @(Invoke-OfflineGit $fxI.Upstream log --format=%s master) -join ','
    Check 'I-3 upstream has the drained commit' ($subI -match 'edit i.txt') $subI
} finally { Remove-OfflineFixture $fxI }

# J: ob-2/ob-3 with a queue-hold span -- the caller's own Hold row blocks the quiet drain, so queue-release hands the pending row over
# once the Hold row is closed.
$fxJ = New-OfflineFixture -SeedFiles @{ 'README.md' = "seed`n" } -Name 'lhj'
try {
    $sheetJ = Join-Path $fxJ.Root 'j-sheet.json'
    $qeJ = @{ SGB_QUEUE_FAKE_FILE = $sheetJ; SGB_QUEUE_POLL_SEC = '1'; SGB_QUEUE_BACKLOG = (Join-Path $fxJ.Root 'j-backlog.jsonl') }
    $rh = Invoke-FixtureBackend -Fixture $fxJ -Backend $backend -Action queue-hold -Env $qeJ
    $tokJ = ''
    foreach ($l in $rh.Output) { if ($l -match '^QUEUE_TOKEN\s+(\S+)') { $tokJ = $Matches[1] } }
    $shaJ = New-FileCommit $fxJ 'j.txt' "from J`n"; $rJ = Submit $fxJ $qeJ $shaJ; Reset-Client $fxJ
    Check 'J-0 the row is registered and pending during the hold' ($tokJ -and $rJ.ExitCode -eq 0 -and @((Get-OutboxRows $sheetJ) | Where-Object { $_.Status -eq $QL.Pending }).Count -eq 1) "tok=$tokJ $(Txt $rJ)"
    $rw = Invoke-FixtureBackend -Fixture $fxJ -Backend $backend -Action merge-ff -BackendArgs @('-BranchName', 'no-such-branch', '-QueueToken', $tokJ) -Env $qeJ
    $rowW = @(Get-OutboxRows $sheetJ | Where-Object { $_.Detail -match $shaJ })[0]
    Check 'J-4 a lock-holding call inside the hold span drains the pending row itself' ($rowW -and $rowW.Status -eq $QL.Done -and $rowW.Result -match '^done [0-9a-f]{40}$') "row=$($rowW.Status) $($rowW.Result) :: $(Txt $rw)"
    $rr = Invoke-FixtureBackend -Fixture $fxJ -Backend $backend -Action queue-release -BackendArgs @('-QueueToken', $tokJ) -Env $qeJ
    $rowJ = @(Get-OutboxRows $sheetJ | Where-Object { $_.Detail -match $shaJ })[0]
    Check 'J-1 queue-release keeps its own exit code' ($rr.ExitCode -eq 0) "exit=$($rr.ExitCode) $(Txt $rr)"
    Check 'J-2 the pending row was drained after the Hold row closed' ($rowJ -and $rowJ.Status -eq $QL.Done -and $rowJ.Result -match '^done [0-9a-f]{40}$') "row=$($rowJ.Status) $($rowJ.Result) :: $(Txt $rr)"
    $subJ = @(Invoke-OfflineGit $fxJ.Upstream log --format=%s master) -join ','
    Check 'J-3 upstream has the drained commit' ($subJ -match 'edit j.txt') $subJ
} finally { Remove-OfflineFixture $fxJ }

# K: a drain that holds the lock and fails (the NAS main tree is on a detached HEAD) still hands over to one quiet drain after its release,
# so it takes the lock a second time; its own exit code stays non-zero.
$fxK = New-OfflineFixture -SeedFiles @{ 'README.md' = "seed`n" } -Name 'lhk'
try {
    $sheetK = Join-Path $fxK.Root 'k-sheet.json'
    $qeK = @{ SGB_QUEUE_FAKE_FILE = $sheetK; SGB_QUEUE_POLL_SEC = '1'; SGB_QUEUE_BACKLOG = (Join-Path $fxK.Root 'k-backlog.jsonl') }
    Invoke-OfflineGit $fxK.Nas checkout -q --detach | Out-Null
    $shaK = New-FileCommit $fxK 'k.txt' "from K`n"; $rK = Submit $fxK $qeK $shaK
    $locks = @(Get-FixtureStubCalls $fxK | Where-Object { $_ -match 'mkdir' -and $_ -match 'sgb-lock' }).Count
    Check 'K-1 the failing holder keeps a non-zero exit code' ($rK.ExitCode -ne 0) "exit=$($rK.ExitCode) $(Txt $rK)"
    Check 'K-2 the failing holder handed over (the lock was taken twice)' ($locks -ge 2) "locks=$locks"
} finally { Remove-OfflineFixture $fxK }

if ($fails -gt 0) { Write-Output "FAIL: $fails check(s) failed"; exit 1 }
Write-Output 'OUTBOX-LOCK-HOLDER-DRAINS-TESTS: all ok'
exit 0
