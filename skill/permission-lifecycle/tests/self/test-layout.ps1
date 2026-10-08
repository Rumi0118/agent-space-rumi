# criterion 2 [single-copy]: runtime data and stale code copies do not live at the skill root.
. "$PSScriptRoot\_common.ps1"
$rootPs1 = @(Get-ChildItem $script:SkillDir -File -Filter '*.ps1' -ErrorAction SilentlyContinue)
Assert-True ($rootPs1.Count -eq 0) "no .ps1 at skill root (found $($rootPs1.Count))"
foreach ($n in 'watermark.json','rule-log.jsonl','execution-log.jsonl','deny-log.jsonl','whitelist-log.jsonl','pending-audit.json','analysis-check-state.json') {
    Assert-True (-not (Test-Path (Join-Path $script:SkillDir $n))) "no data file $n at skill root"
}
foreach ($d in 'hooks','script','tests\self') {
    Assert-True (Test-Path (Join-Path $script:SkillDir $d)) "dir $d exists"
}
foreach ($f in 'hooks\hook-pretooluse-block.ps1','hooks\hook-session-start.ps1','hooks\hook-userpromptsubmit-analysis-check.ps1','script\lib-analysis.ps1','script\permission-lifecycle-clean.ps1','script\analyze-execution-log.ps1') {
    Assert-True (Test-Path (Join-Path $script:SkillDir $f)) "code file $f exists"
}
Exit-Result
