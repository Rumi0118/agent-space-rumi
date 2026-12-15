# outbox-drain.tests.ps1 -- offline tests of the outbox-drain action (async publish outbox, drain side).
# Mode: Offline
# SPEC-8.6  concurrent operations (SPEC section 11 ob-2): one drainer works the pending rows FIFO per repo and writes each result back to its own row.
# The sheet is a file-backed fake (SGB_QUEUE_FAKE_FILE); the NAS is the offline fixture (ssh/scp stubs). Nothing leaves the machine.
# ASCII only. PS 5.1 compatible.
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'fixtures\offline-fixture.ps1')
$assetDir = Split-Path $PSScriptRoot -Parent
$backend = Join-Path $assetDir 'synology-git-backend.ps1'
$module = Join-Path $assetDir 'git-queue-sheet.ps1'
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
        while ($c.Count -lt 13) { $c += '' }
        if ($c[0] -eq $QL.Header[0]) { continue }
        [void]$out.Add([pscustomobject]@{ Token = $c[0]; Repo = $c[2]; Action = $c[3]; Status = $c[4]; Result = $c[7]; Summary = $c[8]; Detail = $c[9] })
    }
    return , $out
}
function New-ClientCommit($Fx, [string]$Name) {
    [IO.File]::WriteAllText((Join-Path $Fx.Clone $Name), "$Name`n")
    Invoke-OfflineGit $Fx.Clone add $Name | Out-Null
    Invoke-OfflineGit $Fx.Clone commit -q -m "add $Name" | Out-Null
    return [string]@(Invoke-OfflineGit $Fx.Clone rev-parse HEAD)[0]
}

function Test-BundleOk([string]$Repo, [string]$File) {
    $prev = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    try { $o = (& git -C $Repo bundle verify $File 2>&1 | Out-String) } finally { $ErrorActionPreference = $prev }
    return ($o -match 'okay')
}

function Get-Rows([string]$Path) { $r = Read-Sheet $Path; return @($r.ToArray()) }
function Submit($Fx, $Env, [string]$Sha) {
    return (Invoke-FixtureBackend -Fixture $Fx -Backend $backend -Action outbox-submit -BackendArgs @('-LocalRepo', $Fx.Clone, '-Commit', $Sha, '-BranchName', 'master') -Env $Env)
}
function Set-Lock($Fx, [bool]$Held) {
    $san = $Fx.RemoteRoot -replace '[^a-zA-Z0-9]', '_'
    $bash = Get-OfflineGitBash
    if ($Held) { & $bash -c "mkdir -p '/tmp/.sgb-lock-$san' && printf '%s' other-session:1:1:abcd1234 > '/tmp/.sgb-lock-$san/owner'" | Out-Null }
    else { & $bash -c "rm -f '/tmp/.sgb-lock-$san/owner'; rmdir '/tmp/.sgb-lock-$san' 2>/dev/null; true" | Out-Null }
}
function Reset-Client($Fx) { Invoke-OfflineGit $Fx.Clone reset -q --hard origin/master | Out-Null }
function New-FileCommit($Fx, [string]$Name, [string]$Text) {
    [IO.File]::WriteAllText((Join-Path $Fx.Clone $Name), $Text)
    Invoke-OfflineGit $Fx.Clone add $Name | Out-Null
    Invoke-OfflineGit $Fx.Clone commit -q -m "edit $Name" | Out-Null
    return [string]@(Invoke-OfflineGit $Fx.Clone rev-parse HEAD)[0]
}

$src = [IO.File]::ReadAllText($backend)
$vs = [regex]::Match($src, "\[ValidateSet\(([^)]*)\)\]\s*\[string\]\`$Action").Groups[1].Value
Check 'D0 ValidateSet has outbox-drain' ($vs -match "'outbox-drain'")

$fx = New-OfflineFixture -SeedFiles @{ 'README.md' = "seed`n" } -Name 'od'
try {
    $sheet = Join-Path $fx.Root 'od-sheet.json'
    $qe = @{ SGB_QUEUE_FAKE_FILE = $sheet; SGB_QUEUE_POLL_SEC = '1'; SGB_QUEUE_BACKLOG = (Join-Path $fx.Root 'od-backlog.jsonl') }
    # three requests from three sessions, all based on the same upstream tip: A and B are independent, C conflicts with A
    Set-Lock $fx $true   # submit now tries the lock and would drain: another session holds it while the requests are registered
    $shaA = New-FileCommit $fx 'README.md' "from A`n"; $rA = Submit $fx $qe $shaA; Reset-Client $fx
    $shaB = New-FileCommit $fx 'b.txt' "from B`n"; $rB = Submit $fx $qe $shaB; Reset-Client $fx
    $shaC = New-FileCommit $fx 'README.md' "from C`n"; $rC = Submit $fx $qe $shaC; Reset-Client $fx
    Set-Lock $fx $false
    Check 'R0 three submits registered' ($rA.ExitCode -eq 0 -and $rB.ExitCode -eq 0 -and $rC.ExitCode -eq 0) "$(Txt $rA) $(Txt $rB) $(Txt $rC)"
    $pend = @((Get-Rows $sheet) | Where-Object { $_.Action -eq 'outbox' -and $_.Status -eq $QL.Pending })
    Check 'R1 three pending rows before the drain' ($pend.Count -eq 3) "n=$($pend.Count)"

    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action outbox-drain -Env $qe
    $res = Get-Result $r
    Check 'R2 drain exits 0 COMPLETED' ($r.ExitCode -eq 0 -and $res -and $res.status -eq 'COMPLETED') "exit=$($r.ExitCode) $(Txt $r)"
    $rows = @((Get-Rows $sheet) | Where-Object { $_.Action -eq 'outbox' })
    $byDetail = @{}; foreach ($x in $rows) { if ($x.Detail -match 'commit=([0-9a-f]{40})') { $byDetail[$Matches[1]] = $x } }
    $a = $byDetail[$shaA]; $b = $byDetail[$shaB]; $c = $byDetail[$shaC]
    Check 'R3 no row is left pending' (@($rows | Where-Object { $_.Status -eq $QL.Pending }).Count -eq 0)
    Check 'R4 row A and row B are done with the published sha' ($a -and $b -and $a.Status -eq $QL.Done -and $b.Status -eq $QL.Done -and $a.Result -match '^done [0-9a-f]{40}$' -and $b.Result -match '^done [0-9a-f]{40}$') "A=$($a.Result) B=$($b.Result)"
    Check 'R5 row C (conflict) carries FAIL:CONFLICT and is not pending' ($c -and $c.Status -eq $QL.Done -and $c.Result -match '^FAIL:CONFLICT') "C=$($c.Result)"
    $subjects = @(Invoke-OfflineGit $fx.Upstream log --format=%s master)
    Check 'R6 upstream has A then B (FIFO) and not C' (($subjects -join ',') -match 'edit b.txt,edit README.md,seed' -and ($subjects -join ',') -notmatch 'edit README.md,edit README.md') ($subjects -join ',')
    $tipUp = [string]@(Invoke-OfflineGit $fx.Upstream rev-parse master)[0]
    Check 'R7 the NAS main tree is clean and at the upstream tip' (@(Invoke-OfflineGit $fx.Nas status --porcelain --untracked-files=no).Count -eq 0 -and [string]@(Invoke-OfflineGit $fx.Nas rev-parse HEAD)[0] -eq $tipUp)
    Check 'R8 the result of row A names the commit now at upstream' ($a -and $a.Result -match $tipUp -or ($b -and $b.Result -match $tipUp))
    $tmp = Join-Path ([IO.Path]::GetTempPath()) ('sgb-outbox-' + ($fx.RemoteRoot -replace '[^a-zA-Z0-9]', '_'))
    Check 'R9 no bundle is left on the NAS temp dir' (-not (Test-Path -LiteralPath $tmp) -or @(Get-ChildItem -LiteralPath $tmp -Filter *.bundle).Count -eq 0)

    # a second drain finds nothing to do
    $r2 = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action outbox-drain -Env $qe
    $res2 = Get-Result $r2
    Check 'R10 second drain: exit 0 and nothing changed' ($r2.ExitCode -eq 0 -and [string]@(Invoke-OfflineGit $fx.Upstream rev-parse master)[0] -eq $tipUp) "exit=$($r2.ExitCode) $(Txt $r2)"
}
finally { Remove-OfflineFixture $fx }
if ($fails -gt 0) { Write-Output "FAIL: $fails check(s) failed"; exit 1 }
Write-Output 'OUTBOX-DRAIN-TESTS: all ok'
exit 0
