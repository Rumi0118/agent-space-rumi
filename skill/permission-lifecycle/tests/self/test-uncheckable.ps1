# [UNCHECKABLE] class: per-entry detection, analyze output, and exclusion from rule suggestions.
. "$PSScriptRoot\_common.ps1"
. "$script:SkillDir\script\lib-analysis.ps1"

function Test-Unc { param([string]$Cmd, [string]$Tool = 'Bash') Test-UncheckableEntry -Entry ([pscustomobject]@{ tool = $Tool; cmd = $Cmd }) }

# --- detection: positives (Bash and PowerShell) ---
$pos = @(
    'cd /c/x/qa7; for n in 1 2 3; do echo $n; done',
    'grep -c $''\r'' file',
    'echo $(date)',
    'echo `date`',
    'echo "value is $foo"',
    'while true; do sleep 1; done',
    'cd /abs/path && git status',
    'cd /c/x; git log --oneline',
    'echo $?'
)
foreach ($c in $pos) {
    Assert-True (Test-Unc $c 'Bash') "Bash uncheckable: $c"
    Assert-True (Test-Unc $c 'PowerShell') "PowerShell uncheckable: $c"
}
Assert-True ((@(Get-UncheckableReasons -Cmd 'cd /c/x; git log'))[0] -eq 'cd-git') 'cd + git reason is cd-git'

# --- detection: negatives ---
$neg = @(
    'git status',
    'grep -P ''\r'' file',
    'grep ''$foo'' file',
    'git -C /abs/path log',
    'cd /c/some/dir; ls',
    'cd /abs/path && mytool --run',
    'ls; git status',
    'cd /abs/path',
    'powershell -NoProfile -File C:\x\y.ps1 arg'
)
foreach ($c in $neg) { Assert-True (-not (Test-Unc $c 'Bash')) "Bash checkable: $c" }

# --- leading cd stripping ---
Assert-True ((Remove-PLLeadingCd -Cmd 'cd /a/b; ls -la') -eq 'ls -la') 'strip "cd X;"'
Assert-True ((Remove-PLLeadingCd -Cmd 'cd "C:/a b" && foo x') -eq 'foo x') 'strip quoted "cd X &&"'
Assert-True ((Remove-PLLeadingCd -Cmd 'cd /a/b') -eq 'cd /a/b') 'bare cd unchanged'
Assert-True ((Remove-PLLeadingCd -Cmd 'ls; cd /a; foo') -eq 'ls; cd /a; foo') 'non-leading cd unchanged'
Assert-True (-not (Test-Unc 'Get-ChildItem C:\x' 'PowerShell')) 'PowerShell checkable: Get-ChildItem'
Assert-True (-not (Test-UncheckableEntry -Entry ([pscustomobject]@{ tool = 'Edit'; file_path = 'C:\a\$b' }))) 'Edit entries are never uncheckable'
Assert-True (-not (Test-Unc '')) 'empty cmd is not uncheckable'
Assert-True (-not (Test-UncheckableEntry -Entry ([pscustomobject]@{ tool = 'Bash' }))) 'missing cmd is not uncheckable'

# --- analyze output and suggestion exclusion ---
$td = New-TempDir
$oldData = $env:PL_DATA_DIR; $oldProj = $env:PL_PROJECT_SETTINGS; $oldHome = $env:USERPROFILE
try {
    $home2 = Join-Path $td 'home'
    Write-SettingsFixture -Path (Join-Path $home2 '.claude\settings.json') -Rules @('Bash(git status:*)')
    $proj = Join-Path $td 'proj.json'
    Write-SettingsFixture -Path $proj -Rules @()
    $log = Join-Path $td 'execution-log.jsonl'
    $lines = @()
    function Add-Line { param([string]$Tool, [string]$Cmd) $script:lines += (@{ ts = '2026-10-01T00:00:00'; tool = $Tool; cmd = $Cmd } | ConvertTo-Json -Compress) }
    # 6 variants x 3 = 18 "cd X;" entries: checkable, judged on the rest ("ls -la")
    1..6 | ForEach-Object { $i = $_; 1..3 | ForEach-Object { Add-Line 'Bash' "cd /abs/dir$i; ls -la" } }
    # git after a leading cd: [UNCHECKABLE] cd-git
    1..2 | ForEach-Object { Add-Line 'Bash' 'cd /abs/repo; git status' }
    # covered by an allow rule but uncheckable: still [UNCHECKABLE]
    1..2 | ForEach-Object { Add-Line 'Bash' 'git status; echo $(date)' }
    # ordinary rule-less recurring command
    1..6 | ForEach-Object { Add-Line 'Bash' 'mytool --run' }
    # PowerShell uncheckable
    1..2 | ForEach-Object { Add-Line 'PowerShell' 'Write-Host $x' }
    # same 50-char group: one uncheckable, one not
    $prefix = 'mixedtool --option-one --option-two --option-three '
    Add-Line 'Bash' ($prefix + 'plain')
    Add-Line 'Bash' ($prefix + '$(whoami)')
    # edge inputs
    Add-Line 'Bash' ''
    $lines += '{"ts":"2026-10-01T00:00:00","tool":"Bash"}'
    $lines += 'not json at all'
    Write-Fixture -Path $log -Text (($lines -join "`n") + "`n")

    $env:PL_DATA_DIR = $td; $env:PL_PROJECT_SETTINGS = $proj; $env:USERPROFILE = $home2
    $entries = @(Get-ExecEntries -ExecLog $log)
    $uncN = @($entries | Where-Object { Test-UncheckableEntry -Entry $_ }).Count
    Assert-True ($uncN -eq (2 + 2 + 2 + 1)) "uncheckable entry count is $uncN (expected 7)"

    $rp = @(Get-RulelessPatterns -ExecLog $log -SettingsFile (Join-Path $home2 '.claude\settings.json') -MinCount 5)
    Assert-True (@($rp | Where-Object { ($_ | ConvertTo-Json -Compress) -match 'cd /abs/repo' }).Count -eq 0) 'cd-git entries absent from Get-RulelessPatterns'
    Assert-True (@($rp | Where-Object { ($_ | ConvertTo-Json -Compress) -match 'mytool' }).Count -ge 1) 'ordinary pattern still in Get-RulelessPatterns'
    $us = @(Get-UnifiedSuggestions -ExecLog $log -SettingsFile (Join-Path $home2 '.claude\settings.json') -ProjectSettingsFile @($proj))
    Assert-True (@($us | Where-Object { $_.suggestedRule -match '^Bash\(cd' }).Count -eq 0) 'no Bash(cd ...) wildcard suggestion'

    $script1 = Join-Path $script:SkillDir 'script\analyze-execution-log.ps1'
    $out = (& powershell -NoProfile -ExecutionPolicy Bypass -File $script1 2>&1 | Out-String)
    Assert-True ($LASTEXITCODE -eq 0) 'analyze exits 0'
    Assert-True ($out -match '\[UNCHECKABLE\] 7') 'class summary shows 7 uncheckable'
    $total = $entries.Count
    $m = [regex]::Match($out, '\[ok\] (\d+), \[accepted\] (\d+), \[NO RULE\] (\d+), \[one-off\] (\d+), \[UNCHECKABLE\] (\d+)')
    $sum = 0; 1..5 | ForEach-Object { $sum += [int]$m.Groups[$_].Value }
    Assert-True ($m.Success -and $sum -eq $total) "class counts sum to total ($sum of $total)"
    Assert-True ($out -match 'cd-git') 'category cd-git listed'
    Assert-True ($out -notmatch 'cd-prefix') 'no cd-prefix category any more'
    Assert-True ($out -match '\[\s*18x\s+1v\] Bash\|ls -la') 'cd-prefixed entries reach the decision list as their rest segment'
    Assert-True ($out -notmatch 'x\s+\d+v\] Bash\|cd ') 'no cd segment in the decision list'

    $out1 = (& powershell -NoProfile -ExecutionPolicy Bypass -File $script1 -TopN 1 2>&1 | Out-String)
    $m1 = [regex]::Match($out1, '\[ok\] (\d+), \[accepted\] (\d+), \[NO RULE\] (\d+), \[one-off\] (\d+), \[UNCHECKABLE\] (\d+)')
    Assert-True ($m1.Value -eq $m.Value) 'class counts unchanged with -TopN 1'

    # empty and missing log
    Write-Fixture -Path $log -Text ''
    & powershell -NoProfile -ExecutionPolicy Bypass -File $script1 *> $null
    Assert-True ($LASTEXITCODE -eq 0) 'analyze exits 0 on empty log'
    Remove-Item $log -Force
    & powershell -NoProfile -ExecutionPolicy Bypass -File $script1 *> $null
    Assert-True ($LASTEXITCODE -eq 0) 'analyze exits 0 on missing log'
} finally {
    $env:PL_DATA_DIR = $oldData; $env:PL_PROJECT_SETTINGS = $oldProj; $env:USERPROFILE = $oldHome
    Remove-Item $td -Recurse -Force -ErrorAction SilentlyContinue
}
Exit-Result
