$ErrorActionPreference = 'Stop'
$readmePath = Join-Path $PSScriptRoot '..\..\README.md'
$content = [string](Get-Content -LiteralPath $readmePath -Raw -Encoding UTF8)
$bullet = '同一信號類別重複觸發時更新既有記錄而非新增條目'
$pattern = '(?m)^-\s+' + [regex]::Escape($bullet) + '\s*$'
if ($content -match $pattern) {
    Write-Output 'GREEN: bullet present'
    exit 0
} else {
    Write-Output 'RED: bullet missing'
    exit 1
}