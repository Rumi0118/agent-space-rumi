# queue-acquire-watchdog.tests.ps1 -- offline tests of SPEC section 12 (qs-1): the acquire phase (git queue sheet + NAS lock) of
# a mutating action ends within -LockTimeoutSec + 30 s, prints FAIL and returns JSON with code LOCK_TIMEOUT, even when the NAS ssh
# connection or the sheet request never answers.
# Mode: Offline
# SPEC-8.6  concurrent operations: lock wait and queue wait are bounded (SPEC section 12 qs-1)
# The hang is simulated by SGB_STUB_HANG_MATCH (ssh stub sleeps) and SGB_QUEUE_FAKE_HANG (fake sheet sleeps). ASCII only. PS 5.1 compatible.
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'fixtures\offline-fixture.ps1')
$assetDir = Split-Path $PSScriptRoot -Parent
$backend = Join-Path $assetDir 'synology-git-backend.ps1'
$u8 = [Text.UTF8Encoding]::new($false)
$fails = 0
$lockTimeout = 5
$bound = $lockTimeout + 30
function Check([string]$name, [bool]$ok, [string]$detail = '') {
    if ($ok) { Write-Output "  ok   $name" } else { Write-Output "  FAIL $name $detail"; $script:fails++ }
}
function Txt($r) { return ($r.Output -join ' | ') }
function Get-Result($r) {
    $l = @($r.Output | Where-Object { $_ -match '^\s*\{.*"status"' }) | Select-Object -Last 1
    if (-not $l) { return $null }
    try { return ($l | ConvertFrom-Json) } catch { return $null }
}
function Test-HangCase([string]$label, $fx, [hashtable]$envx, [string]$action, [string[]]$bargs) {
    $sw = [Diagnostics.Stopwatch]::StartNew()
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action $action -BackendArgs $bargs -Env $envx
    $sw.Stop()
    $res = Get-Result $r
    $secs = [int]$sw.Elapsed.TotalSeconds
    Check "$label ends within $bound s plus process start (took $secs s)" ($secs -le ($bound + 25)) (Txt $r)
    Check "$label prints FAIL" (@($r.Output | Where-Object { $_ -match '^FAIL' }).Count -ge 1) (Txt $r)
    Check "$label returns JSON status BLOCKED code LOCK_TIMEOUT" ($null -ne $res -and $res.status -eq 'BLOCKED' -and $res.code -eq 'LOCK_TIMEOUT') (Txt $r)
    Check "$label exit code is 2" ($r.ExitCode -eq 2) "exit=$($r.ExitCode)"
}

$fx = New-OfflineFixture -SeedFiles @{ 'README.md' = "seed`n" } -Name 'qw'
try {
    [IO.File]::WriteAllText((Join-Path $fx.Nas 'a.txt'), "A`n", $u8)
    $pubArgs = @('-Paths', 'a.txt', '-Message', 'add a', '-IgnoreNoise', '-LockTimeoutSec', "$lockTimeout")

    # W1: queue off, the lock-acquire ssh never answers
    Test-HangCase 'W1 hung lock ssh (queue off)' $fx @{ SGB_STUB_HANG_MATCH = 'ACQUIRED' } 'publish' $pubArgs

    # W2: queue on, the fake sheet never answers
    $sheet = Join-Path $fx.Root 'sheet.json'
    Test-HangCase 'W2 hung sheet request' $fx @{ SGB_QUEUE_FAKE_FILE = $sheet; SGB_QUEUE_FAKE_HANG = '1'; SGB_QUEUE_POLL_SEC = '1' } 'publish' $pubArgs

    # W3: queue on and healthy, the lock ssh never answers
    Test-HangCase 'W3 hung lock ssh (queue on)' $fx @{ SGB_QUEUE_FAKE_FILE = (Join-Path $fx.Root 'sheet3.json'); SGB_QUEUE_POLL_SEC = '1'; SGB_STUB_HANG_MATCH = 'ACQUIRED' } 'publish' $pubArgs
} finally {
    Remove-OfflineFixture $fx
}

if ($fails -eq 0) { Write-Output 'PASS queue-acquire-watchdog.tests'; exit 0 }
Write-Output "FAIL queue-acquire-watchdog.tests ($fails failed)"; exit 1
