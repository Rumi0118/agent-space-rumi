$ErrorActionPreference = 'Stop'
$spec = [IO.File]::ReadAllText((Join-Path $PSScriptRoot '..\..\..\Synology-git-backend-SPEC.md'), (New-Object System.Text.UTF8Encoding($false)))
$m = [regex]::Match($spec, '(?ms)^## 11\. 非同步發布.*?(?=^## \d|\z)')
$exec = [regex]::Match($spec, '(?ms)^### EXECUTE.*?(?=^### )').Value
$line = ($exec -split "`n" | Where-Object { $_ -match '多台電腦同時發布' } | Select-Object -First 1)
$ok = $line -and $line.Contains('§11') -and -not $line.Contains('輪到才取 NAS 鎖。')
if ($ok) { Write-Output 'GREEN: section 3 EXECUTE line points to section 11'; exit 0 } else { Write-Output 'RED: section 3 EXECUTE line still says take the NAS lock when the turn comes without section 11'; exit 1 }
