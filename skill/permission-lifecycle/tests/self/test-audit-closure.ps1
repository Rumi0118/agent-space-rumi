# audit closure (v1.21.0): audit window since last watermark, accepted prompts,
# and per-segment decision list. One audit run must close every pattern it shows.
. "$PSScriptRoot\_common.ps1"
. "$script:SkillDir\script\lib-analysis.ps1"

# --- Get-UncoveredSegments ---
$r = @('Bash(git *)')
$u = @(Get-UncoveredSegments -Cmd 'cd /abs/x && foo --y' -Tool 'Bash' -AllowRules $r)
Assert-True ($u.Count -eq 1 -and $u[0] -eq 'foo --y') 'leading cd segment is stripped: uncovered segment of "cd /abs/x && foo --y" is "foo --y"'
Assert-True (@(Get-UncoveredSegments -Cmd 'cd /abs/x && git status' -Tool 'Bash' -AllowRules $r).Count -eq 0) 'cd + covered rest has no uncovered segment'
Assert-True (@(Get-UncoveredSegments -Cmd 'git log' -Tool 'Bash' -AllowRules $r).Count -eq 0) 'covered command has no uncovered segment'
$u2 = @(Get-UncoveredSegments -Cmd 'export A=1 && foo --x' -Tool 'Bash' -AllowRules @('Bash(export A=1)'))
Assert-True ($u2.Count -eq 1 -and $u2[0] -eq 'foo --x') 'exact-literal export rule covers only its segment'

# --- Get-PLEntryClass ---
$e = [pscustomobject]@{ tool = 'Bash'; cmd = 'cd /abs/x && python -c "print(1)"' }
Assert-True ((Get-PLEntryClass -Entry $e -AllowRules @('Bash(cd /abs/x)') -Accepted @()).class -eq 'open') 'python -c segment open without acceptance'
Assert-True ((Get-PLEntryClass -Entry $e -AllowRules @('Bash(cd /abs/x)') -Accepted @('Bash(python -c *)')).class -eq 'accepted') 'accepted pattern closes the open segment'
Assert-True ((Get-PLEntryClass -Entry $e -AllowRules @('Bash(cd /abs/x)', 'Bash(python *)') -Accepted @()).class -eq 'ok') 'fully covered -> ok'

$td = New-TempDir
$oldData = $env:PL_DATA_DIR; $oldProj = $env:PL_PROJECT_SETTINGS; $oldHome = $env:USERPROFILE
try {
    $home2 = Join-Path $td 'home'
    $settings = Join-Path $home2 '.claude\settings.json'
    Write-SettingsFixture -Path $settings -Rules @('Bash(git *)')
    $proj = Join-Path $td 'proj.json'
    Write-SettingsFixture -Path $proj -Rules @()
    $env:PL_DATA_DIR = $td; $env:PL_PROJECT_SETTINGS = $proj; $env:USERPROFILE = $home2
    $log = Join-Path $td 'execution-log.jsonl'
    $lines = @()
    function Add-Line { param([string]$Ts, [string]$Cmd) $script:lines += (@{ ts = $Ts; tool = 'Bash'; cmd = $Cmd } | ConvertTo-Json -Compress) }
    # old batch (before the last audit): must not resurface by default
    1..8 | ForEach-Object { Add-Line '2026-10-01T10:00:00' 'oldtool --retired' }
    # new batch (after the last audit)
    1..6 | ForEach-Object { Add-Line '2026-10-10T10:00:00' "cd /abs/repo && mytool --x $_" }
    1..6 | ForEach-Object { Add-Line '2026-10-10T11:00:00' "python -c ""print($_)""" }
    Write-Fixture -Path $log -Text (($lines -join "`n") + "`n")
    $wm = Join-Path $td 'watermark.json'
    Write-Fixture -Path $wm -Text '{"count":1,"date":"2026-10-05","ts":"2026-10-05T12:00:00"}'

    # --- window helpers ---
    Assert-True ((Get-PLWindowStart) -eq '2026-10-05T12:00:00') 'window start read from watermark ts'
    Write-Fixture -Path $wm -Text '{"count":1,"date":"2026-10-05"}'
    Assert-True ((Get-PLWindowStart) -eq '2026-10-05') 'window start falls back to watermark date'
    Write-Fixture -Path $wm -Text '{"count":1,"date":"2026-10-05","ts":"2026-10-05T12:00:00"}'
    $all = @(Get-ExecEntries -ExecLog $log)
    Assert-True (@(Select-PLEntriesSince -Entries $all -Since (Get-PLWindowStart)).Count -eq 12) 'window keeps only the 12 post-audit entries'
    Assert-True (@(Select-PLEntriesSince -Entries $all -Since $null).Count -eq 20) 'no window start -> all 20 entries'

    $cli = Join-Path $script:SkillDir 'script\permission-lifecycle-clean.ps1'
    $an  = Join-Path $script:SkillDir 'script\analyze-execution-log.ps1'

    # --- analyze default window: old batch gone, segment decision list present ---
    $out = (& powershell -NoProfile -ExecutionPolicy Bypass -File $an 2>&1 | Out-String)
    Assert-True ($LASTEXITCODE -eq 0) 'analyze exits 0'
    Assert-True ($out -match 'Window\s+: after 2026-10-05T12:00:00') 'header prints the audit window'
    Assert-True ($out -notmatch 'oldtool') 'pre-audit batch absent from default report'
    Assert-True ($out -match '\[NO RULE\] uncovered segments to decide') 'decision list section present'
    Assert-True ($out -match '\[\s*6x\s+6v\] Bash\|mytool --x') 'rest after the leading cd counted by stem (6x, 6 variants)'
    Assert-True ($out -notmatch 'x\s+\d+v\] Bash\|cd ') 'leading cd segment never reaches the decision list'
    Assert-True ($out -match '\[\s*6x\s+6v\] Bash\|python -c') 'varying python -c segments aggregate by stem (6x, 6 variants)'
    Assert-True ($out -match 'e\.g\. python -c "print\(') 'decision line shows an example segment'

    # --- -All restores the whole log (via CLI pass-through) ---
    $outAll = (& powershell -NoProfile -ExecutionPolicy Bypass -File $cli -Action analyze -All 2>&1 | Out-String)
    Assert-True ($outAll -match 'oldtool' -and $outAll -match 'Window\s+: whole log') 'analyze -All includes the pre-audit batch'

    # --- accept-pattern / list-accepted ---
    $acc = Join-Path $td 'accepted-prompts.json'
    $o = (& powershell -NoProfile -ExecutionPolicy Bypass -File $cli -Action accept-pattern -Rule 'Bash(python -c *)' -DryRun 2>&1 | Out-String)
    Assert-True ($o -match 'dry-run' -and -not (Test-Path $acc)) 'accept-pattern -DryRun writes nothing'
    & powershell -NoProfile -ExecutionPolicy Bypass -File $cli -Action accept-pattern -Rule 'Bash(python -c *)' -Reason 'arbitrary code' *> $null
    Assert-True ($LASTEXITCODE -eq 0 -and (Test-Path $acc)) 'accept-pattern writes accepted-prompts.json'
    $o = (& powershell -NoProfile -ExecutionPolicy Bypass -File $cli -Action accept-pattern -Rule 'Bash(python -c *)' 2>&1 | Out-String)
    Assert-True ($o -match 'no-op') 'accepting the same rule twice is a no-op'
    Assert-True (@(Get-PLAcceptedPatterns).Count -eq 1) 'exactly one accepted pattern stored'
    & powershell -NoProfile -ExecutionPolicy Bypass -File $cli -Action accept-pattern -Rule 'not a rule' *> $null
    Assert-True ($LASTEXITCODE -ne 0) 'malformed -Rule rejected'
    $o = (& powershell -NoProfile -ExecutionPolicy Bypass -File $cli -Action list-accepted 2>&1 | Out-String)
    Assert-True ($o -match 'Bash\(python -c \*\)' -and $o -match 'arbitrary code') 'list-accepted shows rule and reason'
    # v1.21.1: repeated accepts must stay a flat list (PS 5.1 ConvertFrom-Json nesting regression)
    foreach ($r in 'Bash(zzz-one *)', 'Bash(zzz-two *)', 'Bash(zzz-three *)') {
        & powershell -NoProfile -ExecutionPolicy Bypass -File $cli -Action accept-pattern -Rule $r *> $null
    }
    $flat = @(Get-PLAcceptedPatterns)
    Assert-True ($flat.Count -eq 4 -and ($flat -contains 'Bash(python -c *)') -and ($flat -contains 'Bash(zzz-three *)')) 'four sequential accepts give four flat patterns'
    Assert-True ((Get-Content $acc -Raw) -notmatch '"value"') 'accepted-prompts.json is not nested'
    $o = (& powershell -NoProfile -ExecutionPolicy Bypass -File $cli -Action accept-pattern -Rule 'Bash(zzz-one *)' 2>&1 | Out-String)
    Assert-True ($o -match 'no-op') 'duplicate detected after several accepts'
    $o = (& powershell -NoProfile -ExecutionPolicy Bypass -File $cli -Action list-accepted 2>&1 | Out-String)
    Assert-True (@($o -split "`n" | Where-Object { $_ -match '^\s+\d{4}-\d{2}-\d{2}\s+Bash\(' }).Count -eq 4) 'list-accepted prints one line per pattern'
    Assert-True (@(Get-AllowRules -SettingsFile $settings).Count -eq 1) 'accept-pattern never touches settings.json'

    # --- second run: accepted segment no longer resurfaces ---
    $out2 = (& powershell -NoProfile -ExecutionPolicy Bypass -File $an 2>&1 | Out-String)
    Assert-True ($out2 -notmatch '\[\s*\d+x\s+\d+v\] Bash\|python -c') 'accepted segment absent from decision list'
    Assert-True ($out2 -match '\[accepted\] 6') 'six entries classed [accepted]'
    $rp = @(Get-RulelessPatterns -ExecLog $log -SettingsFile $settings -ProjectSettingsFile @($proj) -MinCount 5 -Since (Get-PLWindowStart))
    Assert-True (@($rp | Where-Object { $_.pattern -match 'python' }).Count -eq 0) 'Get-RulelessPatterns excludes accepted entries'
    Assert-True (@($rp | Where-Object { $_.pattern -match 'oldtool' }).Count -eq 0) 'Get-RulelessPatterns honours -Since'

    # --- update-watermark writes ts and closes the window ---
    & powershell -NoProfile -ExecutionPolicy Bypass -File $cli -Action update-watermark *> $null
    $w = Get-Content $wm -Raw | ConvertFrom-Json
    Assert-True ($w.ts -match '^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}$' -and $null -ne $w.count -and $w.date) 'update-watermark writes count, date and ts'
    $out3 = (& powershell -NoProfile -ExecutionPolicy Bypass -File $an 2>&1 | Out-String)
    Assert-True ($out3 -match 'No Bash/PowerShell/Edit/Write entries in window') 'after update-watermark the old window is closed'
} finally {
    $env:PL_DATA_DIR = $oldData; $env:PL_PROJECT_SETTINGS = $oldProj; $env:USERPROFILE = $oldHome
    Remove-Item $td -Recurse -Force -ErrorAction SilentlyContinue
}
Exit-Result
