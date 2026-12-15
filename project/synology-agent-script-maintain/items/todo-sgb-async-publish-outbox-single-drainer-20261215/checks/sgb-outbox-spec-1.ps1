$ErrorActionPreference = 'Stop'
$spec = [IO.File]::ReadAllText((Join-Path $PSScriptRoot '..\..\..\Synology-git-backend-SPEC.md'), (New-Object System.Text.UTF8Encoding($false)))
$m = [regex]::Match($spec, '(?ms)^## 11\. 非同步發布.*?(?=^## \d|\z)')
$exec = [regex]::Match($spec, '(?ms)^### EXECUTE.*?(?=^### )').Value
$ok = $m.Success -and $m.Value.Contains('ob-1') -and $m.Value.Contains('不取 NAS 鎖') -and $m.Value.Contains('不等待') -and $m.Value.Contains('不自己處理 git') -and $m.Value.Contains('LOCK_TIMEOUT')
if ($ok) { Write-Output 'GREEN: SPEC section 11 states ob-1'; exit 0 } else { Write-Output 'RED: SPEC section 11 (ob-1) missing'; exit 1 }
