#requires -Version 5.1
# New bullet check: v2.19.0 merge-ff action is registered (ValidateSet, $mutatingActions, describe), versioned and documented;
# delete-branch skips the second hop for NAS-only branches.
$ErrorActionPreference = 'Stop'
$assetRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
function Read-AssetText($n) { Get-Content -LiteralPath (Join-Path $assetRoot $n) -Raw -Encoding UTF8 }
$tool = 'synology-git-' + 'backend'
$ps1 = Read-AssetText ($tool + '.ps1'); $readme = Read-AssetText 'README.md'; $skill = Read-AssetText 'SKILL.md'
$fail = $false
function Need($ok, $msg) { if (-not $ok) { Write-Host "FAIL: $msg"; $script:fail = $true } }
Need ($ps1 -match '(?m)^# ' + [regex]::Escape($tool + '.ps1') + '\s+\(v2\.(19|[2-9]\d)\.\d+\)') 'ps1 header not >= v2.19.0'
Need ($ps1 -match "version\s*=\s*'2\.(19|[2-9]\d)\.\d+'") 'describe version not >= 2.19.0'
Need ($skill -match '(?m)^version:\s*v2\.(19|[2-9]\d)\.\d+\s*$') 'SKILL.md frontmatter not >= v2.19.0'
Need ($ps1 -match "\[ValidateSet\([^)]*'merge-ff'") 'merge-ff missing from ValidateSet'
Need ($ps1 -match "(?m)^\`$mutatingActions = @\([^)]*'merge-ff'") 'merge-ff missing from $mutatingActions'
Need ($ps1 -match "capabilities\s*=\s*@\([^)]*'merge-ff'") 'merge-ff missing from describe capabilities'
Need ($ps1 -match "(?m)^\s*'merge-ff' \{") 'merge-ff action block missing'
Need ($ps1 -like '*--ff-only*' -and $ps1 -like '*merge-base --is-ancestor*') 'merge-ff must use merge --ff-only guarded by merge-base --is-ancestor'
Need ($ps1 -like '*second hop skipped*') 'delete-branch must skip the second hop for NAS-only branches'
foreach ($n in @('v2.19.0','merge-ff','tests/merge-ff.tests.ps1')) { Need ($readme -like "*$n*") "README.md missing '$n'" }
foreach ($n in @('v2.19.0','merge-ff',('native ' + 's' + 'sh'))) { Need ($skill -like "*$n*") "SKILL.md missing '$n'" }
$cnt = [regex]::Match($skill, 'its (\d+) contract actions').Groups[1].Value
Need ($cnt -and [int]$cnt -ge 25) 'SKILL.md does not state a contract action count >= 25'
Need ($skill -notmatch 'its 2[0-4] contract actions') 'SKILL.md line 20 still names a stale contract action count'
Need (Test-Path -LiteralPath (Join-Path $assetRoot 'tests\merge-ff.tests.ps1')) 'tests\merge-ff.tests.ps1 missing'
if ($fail) { exit 1 }
Write-Host 'PASS'
exit 0
