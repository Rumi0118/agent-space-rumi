# criterion 5 [scratch-filter]: scratch entries never become candidates, parent keys not inflated.
. "$PSScriptRoot\_common.ps1"
. "$script:SkillDir\script\lib-analysis.ps1"
$td = New-TempDir
try {
    $log = Join-Path $td 'execution-log.jsonl'
    $set = Join-Path $td 'settings.json'
    Write-SettingsFixture -Path $set -Rules @()
    $lines = @()
    # 6 scratch Edit entries across distinct dirs (would cluster under C:\ClaudeCode\**)
    1..6 | ForEach-Object { $lines += (@{ ts = '2026-10-01T00:00:00'; tool = 'Edit'; file_path = "C:\ClaudeCode\tmp\d$_\f$_.md" } | ConvertTo-Json -Compress) }
    1..6 | ForEach-Object { $lines += (@{ ts = '2026-10-01T00:00:00'; tool = 'Edit'; file_path = "C:\ClaudeCode\tmp_x$_\f$_.md" } | ConvertTo-Json -Compress) }
    # 6 non-scratch Edit entries
    1..6 | ForEach-Object { $lines += (@{ ts = '2026-10-01T00:00:00'; tool = 'Edit'; file_path = "C:\ClaudeCode\commands\sub$_\c$_.md" } | ConvertTo-Json -Compress) }
    # 6 Bash entries touching scratch, 6 not
    1..6 | ForEach-Object { $lines += (@{ ts = '2026-10-01T00:00:00'; tool = 'Bash'; cmd = "cat C:\ClaudeCode\tmp\a$_.txt" } | ConvertTo-Json -Compress) }
    1..6 | ForEach-Object { $lines += (@{ ts = '2026-10-01T00:00:00'; tool = 'Bash'; cmd = "mytool --run" } | ConvertTo-Json -Compress) }
    Write-Fixture -Path $log -Text (($lines -join "`n") + "`n")

    $entries = @(Get-ExecEntries -ExecLog $log)
    Assert-True ($entries.Count -eq 12) "Get-ExecEntries drops 18 scratch entries (kept $($entries.Count) of 30)"

    $cl = @(Get-EditWritePathClusters -ExecLog $log -SettingsFile $set -MinCount 5 -MinDistinctPaths 2)
    $scratchHit = @($cl | Where-Object { ($_ | ConvertTo-Json -Compress) -match 'tmp' })
    Assert-True ($scratchHit.Count -eq 0) 'path clusters contain no scratch path'
    $okHit = @($cl | Where-Object { ($_ | ConvertTo-Json -Compress) -match 'commands' })
    Assert-True ($okHit.Count -ge 1) 'non-scratch commands cluster still present'
    $parent = @($cl | Where-Object { $_.totalCount -gt 6 })
    Assert-True ($parent.Count -eq 0) 'no parent key inflated by scratch entries'

    $rp = @(Get-RulelessPatterns -ExecLog $log -SettingsFile $set -MinCount 5)
    $rpScratch = @($rp | Where-Object { ($_ | ConvertTo-Json -Compress) -match '\\\\tmp\\\\' })
    Assert-True ($rpScratch.Count -eq 0) 'ruleless patterns contain no scratch Bash cmd'
    Assert-True (@($rp | Where-Object { ($_ | ConvertTo-Json -Compress) -match 'mytool' }).Count -ge 1) 'non-scratch Bash pattern still reported'
} finally { Remove-Item $td -Recurse -Force -ErrorAction SilentlyContinue }
Exit-Result
