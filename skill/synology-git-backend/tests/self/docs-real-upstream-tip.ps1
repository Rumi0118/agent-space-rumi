#requires -Version 5.1
# Contract criterion 8 (sgb real upstream tip item): the docs state the real-upstream-tip rule.
# Backend SKILL.md "Upstream baseline rule" section holds MAIN TREE LAGS UPSTREAM and merge-ff -BranchName origin/;
# neither SKILL.md nor README.md of the backend holds the old sentence "only reaches hop 1";
# the wrapper SKILL.md holds MAIN TREE LAGS UPSTREAM.
$ErrorActionPreference = 'Stop'
$assetRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$wrapRoot = Join-Path (Split-Path -Parent $assetRoot) 'synology-agent-script'
function Read-Text($p) { Get-Content -LiteralPath $p -Raw -Encoding UTF8 }
$skill = Read-Text (Join-Path $assetRoot 'SKILL.md')
$readme = Read-Text (Join-Path $assetRoot 'README.md')
$wSkill = Read-Text (Join-Path $wrapRoot 'SKILL.md')
$fail = $false
function Need($ok, $msg) { if (-not $ok) { Write-Host "FAIL: $msg"; $script:fail = $true } }
$sec = [regex]::Match($skill, '(?s)\n## Upstream baseline rule\r?\n(.*?)(\r?\n## |\z)')
Need $sec.Success 'backend SKILL.md has no "## Upstream baseline rule" section'
if ($sec.Success) {
    Need ($sec.Groups[1].Value -match 'MAIN TREE LAGS UPSTREAM') 'Upstream baseline rule section lacks MAIN TREE LAGS UPSTREAM'
    Need ($sec.Groups[1].Value -match 'merge-ff -BranchName origin/') 'Upstream baseline rule section lacks "merge-ff -BranchName origin/"'
}
$old = 'only reaches ' + 'hop 1'
Need ($skill -notmatch [regex]::Escape($old)) "backend SKILL.md still holds the old sentence '$old'"
Need ($readme -notmatch [regex]::Escape($old)) "backend README.md still holds the old sentence '$old'"
Need ($wSkill -match 'MAIN TREE LAGS UPSTREAM') 'wrapper SKILL.md lacks MAIN TREE LAGS UPSTREAM'
if ($fail) { exit 1 }
Write-Host 'PASS: docs state the real-upstream-tip rule'
exit 0
