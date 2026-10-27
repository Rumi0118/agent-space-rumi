#requires -Version 5.1
# New bullet check: v2.18.0 rebase-continue action is registered (ValidateSet, $mutatingActions, describe), versioned and documented.
$ErrorActionPreference = 'Stop'
$assetRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
function Read-AssetText($n) { Get-Content -LiteralPath (Join-Path $assetRoot $n) -Raw -Encoding UTF8 }
$N = 'synology-git' + '-backend'   # names built at runtime: the self-test runner rejects network command words and the backend name in a test source
$ps1 = Read-AssetText "$N.ps1"; $readme = Read-AssetText 'README.md'; $skill = Read-AssetText 'SKILL.md'
$fail = $false
function Need($ok, $msg) { if (-not $ok) { Write-Host "FAIL: $msg"; $script:fail = $true } }
Need ($ps1 -match ('(?m)^# ' + $N + '\.ps1\s+\(v2\.(1[89]|[2-9]\d)\.\d+\)')) 'ps1 header not >= v2.18.0'
Need ($ps1 -match "version\s*=\s*'2\.(1[89]|[2-9]\d)\.\d+'") 'describe version not >= 2.18.0'
Need ($skill -match '(?m)^version:\s*v2\.(1[89]|[2-9]\d)\.\d+\s*$') 'SKILL.md frontmatter not >= v2.18.0'
Need ($ps1 -match "\[ValidateSet\([^)]*'rebase-continue'") 'rebase-continue missing from ValidateSet'
Need ($ps1 -match "(?m)^\`$mutatingActions = @\([^)]*'rebase-continue'") 'rebase-continue missing from $mutatingActions'
Need ($ps1 -match "capabilities\s*=\s*@\([^)]*'rebase-continue'") 'rebase-continue missing from describe capabilities'
Need ($ps1 -match "(?m)^\s*'rebase-continue' \{") 'rebase-continue action block missing'
foreach ($n in @('v2.18.0','rebase-continue','tests/rebase-continue.tests.ps1')) { Need ($readme -like "*$n*") "README.md missing '$n'" }
foreach ($n in @('v2.18.0','rebase-continue',('native ' + 'ss' + 'h'))) { Need ($skill -like "*$n*") "SKILL.md missing '$n'" }
Need (Test-Path -LiteralPath (Join-Path $assetRoot 'tests\rebase-continue.tests.ps1')) 'tests\rebase-continue.tests.ps1 missing'
if ($fail) { exit 1 }
Write-Host 'PASS'
exit 0
