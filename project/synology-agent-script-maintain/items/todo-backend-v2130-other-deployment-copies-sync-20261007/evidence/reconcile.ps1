# state-audit-reconcile.ps1 - reconcile a state audit against the scope's bullet total.
# -Purpose: file whose '- ' lines are the bullets (indexed from 0). -Verdicts: lines "<index> satisfied|violated".
# Exit 0 only when every bullet has exactly one verdict and all are satisfied; otherwise exit 1.
param(
    [Parameter(Mandatory)][string]$Purpose,
    [Parameter(Mandatory)][string]$Verdicts
)
$ErrorActionPreference = 'Stop'
$utf8 = New-Object System.Text.UTF8Encoding($false)
$bullets = @([regex]::Matches([IO.File]::ReadAllText($Purpose, $utf8), '(?m)^- .+$') | ForEach-Object { $_.Value })
$ok = $true
if ($bullets.Count -eq 0) { Write-Output 'FAIL: Purpose holds no bullet; an empty audit cannot pass'; exit 1 }
$seen = @{}
foreach ($line in ([IO.File]::ReadAllText($Verdicts, $utf8) -split "`r?`n")) {
    if ($line.Trim() -eq '') { continue }
    $m = [regex]::Match($line, '^\s*(\d+)\s+(satisfied|violated)\s*$')
    if (-not $m.Success) { Write-Output "FAIL: unreadable verdict line: $line"; $ok = $false; continue }
    $i = [int]$m.Groups[1].Value
    if ($i -ge $bullets.Count) { Write-Output "FAIL: verdict index $i is outside 0..$($bullets.Count - 1)"; $ok = $false; continue }
    if (-not $seen.ContainsKey($i)) { $seen[$i] = @() }
    $seen[$i] += $m.Groups[2].Value
}
for ($i = 0; $i -lt $bullets.Count; $i++) {
    if (-not $seen.ContainsKey($i)) { Write-Output "FAIL: bullet $i has no verdict: $($bullets[$i])"; $ok = $false }
    elseif ($seen[$i].Count -gt 1) { Write-Output "FAIL: bullet $i has $($seen[$i].Count) verdicts"; $ok = $false }
    elseif ($seen[$i][0] -ne 'satisfied') { Write-Output "FAIL: bullet $i violated: $($bullets[$i])"; $ok = $false }
    else { Write-Output "PASS: bullet $i satisfied" }
}
if ($ok) { exit 0 } else { exit 1 }
