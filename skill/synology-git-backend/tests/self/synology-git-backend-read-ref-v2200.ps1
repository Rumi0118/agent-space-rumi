#requires -Version 5.1
# New bullet check: v2.20.0 read -Ref is implemented (param, validation, fail-closed cleanup, baseline hint), versioned and documented.
$ErrorActionPreference = 'Stop'
$assetRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
function Read-AssetText($n) { Get-Content -LiteralPath (Join-Path $assetRoot $n) -Raw -Encoding UTF8 }
$tool = 'synology-git-' + 'backend'
$ps1 = Read-AssetText ($tool + '.ps1'); $readme = Read-AssetText 'README.md'; $skill = Read-AssetText 'SKILL.md'
$fail = $false
function Need($ok, $msg) { if (-not $ok) { Write-Host "FAIL: $msg"; $script:fail = $true } }
Need ($ps1 -match '(?m)^# ' + [regex]::Escape($tool + '.ps1') + '\s+\(v2\.(2\d|[3-9]\d)\.\d+\)') 'ps1 header not >= v2.20.0'
Need ($ps1 -match "version\s*=\s*'2\.(2\d|[3-9]\d)\.\d+'") 'describe version not >= 2.20.0'
Need ($skill -match '(?m)^version:\s*v2\.(2\d|[3-9]\d)\.\d+\s*$') 'SKILL.md frontmatter not >= v2.20.0'
Need ($ps1 -match '(?m)^\s*\[string\]\$Ref,') 'param $Ref missing'
Need ($ps1 -match "capabilities\s*=\s*@\([^)]*'read-ref'") 'read-ref missing from describe capabilities'
Need ($ps1 -like '*cat-file --filters*') 'read -Ref must read committed content with git cat-file --filters'
Need ($ps1 -like '*-Ref requires -LocalFile*') 'read -Ref must require -LocalFile'
Need ($ps1 -like '*-Ref has illegal characters*') 'read -Ref must validate the ref characters'
Need ($ps1 -match 'refOk' -and $ps1 -like '*sgbref.part*') 'read -Ref must clean up on failure (no file, no .basehash)'
Need ($ps1 -match 'Move-Item -LiteralPath \$partial -Destination \$LocalFile -Force') 'read -Ref must overwrite an existing -LocalFile like plain read'
Need ($ps1 -like '*/tmp/sgb-wt-**' -and $ps1 -like '*read -Ref*') 'baseline refusal must name read -Ref under TempWorktree'
foreach ($n in @('v2.20.0', 'read -Ref', 'tests/read-ref.tests.ps1')) { Need ($readme -like "*$n*") "README.md missing '$n'" }
foreach ($n in @('v2.20.0', 'read -Ref', 'tests/read-ref.tests.ps1')) { Need ($skill -like "*$n*") "SKILL.md missing '$n'" }
Need (Test-Path -LiteralPath (Join-Path $assetRoot 'tests\read-ref.tests.ps1')) 'tests\read-ref.tests.ps1 missing'
if ($fail) { exit 1 }
Write-Host 'PASS'
exit 0
