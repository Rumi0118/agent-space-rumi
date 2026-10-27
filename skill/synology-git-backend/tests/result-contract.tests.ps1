# result-contract.tests.ps1
# Mode: Offline
# SPEC-8.8  result format, error codes and exit-code consistency: one result function, 12 fields, 5 statuses, distinct exit codes
# SPEC-6    standard result contract (status/code/repo/branch/action/requested_paths/commit/published/verified/side_effects/
#           requires_user_authorization/safe_next_action)
# Drives each status through the shared offline fixture and checks the LAST output line (JSON), the exit code and the source:
#   COMPLETED (publish) 0, ALREADY_SYNCED (remove of an absent path) 0, BLOCKED (missing argument / noise / lock timeout) 2,
#   FAILED (scp failure after the lock) 1, PARTIAL (nas-commit-native, upstream rejects the push, -WarnOnPushFailure) 3.
# ASCII only. Exit: 0 pass, 1 fail
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'fixtures\offline-fixture.ps1')
$backend = Join-Path (Split-Path $PSScriptRoot -Parent) 'synology-git-backend.ps1'
$u8 = [Text.UTF8Encoding]::new($false)
$script:fail = 0
function Check([string]$name, [bool]$ok, [string]$detail = '') { if ($ok) { Write-Host "PASS $name" } else { Write-Host "FAIL $name $detail"; $script:fail++ } }
function Up([string]$d, [string[]]$a) { (& git -C $d @a 2>&1 | ForEach-Object { "$_" }) -join "`n" }
function Get-Result($r) {
    $last = @($r.Output | Where-Object { "$_".Trim() -ne '' }) | Select-Object -Last 1
    try { return ("$last" | ConvertFrom-Json) } catch { return $null }
}
$fields = 'status', 'code', 'repo', 'branch', 'action', 'requested_paths', 'commit', 'published', 'verified', 'side_effects', 'requires_user_authorization', 'safe_next_action'
function Check12([string]$label, $res, $r) {
    $ok = ($null -ne $res) -and (@($fields | Where-Object { $res.PSObject.Properties.Name -notcontains $_ }).Count -eq 0)
    Check "$label last line is JSON with all 12 fields" $ok ($r.Output -join ' | ')
    return $ok
}
$exits = @{}
$fx = New-OfflineFixture -SeedFiles @{ 'README.md' = "seed`n" }
try {
    # COMPLETED: scoped publish
    [IO.File]::WriteAllText((Join-Path $fx.Nas 'a.txt'), "A`n", $u8)
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action publish -BackendArgs @('-Paths', 'a.txt', '-Message', 'add a')
    $res = Get-Result $r; $exits['COMPLETED'] = $r.ExitCode
    if (Check12 'COMPLETED' $res $r) {
        $tip = (Up $fx.Upstream @('rev-parse', 'master')).Trim()
        Check 'COMPLETED: status COMPLETED, exit 0, published true, commit equals the upstream tip' (($r.ExitCode -eq 0) -and $res.status -eq 'COMPLETED' -and $res.published -eq $true -and $res.commit -eq $tip -and "$($res.code)".Length -gt 0) "exit=$($r.ExitCode) $($r.Output -join ' | ')"
        Check 'COMPLETED: action, requested_paths and side_effects are filled' (($res.action -eq 'publish') -and (@($res.requested_paths) -contains 'a.txt') -and (@($res.side_effects).Count -gt 0))
        Check 'COMPLETED: verified is a boolean (upstream tip probed after the push)' ($res.verified -is [bool])
    }
    # ALREADY_SYNCED: removing a path that is not there
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action remove -BackendArgs @('-RemotePath', 'nothere.txt')
    $res = Get-Result $r; $exits['ALREADY_SYNCED'] = $r.ExitCode
    if (Check12 'ALREADY_SYNCED' $res $r) {
        Check 'ALREADY_SYNCED: status ALREADY_SYNCED, exit 0, no commit, nothing published' (($r.ExitCode -eq 0) -and $res.status -eq 'ALREADY_SYNCED' -and $null -eq $res.commit -and $res.published -eq $false) "exit=$($r.ExitCode) $($r.Output -join ' | ')"
    }
    # BLOCKED: required argument missing
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action remove
    $res = Get-Result $r; $exits['BLOCKED'] = $r.ExitCode
    if (Check12 'BLOCKED (argument)' $res $r) {
        Check 'BLOCKED: status BLOCKED, non-zero exit, a safe_next_action' (($r.ExitCode -ne 0) -and $res.status -eq 'BLOCKED' -and "$($res.safe_next_action)".Length -gt 0) "exit=$($r.ExitCode) $($r.Output -join ' | ')"
    }
    # BLOCKED: noise outside -Paths
    [IO.File]::WriteAllText((Join-Path $fx.Nas 'b.txt'), "B`n", $u8)
    [IO.File]::WriteAllText((Join-Path $fx.Nas 'noise.txt'), "noise`n", $u8)
    $before = (Up $fx.Upstream @('rev-parse', 'master')).Trim()
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action publish -BackendArgs @('-Paths', 'b.txt', '-Message', 'add b')
    $res = Get-Result $r
    if (Check12 'BLOCKED (noise)' $res $r) {
        Check 'BLOCKED (noise): BLOCKED, same non-zero exit as the argument case, upstream unchanged' (($r.ExitCode -eq $exits['BLOCKED']) -and $res.status -eq 'BLOCKED' -and ((Up $fx.Upstream @('rev-parse', 'master')).Trim() -eq $before) -and $res.published -eq $false) "exit=$($r.ExitCode) $($r.Output -join ' | ')"
    }
    # BLOCKED: lock timeout (a live holder owns the remote mutex). An ssh failure is NOT a lock timeout any more (FAILED SSH_UNREACHABLE,
    # see ssh-failclosed.tests.ps1), so the lock is genuinely held here: the lock dir and a fresh owner file exist on the "remote".
    $lockDir = '/tmp/.sgb-lock-' + ($fx.RemoteRoot -replace '[^a-zA-Z0-9]', '_')
    $gb = Get-OfflineGitBash
    & $gb -c "mkdir -p '$lockDir' && printf holder > '$lockDir/owner'"
    try {
        $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action remove -BackendArgs @('-RemotePath', 'b.txt', '-LockTimeoutSec', '1')
    } finally { & $gb -c "rm -r '$lockDir'" }
    $res = Get-Result $r
    if (Check12 'BLOCKED (lock timeout)' $res $r) {
        Check 'BLOCKED (lock timeout): code LOCK_TIMEOUT, BLOCKED, exit equals the BLOCKED exit' (($r.ExitCode -eq $exits['BLOCKED']) -and $res.status -eq 'BLOCKED' -and $res.code -eq 'LOCK_TIMEOUT') "exit=$($r.ExitCode) $($r.Output -join ' | ')"
    }
    # FAILED: scp fails after the lock was taken
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action publish -BackendArgs @('-Paths', 'b.txt', '-Message', 'add b', '-IgnoreNoise') -Env @{ SGB_STUB_FAIL = 'scp' }
    $res = Get-Result $r; $exits['FAILED'] = $r.ExitCode
    if (Check12 'FAILED' $res $r) {
        Check 'FAILED: status FAILED, non-zero exit, not published, no commit, upstream unchanged' (($r.ExitCode -ne 0) -and $res.status -eq 'FAILED' -and $res.published -eq $false -and $null -eq $res.commit -and ((Up $fx.Upstream @('rev-parse', 'master')).Trim() -eq $before)) "exit=$($r.ExitCode) $($r.Output -join ' | ')"
    }
    # PARTIAL: the commit lands on the NAS tree, the upstream rejects the push (-WarnOnPushFailure used to turn this into exit 0)
    $hook = Join-Path $fx.Upstream 'hooks\pre-receive'
    [IO.File]::WriteAllText($hook, "#!/bin/sh`necho rejected-by-test-hook >&2`nexit 1`n", $u8)
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action nas-commit-native -BackendArgs @('-BranchName', 'master', '-Message', 'partial', '-SkipRebase', '-Paths', 'b.txt,noise.txt')
    $res = Get-Result $r; $exits['PARTIAL'] = $r.ExitCode
    if (Check12 'PARTIAL' $res $r) {
        $nasHead = (Up $fx.Nas @('rev-parse', 'HEAD')).Trim()
        Check 'PARTIAL: status PARTIAL, non-zero exit, commit set, published false, upstream unchanged' (($r.ExitCode -ne 0) -and $res.status -eq 'PARTIAL' -and $res.published -eq $false -and $res.commit -eq $nasHead -and ((Up $fx.Upstream @('rev-parse', 'master')).Trim() -eq $before)) "exit=$($r.ExitCode) $($r.Output -join ' | ')"
    }
    Check 'PARTIAL: -WarnOnPushFailure no longer exits 0' ($exits['PARTIAL'] -ne 0)
} finally { Remove-OfflineFixture $fx }

# exit codes: COMPLETED and ALREADY_SYNCED are 0; BLOCKED, FAILED, PARTIAL are mutually distinct and non-zero
Check 'exit codes: COMPLETED=0 and ALREADY_SYNCED=0' (($exits['COMPLETED'] -eq 0) -and ($exits['ALREADY_SYNCED'] -eq 0)) "$($exits['COMPLETED']),$($exits['ALREADY_SYNCED'])"
$nz = @($exits['BLOCKED'], $exits['FAILED'], $exits['PARTIAL'])
Check 'exit codes: BLOCKED, FAILED, PARTIAL are non-zero and mutually distinct' ((@($nz | Where-Object { $_ -ne 0 }).Count -eq 3) -and (@($nz | Select-Object -Unique).Count -eq 3)) ($nz -join ',')

# source: one result function, no second result-output path
$lines = [IO.File]::ReadAllLines($backend)
$fnStart = -1; for ($i = 0; $i -lt $lines.Count; $i++) { if ($lines[$i] -match '^function Write-SgbResult\b') { $fnStart = $i; break } }
$fnEnd = $lines.Count; if ($fnStart -ge 0) { for ($i = $fnStart + 1; $i -lt $lines.Count; $i++) { if ($lines[$i] -match '^function ') { $fnEnd = $i; break } } }
$hits = @(); for ($i = 0; $i -lt $lines.Count; $i++) { if ($lines[$i] -match 'requires_user_authorization\s*=' -and $lines[$i] -notmatch '^\s*#') { $hits += $i } }
Check 'source: function Write-SgbResult exists' ($fnStart -ge 0)
Check 'source: the result object (requires_user_authorization =) is built exactly once, inside Write-SgbResult' (($hits.Count -eq 1) -and $fnStart -ge 0 -and $hits[0] -gt $fnStart -and $hits[0] -lt $fnEnd) "hits=$($hits -join ',') fn=$fnStart..$fnEnd"
$statusEmit = @($lines | Where-Object { $_ -match '^\s*status\s*=\s*' -and $_ -notmatch '^\s*#' })
Check 'source: no second "status =" result literal outside the one function' ($statusEmit.Count -le 1) "n=$($statusEmit.Count)"
$ctj = @(); for ($i = 0; $i -lt $lines.Count; $i++) { if ($lines[$i] -match 'ConvertTo-Json' -and $lines[$i] -notmatch '^\s*#') { $ctj += $i } }
$stray = @($ctj | Where-Object { -not ($_ -gt $fnStart -and $_ -lt $fnEnd) } | Where-Object { $lines[$_] -notmatch '^\s*\$meta \| ConvertTo-Json|^\s*\$result \| ConvertTo-Json|lastKnownHead|throw "Refusing' })
Check 'source: ConvertTo-Json outside Write-SgbResult only in the read-only describe / nas-rev-sync paths' ($stray.Count -eq 0) "lines=$($stray -join ',')"
if ($script:fail -gt 0) { Write-Host "FAILED: $($script:fail)"; exit 1 }
Write-Host 'PASS'; exit 0
