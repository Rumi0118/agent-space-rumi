# outbox-submit.tests.ps1 -- offline tests of the outbox-submit action (async publish outbox, submit side).
# Mode: Offline
# SPEC-8.6  concurrent operations (SPEC section 11 ob-1): a session registers a publish request on the sheet and finishes: no NAS lock, no wait, no git on the NAS.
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

$src = [IO.File]::ReadAllText($backend)
$vs = [regex]::Match($src, "\[ValidateSet\(([^)]*)\)\]\s*\[string\]\`$Action").Groups[1].Value
Check 'S0 ValidateSet has outbox-submit' ($vs -match "'outbox-submit'")
Check 'S0b the pending status word exists' ([bool]$QL.Pending)

$fx = New-OfflineFixture -SeedFiles @{ 'README.md' = "seed`n" } -Name 'ob'
try {
    $sheet = Join-Path $fx.Root 'ob-sheet.json'
    $qe = @{ SGB_QUEUE_FAKE_FILE = $sheet; SGB_QUEUE_POLL_SEC = '1'; SGB_QUEUE_BACKLOG = (Join-Path $fx.Root 'ob-backlog.jsonl') }
    $sha = New-ClientCommit $fx 'one.txt'
    # another session holds the NAS lock for the whole test
    $san = $fx.RemoteRoot -replace '[^a-zA-Z0-9]', '_'
    $bash = Get-OfflineGitBash
    & $bash -c "mkdir -p '/tmp/.sgb-lock-$san' && printf '%s' other-session:1:1:abcd1234 > '/tmp/.sgb-lock-$san/owner'" | Out-Null
    $sw = [Diagnostics.Stopwatch]::StartNew()
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action outbox-submit -BackendArgs @('-LocalRepo', $fx.Clone, '-Commit', $sha, '-BranchName', 'master', '-LockTimeoutSec', '3') -Env $qe
    $sw.Stop()
    $res = Get-Result $r
    Check 'S1 submit while another holds the lock: exit 0 COMPLETED, no LOCK_TIMEOUT' ($r.ExitCode -eq 0 -and $res -and $res.status -eq 'COMPLETED' -and (Txt $r) -notmatch 'LOCK_TIMEOUT') "exit=$($r.ExitCode) $(Txt $r)"
    $rows = @((Read-Sheet $sheet).ToArray() | Where-Object { $_.Action -eq 'outbox' })
    Check 'S2 exactly one outbox row, status pending' ($rows.Count -eq 1 -and $rows[0].Status -eq $QL.Pending) "n=$($rows.Count)"
    Check 'S3 row detail names the commit and the branch' ($rows.Count -eq 1 -and $rows[0].Detail -match $sha -and $rows[0].Detail -match 'branch=master')
    $calls = @(Get-FixtureStubCalls $fx)
    Check 'S4 no ssh call touched the NAS main tree (the one lock try is allowed)' (@($calls | Where-Object { $_ -match 'git -C|cd .*&& git' }).Count -eq 0) ($calls -join ' ; ')
    $bpath = if ($rows.Count -eq 1 -and $rows[0].Detail -match 'bundle=(\S+)') { $Matches[1] } else { '' }
    $local = if ($bpath) { Join-Path ([IO.Path]::GetTempPath()) ($bpath.Substring(5) -replace '/', '\') } else { '' }
    Check 'S5 the bundle is on the NAS temp dir and verifies' ($local -and (Test-Path -LiteralPath $local) -and (Test-BundleOk $fx.Clone $local)) "bundle=$bpath"
    Check 'S6 the NAS main tree was not touched' (@(Invoke-OfflineGit $fx.Nas status --porcelain).Count -eq 0 -and [string]@(Invoke-OfflineGit $fx.Nas rev-parse HEAD)[0] -ne $sha)
}
finally { Remove-OfflineFixture $fx }
if ($fails -gt 0) { Write-Output "FAIL: $fails check(s) failed"; exit 1 }
Write-Output 'OUTBOX-TESTS: all ok'
exit 0
