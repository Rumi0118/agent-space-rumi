# criterion 1 [data-dir]: Get-PLDataDir, no PSScriptRoot-derived data location,
# pretooluse inline rule equals lib rule, CLI from skill dir writes only to PL_DATA_DIR.
. "$PSScriptRoot\_common.ps1"
. "$script:SkillDir\script\lib-analysis.ps1"
$td = New-TempDir
$saveD = $env:PL_DATA_DIR; $saveU = $env:USERPROFILE
try {
    $env:PL_DATA_DIR = Join-Path $td 'data'
    Assert-True ((Get-PLDataDir) -eq $env:PL_DATA_DIR) 'Get-PLDataDir honours PL_DATA_DIR'
    $env:PL_DATA_DIR = ''
    $env:USERPROFILE = 'C:\fake-home'
    Assert-True ((Get-PLDataDir) -eq 'C:\fake-home\.claude\hooks\permission-lifecycle') 'Get-PLDataDir default under USERPROFILE'

    # pretooluse inline rule must evaluate to the same value
    $src = Get-Content "$script:SkillDir\hooks\hook-pretooluse-block.ps1" -Raw
    $m = [regex]::Match($src, '(?m)^\$DATA_DIR\s*=\s*(.+)$')
    Assert-True $m.Success 'pretooluse hook defines DATA_DIR inline'
    $inl = Invoke-Expression $m.Groups[1].Value
    Assert-True ($inl -eq (Get-PLDataDir)) 'pretooluse inline default equals Get-PLDataDir'
    $env:PL_DATA_DIR = Join-Path $td 'data'
    $inl2 = Invoke-Expression $m.Groups[1].Value
    Assert-True ($inl2 -eq (Get-PLDataDir)) 'pretooluse inline override equals Get-PLDataDir'

    # static scan: no data location derived from PSScriptRoot / SCRIPT_DIR
    $files = @(Get-ChildItem "$script:SkillDir\hooks\*.ps1") + @(Get-ChildItem "$script:SkillDir\script\*.ps1")
    Assert-True ($files.Count -eq 6) "6 scripts under hooks/ and script/ (found $($files.Count))"
    foreach ($f in $files) {
        $bad = @(Get-Content $f.FullName | Where-Object {
            ($_ -match '^\s*[^#\s]') -and (
                ($_ -match 'DATA_DIR\s*=\s*Split-Path') -or
                (($_ -match '\$(SCRIPT_DIR|PSScriptRoot)') -and ($_ -match '\.jsonl|watermark|pending-audit|analysis-check-state|analysis-reminded'))
            ) })
        Assert-True ($bad.Count -eq 0) "$($f.Name): no PSScriptRoot-derived data path"
    }

    # run CLI from the skill dir; data must land only in PL_DATA_DIR
    $env:PL_DATA_DIR = Join-Path $td 'data'
    $env:USERPROFILE = $td
    Write-SettingsFixture -Path (Join-Path $td '.claude\settings.json') -Rules @('Bash(a *)', 'Bash(b *)')
    $before = @(Get-ChildItem $script:SkillDir -Recurse -File | ForEach-Object { $_.FullName + $_.Length })
    $null = & powershell -NoProfile -ExecutionPolicy Bypass -File "$script:SkillDir\script\permission-lifecycle-clean.ps1" -Action update-watermark 2>&1
    Assert-True (Test-Path (Join-Path $env:PL_DATA_DIR 'watermark.json')) 'watermark.json written under PL_DATA_DIR'
    $after = @(Get-ChildItem $script:SkillDir -Recurse -File | ForEach-Object { $_.FullName + $_.Length })
    Assert-True ((Compare-Object $before $after).Count -eq 0) 'skill dir has no new or changed files after CLI run'
} finally {
    $env:PL_DATA_DIR = $saveD; $env:USERPROFILE = $saveU
    Remove-Item $td -Recurse -Force -ErrorAction SilentlyContinue
}
Exit-Result
