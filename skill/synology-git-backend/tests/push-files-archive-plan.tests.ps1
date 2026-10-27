# push-files-archive-plan.tests.ps1
# Mode: Offline
# SPEC-8.8  SPEC section 8 / 9: every contract action is verified by really running it (gate question sgb-9)
# Runs the non-dry-run paths of push-files and archive-plan against the shared offline fixture (bare upstream + non-bare NAS tree,
# ssh/scp replaced by local stubs), each with a success path and fail-closed paths:
#   P1 push-files with -Message: files land on the NAS tree, are committed and pushed: COMPLETED exit 0, published and verified
#      true, upstream holds both files, a .basehash sidecar is written next to each local file
#   P2 push-files without -Message: COMPLETED exit 0, published false (action status only), files only on the NAS tree (untracked),
#      upstream unchanged
#   P3 fail-closed: a FileMap that is not valid JSON, and a FileMap whose second entry has a missing local file: BLOCKED exit 2,
#      nothing at all written to the NAS tree (including the valid first entry)
#   P4 fail-closed: an entry replacing an upstream file the local copy is not based on (upload-guard): BLOCKED exit 2
#   A1 archive-plan (real): the plan file is tarred, uploaded to 08-archive/plans/<name>-archived-<yyyyMMdd>.tar.gz on the NAS
#      tree, the local file and its sidecar are deleted, status COMPLETED exit 0, published false, nothing committed
#   A2 fail-closed: the same basename the same day: BLOCKED exit 2 and the local file is NOT deleted; a missing -LocalFile: BLOCKED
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
function New-Map($fx, [string]$name, $entries) {
    $p = Join-Path $fx.Root $name
    [IO.File]::WriteAllText($p, (ConvertTo-Json -InputObject @($entries) -Compress), $u8)
    return $p
}
$fx = New-OfflineFixture -SeedFiles @{ 'README.md' = "seed`n" }
try {
    $work = Join-Path $fx.Root 'local'; New-Item -ItemType Directory -Path $work | Out-Null
    $f1 = Join-Path $work 'p1.txt'; $f2 = Join-Path $work 'p2.txt'
    [IO.File]::WriteAllText($f1, "P1`n", $u8); [IO.File]::WriteAllText($f2, "P2`n", $u8)
    $j1 = $f1 -replace '\\', '/'; $j2 = $f2 -replace '\\', '/'

    # ---- P1: push-files with -Message ----
    $map = New-Map $fx 'p1-map.json' @(@{ local = $j1; remote = 'docs/p1.txt' }, @{ local = $j2; remote = 'docs/sub/p2.txt' })
    $upBefore = Count $fx.Upstream 'master'
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action push-files -BackendArgs @('-FileMapFile', $map, '-Message', 'push two files')
    $res = Get-Result $r
    Check 'P1 push-files -Message: COMPLETED, exit 0, published and verified' (($r.ExitCode -eq 0) -and $null -ne $res -and $res.status -eq 'COMPLETED' -and $res.published -eq $true -and $res.verified -eq $true) (Txt $r)
    $tree = Up $fx.Upstream @('ls-tree', '-r', '--name-only', 'master')
    Check 'P1 upstream holds both files in one new commit' (($tree -match 'docs/p1\.txt') -and ($tree -match 'docs/sub/p2\.txt') -and ((Count $fx.Upstream 'master') -eq $upBefore + 1)) $tree
    Check 'P1 content on upstream equals the local content' ((Up $fx.Upstream @('show', 'master:docs/p1.txt')).Trim() -eq 'P1')
    Check 'P1 a .basehash sidecar is written next to each local file' ((Test-Path -LiteralPath "$f1.basehash") -and (Test-Path -LiteralPath "$f2.basehash"))
    Check 'P1 requested_paths and side_effects are filled' ($null -ne $res -and ("$($res.requested_paths)" -match 'docs/p1\.txt' -and "$($res.requested_paths)" -match 'docs/sub/p2\.txt') -and @($res.side_effects).Count -ge 2) (Txt $r)

    # ---- P2: push-files without -Message ----
    $f3 = Join-Path $work 'p3.txt'; [IO.File]::WriteAllText($f3, "P3`n", $u8)
    $map = New-Map $fx 'p2-map.json' @(@{ local = ($f3 -replace '\\', '/'); remote = 'docs/p3.txt' })
    $upBefore = Count $fx.Upstream 'master'; $nasBefore = Count $fx.Nas 'HEAD'
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action push-files -BackendArgs @('-FileMapFile', $map)
    $res = Get-Result $r
    Check 'P2 push-files without -Message: COMPLETED exit 0, published false (nothing published)' (($r.ExitCode -eq 0) -and $null -ne $res -and $res.status -eq 'COMPLETED' -and $res.published -eq $false) (Txt $r)
    Check 'P2 the file is on the NAS tree, not committed, upstream and commit counts unchanged' ((Test-Path -LiteralPath (Join-Path $fx.Nas 'docs\p3.txt')) -and ((Count $fx.Upstream 'master') -eq $upBefore) -and ((Count $fx.Nas 'HEAD') -eq $nasBefore) -and ((Up $fx.Nas @('status', '--porcelain')) -match 'docs/p3\.txt|docs/'))

    # ---- P3: fail-closed, bad FileMap ----
    $bad = Join-Path $fx.Root 'bad-map.json'; [IO.File]::WriteAllText($bad, '[ { "local": "C:\raw\backslash.txt", "remote": "x.txt" ', $u8)
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action push-files -BackendArgs @('-FileMapFile', $bad, '-Message', 'm')
    $res = Get-Result $r
    Check 'P3 FileMap that is not valid JSON: BLOCKED, exit 2' (($r.ExitCode -eq 2) -and $null -ne $res -and $res.status -eq 'BLOCKED') (Txt $r)
    $f4 = Join-Path $work 'p4.txt'; [IO.File]::WriteAllText($f4, "P4`n", $u8)
    $map = New-Map $fx 'p3-map.json' @(@{ local = ($f4 -replace '\\', '/'); remote = 'docs/p4.txt' }, @{ local = ($work -replace '\\', '/') + '/does-not-exist.txt'; remote = 'docs/nope.txt' })
    $upBefore = Count $fx.Upstream 'master'
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action push-files -BackendArgs @('-FileMapFile', $map, '-Message', 'm')
    $res = Get-Result $r
    Check 'P3 second entry has no local file: BLOCKED, exit 2, not published' (($r.ExitCode -eq 2) -and $null -ne $res -and $res.status -eq 'BLOCKED' -and $res.published -eq $false) (Txt $r)
    Check 'P3 nothing written for the valid first entry either (zero side effects before the prechecks pass)' ((-not (Test-Path -LiteralPath (Join-Path $fx.Nas 'docs\p4.txt'))) -and ((Count $fx.Upstream 'master') -eq $upBefore))

    # ---- P4: fail-closed, upload-guard (README.md exists upstream; this local copy is not based on it) ----
    $f5 = Join-Path $work 'readme-other.txt'; [IO.File]::WriteAllText($f5, "not based on the upstream copy`n", $u8)
    $map = New-Map $fx 'p4-map.json' @(@{ local = ($f5 -replace '\\', '/'); remote = 'README.md' })
    $upBefore = Count $fx.Upstream 'master'
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action push-files -BackendArgs @('-FileMapFile', $map, '-Message', 'overwrite readme')
    $res = Get-Result $r
    Check 'P4 replacing an upstream file the local copy is not based on: BLOCKED, exit 2, nothing published' (($r.ExitCode -eq 2) -and $null -ne $res -and $res.status -eq 'BLOCKED' -and $res.published -eq $false) (Txt $r)
    Check 'P4 upstream README.md unchanged' (((Count $fx.Upstream 'master') -eq $upBefore) -and ((Up $fx.Upstream @('show', 'master:README.md')).Trim() -eq 'seed'))

    # ---- A1: archive-plan, real run ----
    $plan = Join-Path $work 'myplan.md'; [IO.File]::WriteAllText($plan, "# plan`n", $u8); [IO.File]::WriteAllText("$plan.basehash", 'abc', $u8)
    $today = Get-Date -Format 'yyyyMMdd'
    $upBefore = Count $fx.Upstream 'master'; $nasBefore = Count $fx.Nas 'HEAD'
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action archive-plan -BackendArgs @('-LocalFile', $plan)
    $res = Get-Result $r
    Check 'A1 archive-plan: COMPLETED, exit 0, published false (uploaded, not committed)' (($r.ExitCode -eq 0) -and $null -ne $res -and $res.status -eq 'COMPLETED' -and $res.published -eq $false) (Txt $r)
    $arc = Join-Path $fx.Nas "08-archive\plans\myplan-archived-$today.tar.gz"
    Check 'A1 the archive exists on the NAS tree under 08-archive/plans/' (Test-Path -LiteralPath $arc) $arc
    $listing = if (Test-Path -LiteralPath $arc) { (& tar --force-local -tzf $arc 2>&1 | ForEach-Object { "$_" }) -join ' ' } else { '' }
    Check 'A1 the archive contains the plan file' ($listing -match 'myplan\.md') $listing
    Check 'A1 the local plan and its sidecar are deleted' ((-not (Test-Path -LiteralPath $plan)) -and (-not (Test-Path -LiteralPath "$plan.basehash")))
    Check 'A1 nothing committed or pushed (upstream and NAS commit counts unchanged)' (((Count $fx.Upstream 'master') -eq $upBefore) -and ((Count $fx.Nas 'HEAD') -eq $nasBefore))

    # ---- A2: fail-closed ----
    $plan2 = Join-Path $work 'myplan.md'; [IO.File]::WriteAllText($plan2, "# a different plan with the same name`n", $u8)
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action archive-plan -BackendArgs @('-LocalFile', $plan2)
    $res = Get-Result $r
    Check 'A2 same basename the same day: BLOCKED, exit 2' (($r.ExitCode -eq 2) -and $null -ne $res -and $res.status -eq 'BLOCKED') (Txt $r)
    Check 'A2 the local file is NOT deleted when the archive is refused' (Test-Path -LiteralPath $plan2)
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action archive-plan -BackendArgs @('-LocalFile', (($work -replace '\\', '/') + '/no-such-plan.md'))
    $res = Get-Result $r
    Check 'A2 -LocalFile that does not exist: BLOCKED, exit 2' (($r.ExitCode -eq 2) -and $null -ne $res -and $res.status -eq 'BLOCKED') (Txt $r)
} finally { Remove-OfflineFixture $fx }
if ($script:fail -gt 0) { Write-Host "FAILED: $($script:fail)"; exit 1 }
Write-Host 'PASS'; exit 0
