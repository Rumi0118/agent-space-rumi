$ErrorActionPreference = 'Stop'
$readmePath = Join-Path $PSScriptRoot '..\..\README.md'
$content = [string](Get-Content -LiteralPath $readmePath -Raw -Encoding UTF8)
$bullet = '讓「allow 彈跳視窗減少」實際發生在每一台機器上，不用單機規則數字（各機器 settings.json 各自累積、互不同步）當作進度指標——2026-09-08 使用者訂正：過去回報的單機規則數字沒有意義'
$pattern = '(?m)^-\s+' + [regex]::Escape($bullet) + '\s*$'
if ($content -match $pattern) {
    Write-Output 'GREEN: bullet present'
    exit 0
} else {
    Write-Output 'RED: bullet missing'
    exit 1
}