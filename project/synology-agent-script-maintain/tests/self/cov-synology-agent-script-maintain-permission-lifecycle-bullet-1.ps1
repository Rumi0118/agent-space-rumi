$ErrorActionPreference = 'Stop'
$readmePath = Join-Path $PSScriptRoot '..\..\README.md'
$content = [string](Get-Content -LiteralPath $readmePath -Raw -Encoding UTF8)
$bullet = '方向一：允許項目整合——找出可合併的 allow rule（wildcard 合併、stale rule 清理），且整併結果要能確實推送到所有機器套用，不是改完一台就算數；需要一個跨機同步機制取代目前逐機手動編輯 settings.json 的做法'
$pattern = '(?m)^-\s+' + [regex]::Escape($bullet) + '\s*$'
if ($content -match $pattern) {
    Write-Output 'GREEN: bullet present'
    exit 0
} else {
    Write-Output 'RED: bullet missing'
    exit 1
}