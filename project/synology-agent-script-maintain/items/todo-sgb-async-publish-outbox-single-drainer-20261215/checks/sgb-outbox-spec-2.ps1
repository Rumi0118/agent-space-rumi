$ErrorActionPreference = 'Stop'
$spec = [IO.File]::ReadAllText((Join-Path $PSScriptRoot '..\..\..\Synology-git-backend-SPEC.md'), (New-Object System.Text.UTF8Encoding($false)))
$m = [regex]::Match($spec, '(?ms)^## 11\. 非同步發布.*?(?=^## \d|\z)')
$exec = [regex]::Match($spec, '(?ms)^### EXECUTE.*?(?=^### )').Value
$ok = $m.Success -and $m.Value.Contains('ob-2') -and $m.Value.Contains('只有一個專門的處理者') -and $m.Value.Contains('同 repo 先到先排') -and $m.Value.Contains('寫回該列') -and $m.Value.Contains('§3 VERIFY')
if ($ok) { Write-Output 'GREEN: SPEC section 11 states ob-2'; exit 0 } else { Write-Output 'RED: SPEC section 11 (ob-2) missing'; exit 1 }
