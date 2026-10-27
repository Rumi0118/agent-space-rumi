# offline-fixture.tests.ps1
# Mode: Offline
# SPEC-8.1  F1: scoped publish; files outside -Paths keep their bytes and stay uncommitted
# SPEC-8.2  F1: -IgnoreNoise commits only the -Paths files, noise left untouched
# SPEC-8.7  F2 delete, F3 rename, F4 non-ASCII path
# SPEC-8.8  F5: failure injection (ssh stub exits 255) gives a non-zero exit and leaves the upstream unchanged; F6 verify-published
# Offline tests of the backend through the shared fixture (fixtures\offline-fixture.ps1): a temp bare upstream, a non-bare
# "NAS main tree" clone, and ssh/scp stubs. No network, no NAS, no key. ASCII only (the non-ASCII name is built from code points).
# Exit: 0 pass, 1 fail
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'fixtures\offline-fixture.ps1')
$backend = Join-Path (Split-Path $PSScriptRoot -Parent) 'synology-git-backend.ps1'
$u8 = [Text.UTF8Encoding]::new($false)
$script:fail = 0
function Check([string]$name, [bool]$ok, [string]$detail = '') { if ($ok) { Write-Host "PASS $name" } else { Write-Host "FAIL $name $detail"; $script:fail++ } }
function Up([string]$fx, [string[]]$a) { & git -C $fx -c core.quotepath=false @a 2>&1 | ForEach-Object { "$_" } }

$cjk = -join @([char]0x6E2C, [char]0x8A66)
$fx = New-OfflineFixture -SeedFiles @{ 'README.md' = "seed`n"; 'del.txt' = "gone`n" }
try {
    $seedSha = @(Up $fx.Upstream @('rev-parse', 'master'))[0]
    # F1 scoped publish, noise left alone (also F4 non-ASCII path in the same commit)
    [IO.File]::WriteAllText((Join-Path $fx.Nas 'a.txt'), "A`n", $u8)
    [IO.File]::WriteAllText((Join-Path $fx.Nas "$cjk.txt"), "cjk`n", $u8)
    [IO.File]::WriteAllText((Join-Path $fx.Nas 'peer.txt'), "peer dirty`n", $u8)
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action publish -BackendArgs @('-Paths', "a.txt,$cjk.txt", '-Message', 'add files', '-IgnoreNoise')
    Check 'F1 publish exits 0' ($r.ExitCode -eq 0) ($r.Output -join ' | ')
    $files = @(Up $fx.Upstream @('ls-tree', '-r', '--name-only', 'master'))
    Check 'F1 upstream holds a.txt' ($files -contains 'a.txt')
    Check 'F1 upstream does not hold peer.txt' (-not ($files -contains 'peer.txt'))
    Check 'F1 peer.txt keeps its bytes' ([IO.File]::ReadAllText((Join-Path $fx.Nas 'peer.txt')) -eq "peer dirty`n")
    Check 'F1 peer.txt is still the only uncommitted entry' ((@(Up $fx.Nas @('status', '--short')) -join '|') -eq '?? peer.txt')
    $esc = @(& git -C $fx.Upstream -c core.quotepath=true ls-tree -r --name-only master 2>&1 | ForEach-Object { "$_" })   # octal-escaped ASCII, immune to console code page
    Check 'F4 non-ASCII path reached the upstream' ($esc -contains '"\346\270\254\350\251\246.txt"')
    # F2 delete
    Remove-Item -LiteralPath (Join-Path $fx.Nas 'del.txt')
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action publish -BackendArgs @('-Paths', 'del.txt', '-Message', 'remove del', '-IgnoreNoise')
    Check 'F2 delete publish exits 0' ($r.ExitCode -eq 0) ($r.Output -join ' | ')
    Check 'F2 upstream no longer holds del.txt' (-not (@(Up $fx.Upstream @('ls-tree', '-r', '--name-only', 'master')) -contains 'del.txt'))
    # F3 rename
    Invoke-OfflineGit $fx.Nas mv a.txt b.txt | Out-Null
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action publish -BackendArgs @('-Paths', 'a.txt,b.txt', '-Message', 'rename', '-IgnoreNoise')
    Check 'F3 rename publish exits 0' ($r.ExitCode -eq 0) ($r.Output -join ' | ')
    $files = @(Up $fx.Upstream @('ls-tree', '-r', '--name-only', 'master'))
    Check 'F3 upstream has b.txt and not a.txt' (($files -contains 'b.txt') -and -not ($files -contains 'a.txt'))
    # F6 verify-published
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action verify-published
    Check 'F6 verify-published exits 0 and says OK' (($r.ExitCode -eq 0) -and (($r.Output -join "`n") -match 'OK verify-published'))
    # F5 failure injection: every ssh call fails -> non-zero exit, upstream untouched
    $before = @(Up $fx.Upstream @('rev-parse', 'master'))[0]
    [IO.File]::WriteAllText((Join-Path $fx.Nas 'c.txt'), "C`n", $u8)
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action publish -BackendArgs @('-Paths', 'c.txt', '-Message', 'must not land', '-IgnoreNoise') -Env @{ SGB_STUB_FAIL = 'ssh' }
    Check 'F5 ssh failure gives a non-zero exit' ($r.ExitCode -ne 0) "exit=$($r.ExitCode)"
    Check 'F5 upstream unchanged after the failed publish' (@(Up $fx.Upstream @('rev-parse', 'master'))[0] -eq $before)
    Check 'F5 stub recorded the ssh attempt' ((Get-FixtureStubCalls $fx | Where-Object { $_ -like 'ssh *' }).Count -gt 0)
    & git -C $fx.Upstream merge-base --is-ancestor $seedSha master
    Check 'F0 seed commit is an ancestor of the upstream tip' ($LASTEXITCODE -eq 0)
} finally { Remove-OfflineFixture $fx }
if ($script:fail -gt 0) { Write-Host "FAILED: $($script:fail)"; exit 1 }
Write-Host 'PASS'; exit 0
