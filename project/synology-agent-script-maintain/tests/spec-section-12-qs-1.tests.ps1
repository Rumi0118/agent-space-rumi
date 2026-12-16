$ErrorActionPreference='Stop'
. 'C:\Users\User\.claude\skills\execute-item\script\check-lib.ps1'
$spec=[IO.File]::ReadAllText((Join-Path $PSScriptRoot '..\Synology-git-backend-SPEC.md'),[Text.Encoding]::UTF8)
$m=[regex]::Match($spec,'(?ms)^## 12\. 排隊逾時\s*$(.*)')
if(-not $m.Success){ Fail 'SPEC has no "## 12. 排隊逾時" section' } else {
  $sec=$m.Groups[1].Value
  foreach($e in 'qs-1','LockTimeoutSec','30 秒','FAIL','LOCK_TIMEOUT','SHEET_DOWN','取得'){
    Assert-Match -Name "section 12 has $e" -Text $sec -Pattern ([regex]::Escape($e)) }
}
exit (Complete-Check)
