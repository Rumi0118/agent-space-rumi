# retry-paths-state-first.tests.ps1
# Mode: Offline
# SPEC-4    every retry path queries the current state BEFORE the second attempt (already upstream / already committed / already gone)
# SPEC-8.4  SPEC section 8 category 4 (idempotent retry); gate question sgb-6
# Runs the identical command twice (the second run = "the response was lost, the caller retries") against the shared offline fixture:
#   E  revert-and-sync -Count 1: run 1 reverts; the retry must be ALREADY_SYNCED with NO second revert (it used to revert the revert)
#   E3 revert-and-sync whose push is rejected -> PARTIAL; the retry only pushes (still ONE revert commit), then ALREADY_SYNCED
#   F  rebase-continue with nothing left to continue -> ALREADY_SYNCED (it used to be BLOCKED "nothing to continue")
#   G  merge-ff when HEAD already is the target -> ALREADY_SYNCED (it used to report COMPLETED for a no-op)
#   H  delete-branch twice -> second run ALREADY_SYNCED (it used to die FAILED at `git branch -d`)
#   I  sync-upload-ahead -TempWorktree whose push lands but the response is lost (every push reports exit 255): the commit is
#      already on upstream, so no fetch+rebase+push retry and no FAILED -> COMPLETED
#   J  the temp-worktree create retry probes whether the worktree already exists (static: the retry is gated on that probe)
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
function Txt($r) { "exit=$($r.ExitCode) " + ($r.Output -join ' | ') }
function Set-RejectHook($fx, [bool]$reject) {
    $hook = Join-Path $fx.Upstream 'hooks\pre-receive'
    if ($reject) { [IO.File]::WriteAllText($hook, "#!/bin/sh`necho rejected-by-test-hook >&2`nexit 1`n", $u8) }
    elseif (Test-Path -LiteralPath $hook) { Remove-Item -LiteralPath $hook }
}
$fx = New-OfflineFixture -SeedFiles @{ 'README.md' = "seed`n" }
try {
    # ---- E: revert-and-sync retried after a lost response ----
    [IO.File]::WriteAllText((Join-Path $fx.Nas 'c.txt'), "C`n", $u8)
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action publish -BackendArgs @('-Paths', 'c.txt', '-Message', 'add c')
    Check 'E setup: publish c.txt COMPLETED' ((Get-Result $r).status -eq 'COMPLETED') (Txt $r)
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action revert-and-sync -BackendArgs @('-Count', '1')
    $res = Get-Result $r
    Check 'E1 first revert-and-sync: COMPLETED, exit 0, published, verified' (($r.ExitCode -eq 0) -and $null -ne $res -and $res.status -eq 'COMPLETED' -and $res.published -eq $true -and $res.verified -eq $true) (Txt $r)
    $upE = Count $fx.Upstream 'master'; $nasE = Count $fx.Nas 'HEAD'; $tipE = (Up $fx.Upstream @('rev-parse', 'master')).Trim()
    Check 'E1 c.txt is gone upstream after the revert' ((Up $fx.Upstream @('ls-tree', '--name-only', 'master')) -notmatch 'c\.txt')
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action revert-and-sync -BackendArgs @('-Count', '1')
    $res = Get-Result $r
    Check 'E2 retry: ALREADY_SYNCED, exit 0 (the revert already exists; it is not reverted again)' (($r.ExitCode -eq 0) -and $null -ne $res -and $res.status -eq 'ALREADY_SYNCED') (Txt $r)
    Check 'E2 retry: no new commit (upstream and NAS counts and tip unchanged)' (((Count $fx.Upstream 'master') -eq $upE) -and ((Count $fx.Nas 'HEAD') -eq $nasE) -and ((Up $fx.Upstream @('rev-parse', 'master')).Trim() -eq $tipE))
    Check 'E2 retry: c.txt still gone upstream (the revert was not undone)' ((Up $fx.Upstream @('ls-tree', '--name-only', 'master')) -notmatch 'c\.txt')

    # ---- E3: revert committed on the NAS tree, push rejected; the retry only pushes ----
    [IO.File]::WriteAllText((Join-Path $fx.Nas 'd.txt'), "D`n", $u8)
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action publish -BackendArgs @('-Paths', 'd.txt', '-Message', 'add d')
    Check 'E3 setup: publish d.txt COMPLETED' ((Get-Result $r).status -eq 'COMPLETED') (Txt $r)
    Set-RejectHook $fx $true
    $upBefore = Count $fx.Upstream 'master'; $nasBefore = Count $fx.Nas 'HEAD'
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action revert-and-sync -BackendArgs @('-Count', '1')
    $res = Get-Result $r
    Check 'E3 revert whose push is rejected: PARTIAL, exit 3, not published' (($r.ExitCode -eq 3) -and $null -ne $res -and $res.status -eq 'PARTIAL' -and $res.published -eq $false) (Txt $r)
    Check 'E3 the NAS tree holds the revert commit, upstream does not' (((Count $fx.Nas 'HEAD') -eq $nasBefore + 1) -and ((Count $fx.Upstream 'master') -eq $upBefore))
    $nasMid = Count $fx.Nas 'HEAD'
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action revert-and-sync -BackendArgs @('-Count', '1')
    $res = Get-Result $r
    Check 'E3 retry while upstream still rejects: PARTIAL again (no second revert, no false COMPLETED)' (($r.ExitCode -eq 3) -and $null -ne $res -and $res.status -eq 'PARTIAL' -and ((Count $fx.Nas 'HEAD') -eq $nasMid)) (Txt $r)
    Set-RejectHook $fx $false
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action revert-and-sync -BackendArgs @('-Count', '1')
    $res = Get-Result $r
    Check 'E3 retry once upstream accepts: push-only COMPLETED, published, verified' (($r.ExitCode -eq 0) -and $null -ne $res -and $res.status -eq 'COMPLETED' -and $res.published -eq $true -and $res.verified -eq $true) (Txt $r)
    Check 'E3 retry: still ONE revert commit (NAS count unchanged, upstream gained exactly it, d.txt gone)' (((Count $fx.Nas 'HEAD') -eq $nasMid) -and ((Count $fx.Upstream 'master') -eq $upBefore + 1) -and ((Up $fx.Upstream @('ls-tree', '--name-only', 'master')) -notmatch 'd\.txt'))
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action revert-and-sync -BackendArgs @('-Count', '1')
    Check 'E3 retry again: ALREADY_SYNCED, counts unchanged' (((Get-Result $r).status -eq 'ALREADY_SYNCED') -and $r.ExitCode -eq 0 -and ((Count $fx.Upstream 'master') -eq $upBefore + 1)) (Txt $r)

    # ---- F: rebase-continue with no rebase and nothing unpushed ----
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action rebase-continue -BackendArgs @('-BranchName', 'master')
    $res = Get-Result $r
    Check 'F rebase-continue with nothing to continue and nothing unpushed: ALREADY_SYNCED, exit 0' (($r.ExitCode -eq 0) -and $null -ne $res -and $res.status -eq 'ALREADY_SYNCED') (Txt $r)

    # ---- G: merge-ff when HEAD already is the target ----
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action merge-ff -BackendArgs @('-BranchName', 'origin/master')
    $res = Get-Result $r
    Check 'G merge-ff to a target HEAD already equals: ALREADY_SYNCED, exit 0, HEAD unchanged' (($r.ExitCode -eq 0) -and $null -ne $res -and $res.status -eq 'ALREADY_SYNCED') (Txt $r)

    # ---- H: delete-branch twice ----
    Up $fx.Nas @('branch', 'side') | Out-Null
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action delete-branch -BackendArgs @('-BranchName', 'side')
    Check 'H first delete-branch of a NAS-only branch: COMPLETED' (($r.ExitCode -eq 0) -and (Get-Result $r).status -eq 'COMPLETED') (Txt $r)
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action delete-branch -BackendArgs @('-BranchName', 'side')
    $res = Get-Result $r
    Check 'H retry delete-branch (already gone on both hops): ALREADY_SYNCED, exit 0, not FAILED' (($r.ExitCode -eq 0) -and $null -ne $res -and $res.status -eq 'ALREADY_SYNCED') (Txt $r)

    # ---- I: sync-upload-ahead -TempWorktree, push lands but the response is lost on every push ----
    $f = Join-Path $fx.Root 'i.txt'; [IO.File]::WriteAllText($f, "I`n", $u8)
    $map = Join-Path $fx.Root 'i-map.json'; [IO.File]::WriteAllText($map, (ConvertTo-Json -InputObject @(@{ local = ($f -replace '\\', '/'); remote = 'docs/i.txt' }) -Compress), $u8)
    $upI = Count $fx.Upstream 'master'
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action sync-upload-ahead -BackendArgs @('-TempWorktree', '-FileMapFile', $map, '-Message', 'add i') -Env @{ SGB_STUB_FAIL_AFTER_MATCH = 'git push origin HEAD:refs/heads/' }
    $res = Get-Result $r
    Check 'I lost push response: the commit is on upstream exactly once' ((Count $fx.Upstream 'master') -eq $upI + 1) (Txt $r)
    Check 'I lost push response: already upstream -> COMPLETED exit 0 (no second push attempt, no FAILED)' (($r.ExitCode -eq 0) -and $null -ne $res -and $res.status -eq 'COMPLETED' -and $res.published -eq $true) (Txt $r)
    $pushCalls = @(Get-FixtureStubCalls $fx | Where-Object { $_ -match 'git push origin HEAD:refs/heads/' })
    Check 'I lost push response: exactly one push attempt (no fetch+rebase+push retry once the commit is upstream)' ($pushCalls.Count -eq 1) "pushes=$($pushCalls.Count)"
} finally { Remove-OfflineFixture $fx }

# ---- J: the temp-worktree create retry is gated on a probe of the worktree it may already have made ----
$src = [IO.File]::ReadAllText($backend)
$m = [regex]::Match($src, "(?s)temp-worktree create'.{0,900}?temp-worktree create \(retry\)")
Check 'J temp-worktree create retry: probes whether the worktree path already exists before running the setup again' ($m.Success -and $m.Value -match 'test -e|test -d|worktree list') ($m.Value.Length)
if ($script:fail -gt 0) { Write-Host "FAILED: $($script:fail)"; exit 1 }
Write-Host 'PASS'; exit 0
