$ErrorActionPreference = 'Stop'
$spec = [IO.File]::ReadAllText((Join-Path $PSScriptRoot '..\..\..\Synology-git-backend-SPEC.md'), (New-Object System.Text.UTF8Encoding($false)))
$exec = [regex]::Match($spec, '(?ms)^### EXECUTE.*?(?=^### )').Value
$line = ($exec -split "`n" | Where-Object { $_ -match '多台電腦同時發布' } | Select-Object -First 1)
$sec11 = [regex]::IsMatch($spec, '(?m)^- ob-1：') -and [regex]::IsMatch($spec, '(?m)^- ob-2：')
$ok = $line -and -not $line.Contains('非同步發布') -and -not [regex]::IsMatch($spec, '(?m)^\|[^\r\n]*outbox-submit[^\r\n]*\|\s*$') -and $sec11
if ($ok) { Write-Output 'GREEN: section 3 line and section 4 table carry only confirmed text; ob-1 and ob-2 present'; exit 0 } else { Write-Output 'RED: section 3 line or section 4 table still carries unconfirmed outbox text, or ob-1/ob-2 missing'; exit 1 }
