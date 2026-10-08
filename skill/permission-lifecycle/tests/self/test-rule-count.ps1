# criterion 4 [count]: user-wide-only count shared by update-watermark and SessionStart.
. "$PSScriptRoot\_common.ps1"
$td = New-TempDir
$saveD = $env:PL_DATA_DIR; $saveU = $env:USERPROFILE
try {
    $env:USERPROFILE = $td
    $env:PL_DATA_DIR = Join-Path $td 'data'
    $rules = @(1..40 | ForEach-Object { "Bash(cmd$_ *)" })
    Write-SettingsFixture -Path (Join-Path $td '.claude\settings.json') -Rules $rules
    # project-level rules (M = 5) must never be counted
    Write-SettingsFixture -Path (Join-Path $td 'proj\.claude\settings.local.json') -Rules @(1..5 | ForEach-Object { "Bash(proj$_ *)" })
    . "$script:SkillDir\script\lib-analysis.ps1"
    Assert-True ((Get-PLRuleCount) -eq 40) 'Get-PLRuleCount = user-wide N (40)'

    $null = & powershell -NoProfile -ExecutionPolicy Bypass -File "$script:SkillDir\script\permission-lifecycle-clean.ps1" -Action update-watermark 2>&1
    $w = Get-Content (Join-Path $env:PL_DATA_DIR 'watermark.json') -Raw | ConvertFrom-Json
    Assert-True ($w.count -eq 40) 'update-watermark count = N'

    # SessionStart with watermark == N: delta 0, no pending-audit flag
    $null = & powershell -NoProfile -ExecutionPolicy Bypass -File "$script:SkillDir\hooks\hook-session-start.ps1" 2>&1
    $snap = Get-Content (Join-Path $env:PL_DATA_DIR 'rule-log.jsonl') -Tail 1 | ConvertFrom-Json
    Assert-True ($snap.count -eq 40) 'SessionStart snapshot count = N'
    Assert-True (-not (Test-Path (Join-Path $env:PL_DATA_DIR 'pending-audit.json'))) 'no audit flag when project-level rules exist but delta is 0'

    # watermark 5 -> delta 35 >= 30 -> flag with currentCount = N
    Write-Fixture -Path (Join-Path $env:PL_DATA_DIR 'watermark.json') -Text '{"count":5,"date":"2026-01-01"}'
    Remove-Item (Join-Path $env:PL_DATA_DIR 'rule-log.jsonl') -Force
    $null = & powershell -NoProfile -ExecutionPolicy Bypass -File "$script:SkillDir\hooks\hook-session-start.ps1" 2>&1
    $p = Get-Content (Join-Path $env:PL_DATA_DIR 'pending-audit.json') -Raw | ConvertFrom-Json
    Assert-True ($p.currentCount -eq 40) 'audit flag currentCount = N (project-level not added)'
} finally {
    $env:PL_DATA_DIR = $saveD; $env:USERPROFILE = $saveU
    Remove-Item $td -Recurse -Force -ErrorAction SilentlyContinue
}
Exit-Result
