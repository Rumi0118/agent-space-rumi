# criterion 3 [gitignore]: runtime products are ignored by the repo .gitignore.
. "$PSScriptRoot\_common.ps1"
$repo = Split-Path (Split-Path $script:SkillDir -Parent) -Parent
$gi = Join-Path $repo '.gitignore'
if (-not (Test-Path $gi)) { Write-Output "  SKIP: no .gitignore at $repo (skill dir not inside the repo)"; exit 0 }
$names = 'watermark.json','rule-log.jsonl','execution-log.jsonl','deny-log.jsonl','whitelist-log.jsonl','pending-audit.json','analysis-check-state.json','analysis-reminded-x.flag'
$text = Get-Content $gi -Raw
foreach ($n in $names) {
    $pat = if ($n -like 'analysis-reminded-*') { 'analysis-reminded-\*\.flag' } else { [regex]::Escape($n) }
    Assert-True ($text -match "skill/permission-lifecycle/.*$pat|$pat") ".gitignore lists $n"
}
$git = Get-Command git -ErrorAction SilentlyContinue
if ($git -and (Test-Path (Join-Path $repo '.git'))) {
    foreach ($n in $names) {
        $rel = "skill/permission-lifecycle/$n"
        & git -C $repo check-ignore -q -- $rel
        Assert-True ($LASTEXITCODE -eq 0) "git check-ignore $n"
    }
    $tracked = @(& git -C $repo ls-files -- 'skill/permission-lifecycle/*.jsonl' 'skill/permission-lifecycle/watermark.json' 'skill/permission-lifecycle/pending-audit.json')
    Assert-True ($tracked.Count -eq 0) 'no runtime data file is tracked'
}
Exit-Result
