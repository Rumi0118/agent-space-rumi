# completed-after-verification.tests.ps1
# Mode: Offline
# SPEC-3    COMPLETED is reported only after the required verification passed; gate question sgb-8
# SPEC-8.3  SPEC section 8 (result contract), SPEC section 3 (verify-published / nas-rev-sync)
# Behaviour (runs the backend against the offline fixture):
#   V1 a publish whose post-push probe cannot confirm the upstream tip (published true, verified false) is NOT COMPLETED:
#      PARTIAL, exit 3, code PUBLISHED_UNVERIFIED, safe_next_action names verify-published
#   V2 the normal publish stays COMPLETED with published true AND verified true
#   V3 a non-publish action that finishes (merge-ff to a newer target) stays COMPLETED with published false (action status only)
# Documents (content assertions on SKILL.md and README.md):
#   D1 SKILL.md says backend COMPLETED is an action status, and that a caller reports done only with published, verified and a
#      passed verify-published / nas-rev-sync; COMPLETED with published false means nothing was published
#   D2 SKILL.md names PUBLISHED_UNVERIFIED
#   D3 the -Force sentence lists what -Force really skips (basehash guard, move destination refusal, archive-plan same-day refusal)
#      and says the upload-guard is not waived
#   D4 README.md carries the same rule (action status vs completion claim)
#   D5 the dry-run text in SKILL.md says the rehearsal COMPLETED means nothing was published
# ASCII only. Exit: 0 pass, 1 fail
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'fixtures\offline-fixture.ps1')
$skillDir = Split-Path $PSScriptRoot -Parent
$backend = Join-Path $skillDir 'synology-git-backend.ps1'
$u8 = [Text.UTF8Encoding]::new($false)
$script:fail = 0
function Check([string]$name, [bool]$ok, [string]$detail = '') { if ($ok) { Write-Host "PASS $name" } else { Write-Host "FAIL $name $detail"; $script:fail++ } }
function Get-Result($r) {
    $last = @($r.Output | Where-Object { "$_".Trim() -ne '' }) | Select-Object -Last 1
    try { return ("$last" | ConvertFrom-Json) } catch { return $null }
}
function Txt($r) { "exit=$($r.ExitCode) " + ($r.Output -join ' | ') }
$fx = New-OfflineFixture -SeedFiles @{ 'README.md' = "seed`n" }
try {
    # V1: the probe that sets `verified` (ls-remote origin refs/heads/<b> after the push) fails -> verified stays false
    [IO.File]::WriteAllText((Join-Path $fx.Nas 'v.txt'), "V`n", $u8)
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action publish -BackendArgs @('-Paths', 'v.txt', '-Message', 'add v') -Env @{ SGB_STUB_FAIL_MATCH = 'git ls-remote origin refs/heads/' }
    $res = Get-Result $r
    Check 'V1 published but not verified: the commit is on upstream' ((& git -C $fx.Upstream ls-tree --name-only master) -contains 'v.txt') (Txt $r)
    Check 'V1 published true, verified false is not COMPLETED: PARTIAL, exit 3' (($r.ExitCode -eq 3) -and $null -ne $res -and $res.status -eq 'PARTIAL' -and $res.published -eq $true -and $res.verified -eq $false) (Txt $r)
    Check 'V1 code PUBLISHED_UNVERIFIED and safe_next_action names verify-published' ($null -ne $res -and $res.code -eq 'PUBLISHED_UNVERIFIED' -and "$($res.safe_next_action)" -match 'verify-published') (Txt $r)
    # V2: normal publish
    [IO.File]::WriteAllText((Join-Path $fx.Nas 'w.txt'), "W`n", $u8)
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action publish -BackendArgs @('-Paths', 'w.txt', '-Message', 'add w')
    $res = Get-Result $r
    Check 'V2 normal publish: COMPLETED, exit 0, published true AND verified true' (($r.ExitCode -eq 0) -and $null -ne $res -and $res.status -eq 'COMPLETED' -and $res.published -eq $true -and $res.verified -eq $true) (Txt $r)
    # V3: merge-ff to a newer target: COMPLETED with published false (an action status, nothing published)
    & git -C $fx.Nas fetch -q origin 2>&1 | Out-Null
    & git -C $fx.Clone pull -q origin master 2>&1 | Out-Null
    [IO.File]::WriteAllText((Join-Path $fx.Clone 'x.txt'), "X`n", $u8)
    & git -C $fx.Clone add x.txt 2>&1 | Out-Null; & git -C $fx.Clone commit -q -m 'x' 2>&1 | Out-Null; & git -C $fx.Clone push -q origin master 2>&1 | Out-Null
    & git -C $fx.Nas fetch -q origin 2>&1 | Out-Null
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action merge-ff -BackendArgs @('-BranchName', 'origin/master')
    $res = Get-Result $r
    Check 'V3 merge-ff to a newer target: COMPLETED, exit 0, published false (action status only)' (($r.ExitCode -eq 0) -and $null -ne $res -and $res.status -eq 'COMPLETED' -and $res.published -eq $false) (Txt $r)
} finally { Remove-OfflineFixture $fx }

$skill = [IO.File]::ReadAllText((Join-Path $skillDir 'SKILL.md'))
$readme = [IO.File]::ReadAllText((Join-Path $skillDir 'README.md'))
Check 'D1 SKILL.md: backend COMPLETED is an action status, not the caller''s completion claim' ($skill -match 'action status' -and $skill -match 'completion claim')
Check 'D1 SKILL.md: done only with published true AND verified true AND a passed verify-published / nas-rev-sync' ($skill -match 'published: true.{0,40}verified: true' -and $skill -match 'verify-published')
Check 'D1 SKILL.md: COMPLETED with published false means nothing was published' ($skill -match '(?s)published: false.{0,200}nothing (was|is) published')
Check 'D2 SKILL.md names the PUBLISHED_UNVERIFIED code' ($skill -match 'PUBLISHED_UNVERIFIED')
$forceLine = @($skill -split "`n" | Where-Object { $_ -match '`-Force`' -and $_ -match 'basehash' }) | Select-Object -First 1
Check 'D3 -Force sentence lists the basehash guard, the move destination refusal and the archive-plan same-day refusal' ($forceLine -match 'basehash' -and $forceLine -match '`move`' -and $forceLine -match 'archive-plan') "$forceLine"
Check 'D3 -Force sentence says the upload-guard is not waived' ($forceLine -match 'upload-guard') "$forceLine"
Check 'D3 the false claim "only skips the .basehash stale-baseline guard" is gone' ($skill -notmatch '-Force`? only skips the')
Check 'D4 README.md: action status vs completion claim, published/verified rule' ($readme -match 'action status' -and $readme -match 'verified' -and $readme -match 'verify-published')
Check 'D5 SKILL.md dry-run text: rehearsal COMPLETED / DRYRUN_OK means nothing was published' ($skill -match '(?s)DRYRUN_OK.{0,400}nothing (was|is) published|nothing (was|is) published.{0,400}DRYRUN_OK')
if ($script:fail -gt 0) { Write-Host "FAILED: $($script:fail)"; exit 1 }
Write-Host 'PASS'; exit 0
