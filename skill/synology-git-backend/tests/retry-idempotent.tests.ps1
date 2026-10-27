# retry-idempotent.tests.ps1
# Mode: Offline
# SPEC-4    idempotent retry: state is checked BEFORE committing, so a retry after a lost response never duplicates a commit,
#           never reports a false FAILED, and never reports a false success
# SPEC-8.4  SPEC section 8 category 4 (idempotent retry)
# Simulates "the response was lost, the caller retries the identical command" against the shared offline fixture
# (bare upstream + non-bare NAS tree), comparing commit counts and result status before and after:
#   A  publish succeeded, retry -> ALREADY_SYNCED, exit 0, no new commit (used to die at `git commit`, exit 1)
#   B  publish committed but the push was rejected (PARTIAL), retry once upstream accepts -> push-only, still ONE commit
#   C  remove-commit committed but unpushed, retry -> push-only (never a false ALREADY_SYNCED); then retry again -> ALREADY_SYNCED
#   D  remove-commit of an untracked-only path -> ALREADY_SYNCED, no commit
# ASCII only. Exit: 0 pass, 1 fail
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'fixtures\offline-fixture.ps1')
$backend = Join-Path (Split-Path $PSScriptRoot -Parent) 'synology-git-backend.ps1'
$u8 = [Text.UTF8Encoding]::new($false)
$script:fail = 0
function Check([string]$name, [bool]$ok, [string]$detail = '') { if ($ok) { Write-Host "PASS $name" } else { Write-Host "FAIL $name $detail"; $script:fail++ } }
function Up([string]$d, [string[]]$a) { (& git -C $d @a 2>&1 | ForEach-Object { "$_" }) -join "`n" }
function Count([string]$d, [string]$ref) { [int](Up $d @('rev-list', '--count', $ref)).Trim() }
function Get-Result($r) {
    $last = @($r.Output | Where-Object { "$_".Trim() -ne '' }) | Select-Object -Last 1
    try { return ("$last" | ConvertFrom-Json) } catch { return $null }
}
function Set-RejectHook($fx, [bool]$reject) {
    $hook = Join-Path $fx.Upstream 'hooks\pre-receive'
    if ($reject) { [IO.File]::WriteAllText($hook, "#!/bin/sh`necho rejected-by-test-hook >&2`nexit 1`n", $u8) }
    elseif (Test-Path -LiteralPath $hook) { Remove-Item -LiteralPath $hook }
}
$fx = New-OfflineFixture -SeedFiles @{ 'README.md' = "seed`n" }
try {
    # ---- A: lost response after a fully successful publish ----
    [IO.File]::WriteAllText((Join-Path $fx.Nas 'a.txt'), "A`n", $u8)
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action publish -BackendArgs @('-Paths', 'a.txt', '-Message', 'add a')
    $res = Get-Result $r
    Check 'A first publish: COMPLETED, exit 0' (($r.ExitCode -eq 0) -and $res.status -eq 'COMPLETED') "exit=$($r.ExitCode) $($r.Output -join ' | ')"
    $upN = Count $fx.Upstream 'master'; $nasN = Count $fx.Nas 'HEAD'; $tip = (Up $fx.Upstream @('rev-parse', 'master')).Trim()
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action publish -BackendArgs @('-Paths', 'a.txt', '-Message', 'add a')
    $res = Get-Result $r
    Check 'A retry: ALREADY_SYNCED, exit 0 (no false FAILED, does not die at git commit)' (($r.ExitCode -eq 0) -and $null -ne $res -and $res.status -eq 'ALREADY_SYNCED') "exit=$($r.ExitCode) $($r.Output -join ' | ')"
    Check 'A retry: no duplicate commit (upstream and NAS commit counts unchanged, tip unchanged)' (((Count $fx.Upstream 'master') -eq $upN) -and ((Count $fx.Nas 'HEAD') -eq $nasN) -and ((Up $fx.Upstream @('rev-parse', 'master')).Trim() -eq $tip))
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action publish -BackendArgs @('-Paths', 'a.txt', '-Message', 'add a again')
    Check 'A second retry: still ALREADY_SYNCED, counts unchanged' (((Get-Result $r).status -eq 'ALREADY_SYNCED') -and ((Count $fx.Upstream 'master') -eq $upN))

    # ---- B: commit landed on the NAS tree, push rejected, caller retries once upstream accepts ----
    Set-RejectHook $fx $true
    [IO.File]::WriteAllText((Join-Path $fx.Nas 'b.txt'), "B`n", $u8)
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action publish -BackendArgs @('-Paths', 'b.txt', '-Message', 'add b')
    $res = Get-Result $r
    Check 'B first publish (push rejected): PARTIAL, exit 3, not published, verified false' (($r.ExitCode -eq 3) -and $null -ne $res -and $res.status -eq 'PARTIAL' -and $res.published -eq $false -and $res.verified -eq $false) "exit=$($r.ExitCode) $($r.Output -join ' | ')"
    $nasB = Count $fx.Nas 'HEAD'; $upB = Count $fx.Upstream 'master'; $nasHead = (Up $fx.Nas @('rev-parse', 'HEAD')).Trim()
    Check 'B first publish: NAS tree has the commit, upstream does not' (($nasB -eq $upB + 1) -and ((Up $fx.Upstream @('rev-parse', 'master')).Trim() -ne $nasHead))
    Set-RejectHook $fx $false
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action publish -BackendArgs @('-Paths', 'b.txt', '-Message', 'add b')
    $res = Get-Result $r
    Check 'B retry: push-only, COMPLETED, exit 0, published, verified' (($r.ExitCode -eq 0) -and $null -ne $res -and $res.status -eq 'COMPLETED' -and $res.published -eq $true -and $res.verified -eq $true) "exit=$($r.ExitCode) $($r.Output -join ' | ')"
    Check 'B retry: NO duplicate commit (NAS count unchanged, upstream gained exactly the one commit, tip == NAS HEAD)' (((Count $fx.Nas 'HEAD') -eq $nasB) -and ((Count $fx.Upstream 'master') -eq $upB + 1) -and ((Up $fx.Upstream @('rev-parse', 'master')).Trim() -eq $nasHead)) "nas=$((Count $fx.Nas 'HEAD')) up=$((Count $fx.Upstream 'master'))"
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action publish -BackendArgs @('-Paths', 'b.txt', '-Message', 'add b')
    Check 'B retry again: ALREADY_SYNCED' (((Get-Result $r).status -eq 'ALREADY_SYNCED') -and $r.ExitCode -eq 0) "exit=$($r.ExitCode) $($r.Output -join ' | ')"

    # ---- C: remove-commit committed locally, push rejected; retry must push, never claim ALREADY_SYNCED ----
    Set-RejectHook $fx $true
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action remove-commit -BackendArgs @('-RemotePath', 'b.txt', '-Message', 'remove b')
    $res = Get-Result $r
    Check 'C first remove-commit (push rejected): PARTIAL, exit 3' (($r.ExitCode -eq 3) -and $null -ne $res -and $res.status -eq 'PARTIAL') "exit=$($r.ExitCode) $($r.Output -join ' | ')"
    $nasC = Count $fx.Nas 'HEAD'; $upC = Count $fx.Upstream 'master'
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action remove-commit -BackendArgs @('-RemotePath', 'b.txt', '-Message', 'remove b')
    $res = Get-Result $r
    Check 'C retry while upstream still rejects: not a false ALREADY_SYNCED / COMPLETED (PARTIAL, exit 3)' (($r.ExitCode -eq 3) -and $null -ne $res -and $res.status -eq 'PARTIAL') "exit=$($r.ExitCode) $($r.Output -join ' | ')"
    Set-RejectHook $fx $false
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action remove-commit -BackendArgs @('-RemotePath', 'b.txt', '-Message', 'remove b')
    $res = Get-Result $r
    Check 'C retry after upstream recovers: COMPLETED (push-only), published, verified, not ALREADY_SYNCED' (($r.ExitCode -eq 0) -and $null -ne $res -and $res.status -eq 'COMPLETED' -and $res.published -eq $true -and $res.verified -eq $true) "exit=$($r.ExitCode) $($r.Output -join ' | ')"
    Check 'C retry: no duplicate commit (NAS count unchanged, upstream gained the one removal commit, b.txt gone upstream)' (((Count $fx.Nas 'HEAD') -eq $nasC) -and ((Count $fx.Upstream 'master') -eq $upC + 1) -and ((Up $fx.Upstream @('ls-tree', '--name-only', 'master')) -notmatch 'b\.txt'))
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action remove-commit -BackendArgs @('-RemotePath', 'b.txt', '-Message', 'remove b')
    Check 'C retry again (everything pushed): ALREADY_SYNCED, exit 0, counts unchanged' (((Get-Result $r).status -eq 'ALREADY_SYNCED') -and $r.ExitCode -eq 0 -and ((Count $fx.Upstream 'master') -eq $upC + 1)) "exit=$($r.ExitCode) $($r.Output -join ' | ')"

    # ---- D: remove-commit with nothing to commit must not report COMPLETED ----
    [IO.File]::WriteAllText((Join-Path $fx.Nas 'scratch.txt'), "untracked`n", $u8)
    $upD = Count $fx.Upstream 'master'; $nasD = Count $fx.Nas 'HEAD'
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action remove-commit -BackendArgs @('-RemotePath', 'scratch.txt', '-Message', 'remove scratch')
    $res = Get-Result $r
    Check 'D remove-commit of an untracked-only path: ALREADY_SYNCED (no false COMPLETED), exit 0, no commit created' (($r.ExitCode -eq 0) -and $null -ne $res -and $res.status -eq 'ALREADY_SYNCED' -and ((Count $fx.Nas 'HEAD') -eq $nasD) -and ((Count $fx.Upstream 'master') -eq $upD)) "exit=$($r.ExitCode) $($r.Output -join ' | ')"
    Check 'D the untracked file is gone from the NAS tree' (-not (Test-Path -LiteralPath (Join-Path $fx.Nas 'scratch.txt')))
} finally { Remove-OfflineFixture $fx }
if ($script:fail -gt 0) { Write-Host "FAILED: $($script:fail)"; exit 1 }
Write-Host 'PASS'; exit 0
