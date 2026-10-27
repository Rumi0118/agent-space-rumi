# ssh-failclosed.tests.ps1
# Mode: Offline
# SPEC-8.6  stale / unknown baseline: a failed hash probe is NOT "the remote file is absent" (no fail-open overwrite)
# SPEC-8.8  error codes and exit codes: an ssh/connection failure is its own FAILED code (SSH_UNREACHABLE), distinct from LOCK_TIMEOUT
#           and from "already absent"; ssh stderr never turns a successful push into exit 1 nor hides the original error
# Contract AC7 (probe failure is distinguishable from "truly absent", fail closed) and AC8 (finally-block ssh: -o LogLevel=ERROR, stderr
# does not throw under $ErrorActionPreference='Stop', the push result and exit code survive).
# Failure injection comes from the shared offline fixture's ssh stub: SGB_STUB_FAIL (every ssh fails), SGB_STUB_FAIL_MATCH (only an ssh
# whose remote command matches the regex fails, exit 255), SGB_STUB_STDERR / SGB_STUB_STDERR_MATCH (an ssh that works but writes to its
# stderr from a native process, like a real ssh host-key warning).
#   L1  every ssh fails  -> lock acquisition answers FAILED SSH_UNREACHABLE (exit 1), never LOCK_TIMEOUT; nothing changed
#   L2  only the lock script fails -> same
#   B1  write over an existing remote file, hash probe fails -> FAILED SSH_UNREACHABLE, remote bytes unchanged (healthy control: BASELINE_REFUSED)
#   B2  write-commit, hash probe fails -> same, no commit
#   R1  remove-commit, existence probe fails -> FAILED SSH_UNREACHABLE, not "already absent"; file and commit count unchanged
#   R2  remove, existence probe fails -> FAILED SSH_UNREACHABLE (not ALREADY_SYNCED); file kept
#   R3  move, existence probe fails -> FAILED SSH_UNREACHABLE (not "source does not exist"); nothing moved
#   S1  publish OK, only the cleanup ssh writes to stderr -> COMPLETED exit 0, pushed
#   S2  publish OK, every ssh writes to stderr -> COMPLETED exit 0, pushed
#   S3  commit step fails and the cleanup ssh writes to stderr -> the ORIGINAL error (SSH step failed) is reported, not the stderr text
#   S4  push rejected (PARTIAL) and the cleanup ssh writes to stderr -> still PARTIAL exit 3
#   S5  publish OK, the cleanup ssh itself fails -> COMPLETED exit 0, pushed
#   S6  source: every & ssh line carries -o LogLevel=ERROR; the finally block lowers $ErrorActionPreference around its ssh
# ASCII only. Exit: 0 pass, 1 fail
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'fixtures\offline-fixture.ps1')
$backend = Join-Path (Split-Path $PSScriptRoot -Parent) 'synology-git-backend.ps1'
$u8 = [Text.UTF8Encoding]::new($false)
$script:fail = 0
function Check([string]$name, [bool]$ok, [string]$detail = '') { if ($ok) { Write-Host "PASS $name" } else { Write-Host "FAIL $name $detail"; $script:fail++ } }
function Up([string]$d, [string[]]$a) { (& git -C $d @a 2>&1 | ForEach-Object { "$_" }) -join "`n" }
function Count([string]$d, [string]$ref) { [int](Up $d @('rev-list', '--count', $ref)).Trim() }
function Txt($r) { ($r.Output -join ' | ') }
function Get-Result($r) {
    $last = @($r.Output | Where-Object { "$_".Trim() -ne '' }) | Select-Object -Last 1
    try { return ("$last" | ConvertFrom-Json) } catch { return $null }
}
function Show($res, [string]$status, [string]$code, [int]$exit, $r) {
    return (($r.ExitCode -eq $exit) -and $null -ne $res -and $res.status -eq $status -and $res.code -eq $code)
}
$fx = New-OfflineFixture -SeedFiles @{ 'README.md' = "seed`n"; 'b.txt' = "remote-b`n"; 'w.txt' = "remote-w`n"; 'r.txt' = "remove me`n"; 'm.txt' = "move me`n" }
$tmpd = Join-Path $fx.Root 'local'; New-Item -ItemType Directory -Path $tmpd | Out-Null
function Remote([string]$p) { [IO.File]::ReadAllText((Join-Path $fx.Nas $p), $u8) }
function Reset-Tree { Up $fx.Nas @('reset', '-q', '--hard', 'HEAD') | Out-Null; Up $fx.Nas @('clean', '-qfd') | Out-Null }
try {
    $nas0 = Count $fx.Nas 'HEAD'; $up0 = Count $fx.Upstream 'master'

    # ---- L1 / L2: lock acquisition when ssh fails ----
    [IO.File]::WriteAllText((Join-Path $fx.Nas 'a.txt'), "A`n", $u8)
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action publish -BackendArgs @('-Paths', 'a.txt', '-Message', 'add a', '-LockTimeoutSec', '3') -Env @{ SGB_STUB_FAIL = 'ssh' }
    $res = Get-Result $r
    Check 'L1 every ssh fails: FAILED SSH_UNREACHABLE, exit 1' (Show $res 'FAILED' 'SSH_UNREACHABLE' 1 $r) "exit=$($r.ExitCode) $(Txt $r)"
    Check 'L1 the answer is not a lock timeout' (($r.Output -join "`n") -notmatch 'LOCK_TIMEOUT|lock timeout') (Txt $r)
    Check 'L1 nothing committed or published' (((Count $fx.Nas 'HEAD') -eq $nas0) -and ((Count $fx.Upstream 'master') -eq $up0) -and $null -ne $res -and $res.published -eq $false)
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action publish -BackendArgs @('-Paths', 'a.txt', '-Message', 'add a', '-LockTimeoutSec', '3') -Env @{ SGB_STUB_FAIL_MATCH = 'sgb-lock' }
    $res = Get-Result $r
    Check 'L2 only the lock script fails: FAILED SSH_UNREACHABLE, exit 1, not LOCK_TIMEOUT' ((Show $res 'FAILED' 'SSH_UNREACHABLE' 1 $r) -and (($r.Output -join "`n") -notmatch 'LOCK_TIMEOUT')) "exit=$($r.ExitCode) $(Txt $r)"
    Remove-Item -LiteralPath (Join-Path $fx.Nas 'a.txt')

    # ---- B1 / B2: baseline guard sha256 probe ----
    $lb = Join-Path $tmpd 'b.txt'; [IO.File]::WriteAllText($lb, "local-overwrite`n", $u8)
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action write -BackendArgs @('-RemotePath', 'b.txt', '-LocalFile', $lb)
    $res = Get-Result $r
    Check 'B1 control (healthy ssh): existing remote file without a baseline is refused (BLOCKED BASELINE_REFUSED)' ((Show $res 'BLOCKED' 'BASELINE_REFUSED' 2 $r) -and ((Remote 'b.txt') -eq "remote-b`n")) "exit=$($r.ExitCode) $(Txt $r)"
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action write -BackendArgs @('-RemotePath', 'b.txt', '-LocalFile', $lb) -Env @{ SGB_STUB_FAIL_MATCH = 'sha256sum' }
    $res = Get-Result $r
    Check 'B1 hash probe fails: FAILED SSH_UNREACHABLE, exit 1 (not treated as "remote file absent")' (Show $res 'FAILED' 'SSH_UNREACHABLE' 1 $r) "exit=$($r.ExitCode) $(Txt $r)"
    Check 'B1 the existing remote file was NOT overwritten' ((Remote 'b.txt') -eq "remote-b`n") "remote=$(Remote 'b.txt')"
    Check 'B1 no sidecar written' (-not (Test-Path -LiteralPath "$lb.basehash"))
    $lw = Join-Path $tmpd 'w.txt'; [IO.File]::WriteAllText($lw, "local-w`n", $u8)
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action write-commit -BackendArgs @('-RemotePath', 'w.txt', '-LocalFile', $lw, '-Message', 'overwrite w') -Env @{ SGB_STUB_FAIL_MATCH = 'sha256sum' }
    $res = Get-Result $r
    Check 'B2 write-commit, hash probe fails: FAILED SSH_UNREACHABLE, exit 1' (Show $res 'FAILED' 'SSH_UNREACHABLE' 1 $r) "exit=$($r.ExitCode) $(Txt $r)"
    Check 'B2 remote file unchanged and no commit' (((Remote 'w.txt') -eq "remote-w`n") -and ((Count $fx.Nas 'HEAD') -eq $nas0) -and ((Count $fx.Upstream 'master') -eq $up0)) "remote=$(Remote 'w.txt')"
    Reset-Tree

    # ---- R1 / R2 / R3: existence probes ----
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action remove-commit -BackendArgs @('-RemotePath', 'r.txt', '-Message', 'remove r') -Env @{ SGB_STUB_FAIL_MATCH = 'test -e' }
    $res = Get-Result $r
    Check 'R1 remove-commit, existence probe fails: FAILED SSH_UNREACHABLE, exit 1 (not "already absent")' (Show $res 'FAILED' 'SSH_UNREACHABLE' 1 $r) "exit=$($r.ExitCode) $(Txt $r)"
    Check 'R1 the file is still there and nothing was committed' ((Test-Path -LiteralPath (Join-Path $fx.Nas 'r.txt')) -and ((Count $fx.Nas 'HEAD') -eq $nas0) -and ((Count $fx.Upstream 'master') -eq $up0))
    Check 'R1 the output does not claim the path is already absent' (($r.Output -join "`n") -notmatch 'already absent')
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action remove -BackendArgs @('-RemotePath', 'r.txt') -Env @{ SGB_STUB_FAIL_MATCH = 'test -e' }
    $res = Get-Result $r
    Check 'R2 remove, existence probe fails: FAILED SSH_UNREACHABLE, exit 1 (not ALREADY_SYNCED)' (Show $res 'FAILED' 'SSH_UNREACHABLE' 1 $r) "exit=$($r.ExitCode) $(Txt $r)"
    Check 'R2 the file is still there' (Test-Path -LiteralPath (Join-Path $fx.Nas 'r.txt'))
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action move -BackendArgs @('-RemotePath', 'm.txt', '-To', 'moved/') -Env @{ SGB_STUB_FAIL_MATCH = 'test -e' }
    $res = Get-Result $r
    Check 'R3 move, existence probe fails: FAILED SSH_UNREACHABLE, exit 1 (not "source does not exist")' (Show $res 'FAILED' 'SSH_UNREACHABLE' 1 $r) "exit=$($r.ExitCode) $(Txt $r)"
    Check 'R3 nothing moved' ((Test-Path -LiteralPath (Join-Path $fx.Nas 'm.txt')) -and -not (Test-Path -LiteralPath (Join-Path $fx.Nas 'moved')))
    Reset-Tree

    # ---- S1..S5: ssh stderr and failure in the cleanup (finally) ssh of Invoke-PublishCore ----
    $noise = 'Warning: Permanently added the host key to the list of known hosts'
        foreach ($case in @(
        @{ Id = 'S1'; Label = 'only the cleanup ssh writes to stderr'; Env = @{ SGB_STUB_STDERR = $noise; SGB_STUB_STDERR_MATCH = 'rm -f' } },
        @{ Id = 'S2'; Label = 'every ssh writes to stderr'; Env = @{ SGB_STUB_STDERR = $noise } },
        @{ Id = 'S5'; Label = 'the cleanup ssh itself fails'; Env = @{ SGB_STUB_FAIL_MATCH = 'rm -f' } }
    )) {
        $f = "$($case.Id.ToLower()).txt"
        [IO.File]::WriteAllText((Join-Path $fx.Nas $f), "$($case.Id)`n", $u8)
        $upB = Count $fx.Upstream 'master'
        $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action publish -BackendArgs @('-Paths', $f, '-Message', "publish $f") -Env $case.Env
        $res = Get-Result $r
        Check "$($case.Id) publish with ssh noise ($($case.Label)): COMPLETED, exit 0 (the finally block does not turn success into 1)" ((Show $res 'COMPLETED' 'OK' 0 $r) -or (($r.ExitCode -eq 0) -and $null -ne $res -and $res.status -eq 'COMPLETED')) "exit=$($r.ExitCode) $(Txt $r)"
        Check "$($case.Id) the commit reached upstream and the result says published" (((Count $fx.Upstream 'master') -eq $upB + 1) -and $null -ne $res -and $res.published -eq $true) "up=$((Count $fx.Upstream 'master')) before=$upB"
        Check "$($case.Id) no failure text printed for a successful publish" (($r.Output -join "`n") -notmatch '(?m)^FAIL')  (Txt $r)
    }

    # S3: the commit step fails; the cleanup ssh then writes to stderr. The original error must survive.
    [IO.File]::WriteAllText((Join-Path $fx.Nas 's3.txt'), "S3`n", $u8)
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action publish -BackendArgs @('-Paths', 's3.txt', '-Message', 'publish s3') -Env @{ SGB_STUB_FAIL_MATCH = 'git commit'; SGB_STUB_STDERR = $noise; SGB_STUB_STDERR_MATCH = 'rm -f' }
    $res = Get-Result $r
    Check 'S3 original error survives a noisy cleanup: FAILED SSH_FAILED, exit 1' (Show $res 'FAILED' 'SSH_FAILED' 1 $r) "exit=$($r.ExitCode) $(Txt $r)"
    Check 'S3 the reported error is the failed commit step, not the stderr text' ((($r.Output -join "`n") -match 'SSH step failed') -and (($r.Output -join "`n") -notmatch 'Permanently added')) (Txt $r)
    Remove-Item -LiteralPath (Join-Path $fx.Nas 's3.txt') -ErrorAction SilentlyContinue
    Reset-Tree

    # S4: push rejected -> PARTIAL; a noisy cleanup must not change that
    $hook = Join-Path $fx.Upstream 'hooks\pre-receive'
    [IO.File]::WriteAllText($hook, "#!/bin/sh`necho rejected-by-test-hook >&2`nexit 1`n", $u8)
    [IO.File]::WriteAllText((Join-Path $fx.Nas 's4.txt'), "S4`n", $u8)
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action publish -BackendArgs @('-Paths', 's4.txt', '-Message', 'publish s4') -Env @{ SGB_STUB_STDERR = $noise; SGB_STUB_STDERR_MATCH = 'rm -f' }
    $res = Get-Result $r
    Check 'S4 push rejected + noisy cleanup: still PARTIAL, exit 3 (the exit code is not rewritten to 1)' (($r.ExitCode -eq 3) -and $null -ne $res -and $res.status -eq 'PARTIAL') "exit=$($r.ExitCode) $(Txt $r)"
    Remove-Item -LiteralPath $hook

    # ---- S6: source ----
    $lines = [IO.File]::ReadAllLines($backend)
    $code = @($lines | Where-Object { $_ -notmatch '^\s*#' })
    $noLog = @($code | Where-Object { $_ -match '&\s+ssh\b' -and $_ -notmatch 'LogLevel=ERROR' })
    Check 'S6 every & ssh in code carries -o LogLevel=ERROR' ($noLog.Count -eq 0) ($noLog -join ' ;; ')
    $text = [IO.File]::ReadAllText($backend)
    $m = [regex]::Match($text, '(?s)\} finally \{\s*# Cleanup lives inside this script.*?\r?\n    \}\r?\n\}')
    Check 'S6 the publish finally block lowers $ErrorActionPreference around its ssh and cannot throw' ($m.Success -and $m.Value -match "ErrorActionPreference\s*=\s*'Continue'" -and $m.Value -match 'catch') $(if ($m.Success) { 'block found' } else { 'finally block not found' })
} finally { Remove-OfflineFixture $fx }
if ($script:fail -gt 0) { Write-Host "FAILED: $($script:fail)"; exit 1 }
Write-Host 'PASS'; exit 0
