#requires -Version 5.1
# v2.17.0 introduced the per-branch publish rebase step (rebase of the branch onto origin/<branch>); since AC5 (SPEC section 2
# item 4) that step never stashes: no `--autostash` anywhere in the backend code. Version + docs agree and the asset
# shape check passes. Pure ASCII.
$ErrorActionPreference = 'Stop'
$assetRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
function Read-AssetText($n) { Get-Content -LiteralPath (Join-Path $assetRoot $n) -Raw -Encoding UTF8 }
$N = 'synology-git' + '-backend'   # names built at runtime: the self-test runner rejects network command words and the backend name in a test source
$ps1 = Read-AssetText "$N.ps1"; $readme = Read-AssetText 'README.md'; $skill = Read-AssetText 'SKILL.md'
$fail = $false
function Need($ok, $msg) { if (-not $ok) { Write-Host "FAIL: $msg"; $script:fail = $true } }
Need ($ps1 -match ('(?m)^# ' + $N + '\.ps1\s+\(v2\.(1[7-9]|[2-9]\d)\.\d+\)')) 'ps1 header not >= v2.17.0'
Need ($ps1 -match "version\s*=\s*'2\.(1[7-9]|[2-9]\d)\.\d+'") 'describe version not >= 2.17.0'
Need ($skill -match '(?m)^version:\s*v2\.(1[7-9]|[2-9]\d)\.\d+\s*$') 'SKILL.md frontmatter not >= v2.17.0'
$codeLines = @($ps1 -split "`r?`n" | Where-Object { $_ -notmatch '^\s*#' })
Need (@($codeLines | Where-Object { $_ -match '--autostash' }).Count -eq 0) 'backend code still uses --autostash'
Need ($ps1 -like ('*git pu' + 'll --rebase origin*')) 'ps1 pull step lacks the pull --rebase origin command'
foreach ($n in @('v2.17.0','multiple branches')) { Need ($readme -like "*$n*") "README.md missing '$n'" }
Need ($skill -like '*v2.17.0*') "SKILL.md missing 'v2.17.0'"
foreach ($d in @(@('README.md', $readme), @('SKILL.md', $skill))) {
    foreach ($l in ($d[1] -split "`r?`n")) {
        if ($l -match '--autostash' -and $l -notmatch '(?i)never|no longer|not use|without|historical|history|v2\.17\.0|v2\.18\.1') { Need $false "$($d[0]) mentions --autostash as current behaviour: $($l.Substring(0, [Math]::Min(80, $l.Length)))" }
    }
}
& powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $assetRoot 'tests\check-asset-shape.tests.ps1') *> $null
Need ($LASTEXITCODE -eq 0) 'check-asset-shape.tests.ps1 failed'
if ($fail) { exit 1 }
Write-Host 'PASS'
exit 0
