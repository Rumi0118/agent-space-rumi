$ErrorActionPreference = 'Stop'
$readmePath = Join-Path $PSScriptRoot '..\..\README.md'
$content = [string](Get-Content -LiteralPath $readmePath -Raw -Encoding UTF8)
$bullet = '方向二：免 allow 替代路徑——延續 permission-lifecycle SKILL 既有 PreToolUse hook 硬攔截機制（目前只涵蓋破壞性操作，攔截後要求 Claude 改走替代做法），確認其實際攔截效果並評估是否該擴大涵蓋範圍到更多「原本會跳 allow」的操作'
$pattern = '(?m)^-\s+' + [regex]::Escape($bullet) + '\s*$'
if ($content -match $pattern) {
    Write-Output 'GREEN: bullet present'
    exit 0
} else {
    Write-Output 'RED: bullet missing'
    exit 1
}