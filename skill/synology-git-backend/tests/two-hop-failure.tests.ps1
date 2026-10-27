# two-hop-failure.tests.ps1
# Mode: Offline
# SPEC-5b   two-hop publish: hop 1 (commit on the NAS tree) succeeds, hop 2 (push to upstream) fails
# SPEC-8.5  SPEC section 8 category 5 (second-hop failure)
# Local bare upstream (hop 2) + non-bare NAS tree (hop 1). A pre-receive hook rejects the push. Every committing action must
# answer PARTIAL (exit 3), published=false, verified=false, the commit field set to the kept NAS commit, and exactly ONE
# safe_next_action (a single non-empty string). Upstream must be unchanged and the NAS commit kept (never rolled back).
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
function Check-Partial([string]$label, $fx, $r, [string]$tipBefore) {
    $res = Get-Result $r
    $nasHead = (Up $fx.Nas @('rev-parse', 'HEAD')).Trim()
    Check "$label status PARTIAL (not COMPLETED, not FAILED), exit 3" (($r.ExitCode -eq 3) -and $null -ne $res -and $res.status -eq 'PARTIAL') "exit=$($r.ExitCode) $($r.Output -join ' | ')"
    if ($null -eq $res) { return }
    Check "$label verified=false and published=false" (($res.verified -eq $false) -and ($res.published -eq $false)) "verified=$($res.verified) published=$($res.published)"
    Check "$label exactly one safe_next_action (one non-empty single-line string)" (($res.safe_next_action -is [string]) -and $res.safe_next_action.Trim().Length -gt 0 -and $res.safe_next_action -notmatch "[\r\n]") "$($res.safe_next_action)"
    Check "$label hop 1 kept (NAS HEAD is the commit field), hop 2 failed (upstream tip unchanged)" (($res.commit -eq $nasHead) -and ((Up $fx.Upstream @('rev-parse', 'master')).Trim() -eq $tipBefore)) "commit=$($res.commit) nas=$nasHead"
    Check "$label the rejected push is stated in the output" (($r.Output -join "`n") -match 'push')
}
$fx = New-OfflineFixture -SeedFiles @{ 'README.md' = "seed`n"; 'old.txt' = "old`n" }
try {
    $hook = Join-Path $fx.Upstream 'hooks\pre-receive'
    [IO.File]::WriteAllText($hook, "#!/bin/sh`necho rejected-by-test-hook >&2`nexit 1`n", $u8)
    $tip = (Up $fx.Upstream @('rev-parse', 'master')).Trim()

    [IO.File]::WriteAllText((Join-Path $fx.Nas 'a.txt'), "A`n", $u8)
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action publish -BackendArgs @('-Paths', 'a.txt', '-Message', 'add a')
    Check-Partial 'publish' $fx $r $tip

    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action remove-commit -BackendArgs @('-RemotePath', 'old.txt', '-Message', 'remove old')
    Check-Partial 'remove-commit' $fx $r $tip

    [IO.File]::WriteAllText((Join-Path $fx.Nas 'c.txt'), "C`n", $u8)
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action nas-commit-native -BackendArgs @('-BranchName', 'master', '-Message', 'native c', '-SkipRebase', '-Paths', 'c.txt')
    Check-Partial 'nas-commit-native' $fx $r $tip
} finally { Remove-OfflineFixture $fx }
if ($script:fail -gt 0) { Write-Host "FAILED: $($script:fail)"; exit 1 }
Write-Host 'PASS'; exit 0
