# outbox-submit-drains.tests.ps1 -- offline tests of the submit try-lock (SPEC section 11 ob-1, ob-2).
# Mode: Offline
# SPEC-8.6  concurrent operations: after registering its row, outbox-submit tries the NAS lock exactly once and never waits (ob-1);
#           when it gets the lock it is the drainer and drains every pending row, its own included (ob-2); when another holds the
#           lock it finishes at once with no LOCK_TIMEOUT and leaves the row pending for the holder.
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


$fx = New-OfflineFixture -SeedFiles @{ 'README.md' = "seed`n" } -Name 'sd'
try {
    $sheet = Join-Path $fx.Root 'sd-sheet.json'
    $qe = @{ SGB_QUEUE_FAKE_FILE = $sheet; SGB_QUEUE_POLL_SEC = '1'; SGB_QUEUE_BACKLOG = (Join-Path $fx.Root 'sd-backlog.jsonl') }
    # G: lock held by another session -> submit registers, finishes at once, row stays pending, upstream unchanged
    Set-Lock $fx $true
    $shaA = New-FileCommit $fx 'a.txt' "A`n"
    $rA = Submit $fx $qe $shaA; Reset-Client $fx
    $resA = @(Get-Results $rA) | Select-Object -Last 1
    $tip0 = [string]@(Invoke-OfflineGit $fx.Upstream rev-parse master)[0]
    Check 'G-1 held lock: exit 0 COMPLETED, no LOCK_TIMEOUT' ($rA.ExitCode -eq 0 -and $resA -and $resA.status -eq 'COMPLETED' -and (Txt $rA) -notmatch 'LOCK_TIMEOUT') "exit=$($rA.ExitCode) $(Txt $rA)"
    $rows = @(Get-OutboxRows $sheet)
    Check 'G-2 held lock: row A is pending' ($rows.Count -eq 1 -and $rows[0].Status -eq $QL.Pending) "n=$($rows.Count)"
    Check 'G-3 held lock: upstream not changed' ([string]@(Invoke-OfflineGit $fx.Upstream rev-parse master)[0] -eq $tip0)
    # H: lock free -> the next submit gets the lock and drains row A and its own row B
    Set-Lock $fx $false
    $shaB = New-FileCommit $fx 'b.txt' "B`n"
    $rB = Submit $fx $qe $shaB; Reset-Client $fx
    $resB = @(Get-Results $rB) | Select-Object -Last 1
    Check 'H-1 free lock: exit 0 COMPLETED' ($rB.ExitCode -eq 0 -and $resB -and $resB.status -eq 'COMPLETED') "exit=$($rB.ExitCode) $(Txt $rB)"
    $rows = @(Get-OutboxRows $sheet)
    Check 'H-2 free lock: both rows done with a sha, none pending' ($rows.Count -eq 2 -and @($rows | Where-Object { $_.Status -eq $QL.Pending }).Count -eq 0 -and @($rows | Where-Object { $_.Result -match '^done [0-9a-f]{40}$' }).Count -eq 2) (($rows | ForEach-Object { $_.Result }) -join ',')
    $subj = (@(Invoke-OfflineGit $fx.Upstream log --format=%s master)) -join ','
    Check 'H-3 free lock: upstream has both commits' ($subj -match 'edit a.txt' -and $subj -match 'edit b.txt') $subj
    $san = $fx.RemoteRoot -replace '[^a-zA-Z0-9]', '_'
    $left = (& (Get-OfflineGitBash) -c "if [ -d '/tmp/.sgb-lock-$san' ]; then echo HELD; else echo GONE; fi") -join ''
    Check 'H-4 free lock: the NAS lock is released' ($left -eq 'GONE') $left
}
finally { Remove-OfflineFixture $fx }
if ($fails -gt 0) { Write-Host "FAIL: $fails check(s) failed"; exit 1 }
Write-Host 'OUTBOX-SUBMIT-DRAINS-TESTS: all ok'
exit 0
