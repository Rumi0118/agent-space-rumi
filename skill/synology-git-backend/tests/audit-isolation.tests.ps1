# audit-isolation.tests.ps1
# Mode: Offline
# SPEC-8.8  test isolation (b12): no test writes its audit logs into the asset directory, so a self-test run (which forbids any
#           change to the asset directory) is not turned RED by a test run happening at the same time.
# The backend appends gitignored audit logs (upload-guard-audit.log, publish-ignorenoise-audit.log, publish-tempworktree-audit.log)
# NEXT TO ITSELF unless -AuditLogPath is given. This test checks the mechanism that keeps every test away from that default:
#   A  behavioral: through the shared fixture, a scoped publish (-IgnoreNoise) and a sync-upload-ahead -TempWorktree (the two paths
#      that write all three logs) leave every *audit*.log of the asset directory byte- and mtime-unchanged, and the audit lines
#      land in the per-fixture audit.log instead
#   B  a caller that passes its own -AuditLogPath keeps it (the fixture does not add a second one)
#   C  static: every tests\*.tests.ps1 that launches the backend either goes through Invoke-FixtureBackend or passes -AuditLogPath
# ASCII only. Exit: 0 pass, 1 fail
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'fixtures\offline-fixture.ps1')
$assetRoot = Split-Path $PSScriptRoot -Parent
$backend = Join-Path $assetRoot 'synology-git-backend.ps1'
$u8 = [Text.UTF8Encoding]::new($false)
$script:fail = 0
function Check([string]$name, [bool]$ok, [string]$detail = '') { if ($ok) { Write-Host "PASS $name" } else { Write-Host "FAIL $name $detail"; $script:fail++ } }
function Get-AuditSnapshot {
    @(Get-ChildItem -LiteralPath $assetRoot -File -Filter '*audit*.log' | Sort-Object Name | ForEach-Object { "$($_.Name)|$($_.Length)|$($_.LastWriteTimeUtc.Ticks)" }) -join ';'
}

$fx = New-OfflineFixture -SeedFiles @{ 'README.md' = "seed`n" }
try {
    $before = Get-AuditSnapshot
    [IO.File]::WriteAllText((Join-Path $fx.Nas 'a.txt'), "A`n", $u8)
    $r1 = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action publish -BackendArgs @('-Paths', 'a.txt', '-Message', 'add a', '-IgnoreNoise')
    Check 'A publish -IgnoreNoise exits 0' ($r1.ExitCode -eq 0) ($r1.Output -join ' | ')
    $f = Join-Path $fx.Root 'b.txt'; [IO.File]::WriteAllText($f, "B`n", $u8)
    $map = Join-Path $fx.Root 'b-map.json'
    [IO.File]::WriteAllText($map, (ConvertTo-Json -InputObject @(@{ local = ($f -replace '\\', '/'); remote = 'docs/b.txt' }) -Compress), $u8)
    $r2 = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action sync-upload-ahead -BackendArgs @('-TempWorktree', '-FileMapFile', $map, '-Message', 'add b')
    Check 'A sync-upload-ahead -TempWorktree exits 0' ($r2.ExitCode -eq 0) ($r2.Output -join ' | ')
    $after = Get-AuditSnapshot
    Check 'A asset-directory audit logs (names, sizes, mtimes) unchanged by the two runs' ($before -eq $after) "before=[$before] after=[$after]"
    $own = Join-Path $fx.Root 'audit.log'
    $lines = if (Test-Path -LiteralPath $own) { @(Get-Content -LiteralPath $own) } else { @() }
    Check 'A per-fixture audit.log holds an [upload-guard] line' ((@($lines | Where-Object { $_ -match '\[upload-guard\]' })).Count -ge 1) "lines=$($lines.Count)"
    Check 'A per-fixture audit.log holds a [temp-worktree] line' ((@($lines | Where-Object { $_ -match '\[temp-worktree\]' })).Count -ge 1) "lines=$($lines.Count)"

    # B: an explicit -AuditLogPath is kept (no second parameter, which would be a PowerShell binding error)
    $mine = Join-Path $fx.Root 'mine.log'
    [IO.File]::WriteAllText((Join-Path $fx.Nas 'c.txt'), "C`n", $u8)
    [IO.File]::WriteAllText((Join-Path $fx.Nas 'noise.txt'), "noise`n", $u8)   # -IgnoreNoise writes its audit line only when there is noise
    $r3 = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action publish -BackendArgs @('-Paths', 'c.txt', '-Message', 'add c', '-IgnoreNoise', '-AuditLogPath', $mine)
    Check 'B explicit -AuditLogPath: exits 0 (no duplicate-parameter error)' ($r3.ExitCode -eq 0) ($r3.Output -join ' | ')
    Check 'B explicit -AuditLogPath is the file that received the line' (Test-Path -LiteralPath $mine) 'mine.log missing'
    Check 'B asset-directory audit logs still unchanged' ($before -eq (Get-AuditSnapshot))
} finally { Remove-OfflineFixture $fx }

# C: static scan of every test file that launches the backend
$self = Split-Path -Leaf $PSCommandPath
# permission-hook-call-form.tests.ps1 only passes call-form samples (text containing '& $backend -Action read') to the hook script;
# it never starts the backend, so it is not a launcher.
$notLaunchers = @('permission-hook-call-form.tests.ps1')
foreach ($t in @(Get-ChildItem -LiteralPath $PSScriptRoot -Filter '*.tests.ps1' -File | Where-Object { $_.Name -ne $self -and $notLaunchers -notcontains $_.Name } | Sort-Object Name)) {
    $text = [IO.File]::ReadAllText($t.FullName)
    $launches = $text -match '(?m)-File \$(scriptPath|ps1|backend)\b|&\s+\$(backend|ps1|scriptPath)\b'
    if (-not $launches) { continue }
    Check "C $($t.Name): passes -AuditLogPath to the backend (or uses Invoke-FixtureBackend, which does)" ($text -match 'AuditLogPath|Invoke-FixtureBackend') 'launches the backend with the default audit location (the asset directory)'
}
$fixText = [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'fixtures\offline-fixture.ps1'))
Check 'C fixture Invoke-FixtureBackend adds -AuditLogPath' ($fixText -match '-AuditLogPath')
if ($script:fail -gt 0) { Write-Host "FAILED: $($script:fail)"; exit 1 }
Write-Host 'PASS'; exit 0
