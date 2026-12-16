# lock-holder-heartbeat.tests.ps1 -- offline tests of the lock holder's heartbeat (SPEC section 11 ob-4, ob-5).
# Mode: Offline
# SPEC-8.6  concurrent operations:
#   ob-4  the holder updates the owner file after every step; a holder whose owner file is older than 600 s is dead and the next
#         register/drain request takes the lock over and drains the pending rows; a live holder (fresh owner file) is left alone.
#   ob-5  a holder that stalled while another session took the lock checks, before its next mutating step, that the lock is still
#         its own; if not it stops, answers LOCK_LOST and starts no further step.
# The other session is simulated by writing another token into the lock's owner file (Set-Lock / the ssh stub hook
# SGB_STUB_HOOK_MATCH / SGB_STUB_HOOK_FILE). The queue sheet is a file-backed fake. Nothing leaves the machine.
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
function Get-LockDirName($Fx) { return ('/tmp/.sgb-lock-' + ($Fx.RemoteRoot -replace '[^a-zA-Z0-9]', '_')) }
# Another session holds the lock: its owner file holds a foreign token; AgeSec makes the owner file that many seconds old.
function Set-OtherHolder($Fx, [int]$AgeSec) {
    $d = Get-LockDirName $Fx
    $bash = Get-OfflineGitBash
    $ts = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds() - $AgeSec
    $touch = if ($AgeSec -gt 0) { "touch -d '@$ts' '$d/owner'" } else { 'true' }
    & $bash -c "mkdir -p '$d' && printf '%s' other-session:1:1:abcd1234 > '$d/owner' && $touch" | Out-Null
}
function Get-OwnerText($Fx) {
    $d = Get-LockDirName $Fx
    return (& (Get-OfflineGitBash) -c "if [ -f '$d/owner' ]; then cat '$d/owner'; else echo NONE; fi") -join ''
}

# ---- ob-4: dead holder is taken over, live holder is left alone --------------------------------------------------------
$fx = New-OfflineFixture -SeedFiles @{ 'README.md' = "seed`n" } -Name 'hb'
try {
    $sheet = Join-Path $fx.Root 'hb-sheet.json'
    $qe = @{ SGB_QUEUE_FAKE_FILE = $sheet; SGB_QUEUE_POLL_SEC = '1'; SGB_QUEUE_BACKLOG = (Join-Path $fx.Root 'hb-backlog.jsonl') }
    # live holder: owner file just written -> the register request does not take over, the row stays pending
    Set-OtherHolder $fx 0
    $shaA = New-FileCommit $fx 'a.txt' "from A`n"; $rA = Submit $fx $qe $shaA; Reset-Client $fx
    $rowsA = @(Get-OutboxRows $sheet)
    Check 'A-1 live holder: the request ends at once, exit 0' ($rA.ExitCode -eq 0) "exit=$($rA.ExitCode) $(Txt $rA)"
    Check 'A-2 live holder: the row stays pending' ($rowsA.Count -eq 1 -and $rowsA[0].Status -eq $QL.Pending) "n=$($rowsA.Count)"
    Check 'A-3 live holder: the lock still belongs to it' ((Get-OwnerText $fx) -eq 'other-session:1:1:abcd1234') (Get-OwnerText $fx)
    # dead holder: owner file 700 s old -> the next request takes the lock over and drains the pending row
    Set-OtherHolder $fx 700
    $shaB = New-FileCommit $fx 'b.txt' "from B`n"; $rB = Submit $fx $qe $shaB; Reset-Client $fx
    $rowsB = @(Get-OutboxRows $sheet)
    Check 'B-1 dead holder: the request exits 0' ($rB.ExitCode -eq 0) "exit=$($rB.ExitCode) $(Txt $rB)"
    Check 'B-2 dead holder: both rows are done with a published sha' ($rowsB.Count -eq 2 -and @($rowsB | Where-Object { $_.Result -match '^done [0-9a-f]{40}$' }).Count -eq 2) (($rowsB | ForEach-Object { "$($_.Status)/$($_.Result)" }) -join ',')
    $subj = (@(Invoke-OfflineGit $fx.Upstream log --format=%s master)) -join ','
    Check 'B-3 dead holder: upstream has both commits' ($subj -match 'edit a.txt' -and $subj -match 'edit b.txt') $subj
    Check 'B-4 dead holder: the taken-over lock is released at the end' ((Get-OwnerText $fx) -eq 'NONE') (Get-OwnerText $fx)
} finally { Remove-OfflineFixture $fx }

# ---- ob-4: the holder updates the owner file after a step; ob-5: it stops when the lock is no longer its own ------------
$fxC = New-OfflineFixture -SeedFiles @{ 'README.md' = "seed`n" } -Name 'hbc'
try {
    $qeC = @{ SGB_QUEUE_FAKE_FILE = (Join-Path $fxC.Root 'c-sheet.json'); SGB_QUEUE_POLL_SEC = '1'; SGB_QUEUE_BACKLOG = (Join-Path $fxC.Root 'c-backlog.jsonl') }
    $lf = Join-Path $fxC.Root 'w.txt'; [IO.File]::WriteAllText($lf, "written`n")
    $rC = Invoke-FixtureBackend -Fixture $fxC -Backend $backend -Action write -BackendArgs @('-RemotePath', 'w.txt', '-LocalFile', $lf, '-Message', 'write w') -Env $qeC
    $callsC = @(Get-FixtureStubCalls $fxC)
    Check 'C-1 a holder touches its owner file after a step' (@($callsC | Where-Object { $_ -match "touch '[^']*owner'" }).Count -ge 1) ($callsC -join ' // ')
    Check 'C-2 an undisturbed holder ends COMPLETED' ($rC.ExitCode -eq 0 -and @(Get-Results $rC)[-1].status -eq 'COMPLETED') (Txt $rC)
} finally { Remove-OfflineFixture $fxC }

$fxD = New-OfflineFixture -SeedFiles @{ 'README.md' = "seed`n" } -Name 'hbd'
try {
    $qeD = @{ SGB_QUEUE_FAKE_FILE = (Join-Path $fxD.Root 'd-sheet.json'); SGB_QUEUE_POLL_SEC = '1'; SGB_QUEUE_BACKLOG = (Join-Path $fxD.Root 'd-backlog.jsonl') }
    # the other session takes the lock between two steps of the holder: the hook swaps the owner token just before the holder's
    # first heartbeat / ownership probe runs (write-commit: upload, heartbeat, then the commit step that must not run)
    $bash = Get-OfflineGitBash
    $dir = Get-LockDirName $fxD
    $hook = Join-Path $fxD.Root 'swap.ps1'
    [IO.File]::WriteAllText($hook, "& '$bash' -c `"printf '%s' taker-over:2:2:efgh5678 > '$dir/owner'`" | Out-Null`r`n", [Text.UTF8Encoding]::new($false))
    $envD = @{}; foreach ($k in $qeD.Keys) { $envD[$k] = $qeD[$k] }
    $envD['SGB_STUB_HOOK_MATCH'] = "touch '[^']*owner'"; $envD['SGB_STUB_HOOK_FILE'] = $hook
    $headBefore = [string]@(Invoke-OfflineGit $fxD.Nas rev-parse HEAD)[0]
    $lfD = Join-Path $fxD.Root 'w.txt'; [IO.File]::WriteAllText($lfD, "written`n")
    $rD = Invoke-FixtureBackend -Fixture $fxD -Backend $backend -Action write-commit -BackendArgs @('-RemotePath', 'w.txt', '-LocalFile', $lfD, '-Message', 'write w') -Env $envD
    $resD = @(Get-Results $rD)[-1]
    $callsD = @(Get-FixtureStubCalls $fxD)
    $headAfter = [string]@(Invoke-OfflineGit $fxD.Nas rev-parse HEAD)[0]
    Check 'D-1 the holder answers FAILED LOCK_LOST with a non-zero exit' ($rD.ExitCode -ne 0 -and $resD -and $resD.status -eq 'FAILED' -and $resD.code -eq 'LOCK_LOST') "exit=$($rD.ExitCode) $(Txt $rD)"
    Check 'D-2 no commit step ran after the lock was lost' (@($callsD | Where-Object { $_ -match 'git commit|git add' }).Count -eq 0) ($callsD -join ' // ')
    Check 'D-3 the NAS main tree HEAD is unchanged' ($headBefore -eq $headAfter) "$headBefore $headAfter"
    $lsD = @(Invoke-OfflineGit $fxD.Nas ls-tree --name-only HEAD) -join ' '
    Check 'D-5 the commit step did not run: w.txt is not in the NAS HEAD tree' ($lsD -notmatch 'w\.txt') $lsD
    Check 'D-4 the new holder keeps the lock (the old holder does not release it)' ((Get-OwnerText $fxD) -eq 'taker-over:2:2:efgh5678') (Get-OwnerText $fxD)
} finally { Remove-OfflineFixture $fxD }

if ($fails -gt 0) { Write-Output "FAIL: $fails check(s) failed"; exit 1 }
Write-Output 'LOCK-HOLDER-HEARTBEAT-TESTS: all ok'
exit 0
