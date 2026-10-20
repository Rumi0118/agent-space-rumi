#requires -Version 5.1
# v2.17.0: publish pull step is `git pull --rebase --autostash origin <branch>`; version + docs agree,
# every other README bullet is intact, asset shape check passes. Pure ASCII.
$ErrorActionPreference = 'Stop'
$assetRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
function Read-AssetText($n) { Get-Content -LiteralPath (Join-Path $assetRoot $n) -Raw -Encoding UTF8 }
$ps1 = Read-AssetText 'synology-git-backend.ps1'; $readme = Read-AssetText 'README.md'; $skill = Read-AssetText 'SKILL.md'
$fail = $false
function Need($ok, $msg) { if (-not $ok) { Write-Host "FAIL: $msg"; $script:fail = $true } }
Need ($ps1 -match '(?m)^# synology-git-backend\.ps1\s+\(v2\.(1[7-9]|[2-9]\d)\.\d+\)') 'ps1 header not >= v2.17.0'
Need ($ps1 -match "version\s*=\s*'2\.(1[7-9]|[2-9]\d)\.\d+'") 'describe version not >= 2.17.0'
Need ($skill -match '(?m)^version:\s*v2\.(1[7-9]|[2-9]\d)\.\d+\s*$') 'SKILL.md frontmatter not >= v2.17.0'
Need ($ps1 -like '*git pull --rebase --autostash origin*') 'ps1 pull step lacks --autostash'
foreach ($n in @('v2.17.0','--autostash','multiple branches')) { Need ($readme -like "*$n*") "README.md missing '$n'" }
foreach ($n in @('v2.17.0','--autostash')) { Need ($skill -like "*$n*") "SKILL.md missing '$n'" }
# every README bullet of the pre-change snapshot survives verbatim, except the version-line bullet that is rewritten
$snapFile = Join-Path $env:USERPROFILE '.claude\execute-targets\target-20261008-todo-publish-ignorenoise-rebase-fail-20260914.json'
if (Test-Path -LiteralPath $snapFile) {
    $t = Get-Content -LiteralPath $snapFile -Raw -Encoding UTF8 | ConvertFrom-Json
    $snap = @($t.branches[0].purpose_snapshots | Where-Object { $_.slug -eq 'synology-git-backend' })[0].content
    $readmeLines = $readme -split "`r?`n"
    $lost = 0
    foreach ($m in [regex]::Matches($snap, '(?m)^- .+$')) {
        $b = $m.Value.TrimEnd("`r")
        if ($b -match 'v2\.16\.0') { continue }
        if ($readmeLines -notcontains $b) { $lost++; Write-Host ("FAIL: README bullet lost/changed (starts: " + $b.Substring(0, [Math]::Min(12, $b.Length)).Length + " chars)") }
    }
    Need ($lost -eq 0) "$lost README bullet(s) changed unexpectedly"
}
& powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $assetRoot 'tests\check-asset-shape.tests.ps1') *> $null
Need ($LASTEXITCODE -eq 0) 'check-asset-shape.tests.ps1 failed'
if ($fail) { exit 1 }
Write-Host 'PASS'
exit 0
