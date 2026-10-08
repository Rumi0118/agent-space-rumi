# project-rules: coverage judgments also honor project-level allow rules (v1.18.0); writes unchanged.
. "$PSScriptRoot\_common.ps1"
. "$script:SkillDir\script\lib-analysis.ps1"
$td = New-TempDir
try {
    $log  = Join-Path $td 'execution-log.jsonl'
    $set  = Join-Path $td 'settings.json'
    $proj = Join-Path $td 'settings.local.json'
    $bad  = Join-Path $td 'bad.local.json'
    Write-SettingsFixture -Path $set -Rules @()
    Write-SettingsFixture -Path $proj -Rules @('Bash(mytool *)')
    Write-Fixture -Path $bad -Text '{ not json'
    $lines = @()
    1..6 | ForEach-Object { $lines += (@{ ts = '2026-10-01T00:00:00'; tool = 'Bash'; cmd = "mytool --run" } | ConvertTo-Json -Compress) }
    1..6 | ForEach-Object { $lines += (@{ ts = '2026-10-01T00:00:00'; tool = 'Bash'; cmd = "othertool --go" } | ConvertTo-Json -Compress) }
    Write-Fixture -Path $log -Text (($lines -join "`n") + "`n")

    $eff = @(Get-EffectiveAllowRules -SettingsFile $set -ProjectSettingsFile @($proj))
    Assert-True ($eff -contains 'Bash(mytool *)') 'effective rules include project-level rule'
    $effBad = @(Get-EffectiveAllowRules -SettingsFile $set -ProjectSettingsFile @($bad, (Join-Path $td 'missing.json')))
    Assert-True ($effBad.Count -eq 0) 'corrupt or missing project file contributes nothing and does not throw'

    $before = @(Get-RulelessPatterns -ExecLog $log -SettingsFile $set -MinCount 5)
    Assert-True (@($before | Where-Object { ($_ | ConvertTo-Json -Compress) -match 'mytool' }).Count -ge 1) 'without project file: mytool reported as ruleless'
    $after = @(Get-RulelessPatterns -ExecLog $log -SettingsFile $set -ProjectSettingsFile @($proj) -MinCount 5)
    Assert-True (@($after | Where-Object { ($_ | ConvertTo-Json -Compress) -match 'mytool' }).Count -eq 0) 'with project file: mytool no longer ruleless'
    Assert-True (@($after | Where-Object { ($_ | ConvertTo-Json -Compress) -match 'othertool' }).Count -ge 1) 'uncovered pattern still reported'

    $env:PL_PROJECT_SETTINGS = "$proj;$bad;$(Join-Path $td 'nope.json')"
    $found = @(Get-PLProjectSettingsFiles)
    Remove-Item Env:\PL_PROJECT_SETTINGS
    Assert-True ($found.Count -eq 2) 'Get-PLProjectSettingsFiles honors PL_PROJECT_SETTINGS and drops missing files'

    Assert-True ((Test-CommandCovered -Cmd 'foo bar' -Tool 'Bash' -AllowRules @('Bash(sed [x)', 'Bash(foo *)')) -eq $true) 'invalid wildcard rule is skipped, later rule still matches'
    Assert-True ((Test-CommandCovered -Cmd 'zzz' -Tool 'Bash' -AllowRules @('Bash(sed [x)')) -eq $false) 'invalid wildcard rule alone does not throw'

    $userRules = @(Get-AllowRules -SettingsFile $set)
    Assert-True ($userRules.Count -eq 0) 'Get-AllowRules stays user-wide only'
    $clean = Get-Content "$script:SkillDir\script\permission-lifecycle-clean.ps1" -Raw
    Assert-True ($clean -match 'Get-AllowRules -SettingsFile \$USER_SETTINGS') 'clean script still uses user-wide Get-AllowRules'
} finally { Remove-Item $td -Recurse -ErrorAction SilentlyContinue }
Exit-Result
