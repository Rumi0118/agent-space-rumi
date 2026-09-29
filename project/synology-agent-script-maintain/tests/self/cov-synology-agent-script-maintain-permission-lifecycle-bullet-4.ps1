$ErrorActionPreference = 'Stop'
$readmePath = Join-Path $PSScriptRoot '..\..\README.md'
$content = [string](Get-Content -LiteralPath $readmePath -Raw -Encoding UTF8)
$bullet = '不取代 permission-lifecycle-clean.ps1 的實際稽核操作；本專案負責確認上述兩個方向是否真的執行、是否真的跨機生效'
$pattern = '(?m)^-\s+' + [regex]::Escape($bullet) + '\s*$'
if ($content -match $pattern) {
    Write-Output 'GREEN: bullet present'
    exit 0
} else {
    Write-Output 'RED: bullet missing'
    exit 1
}