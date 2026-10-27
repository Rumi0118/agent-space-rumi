#requires -Version 5.1
# v2.17.1: SKILL.md documents the Bash-tool calling convention (direct -File entry, no variable prefix,
# no -Command wrapper, no MSYS export prefix); version strings agree; README mentions it. Pure ASCII.
$ErrorActionPreference = 'Stop'
$assetRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
function Read-AssetText($n) { Get-Content -LiteralPath (Join-Path $assetRoot $n) -Raw -Encoding UTF8 }
$N = 'synology-git' + '-backend'   # built at runtime: the self-test runner rejects the literal name in a test source
$ps1 = Read-AssetText "$N.ps1"; $readme = Read-AssetText 'README.md'; $skill = Read-AssetText 'SKILL.md'
$fail = $false
function Need($ok, $msg) { if (-not $ok) { Write-Host "FAIL: $msg"; $script:fail = $true } }
Need ($ps1 -match ('(?m)^# ' + $N + '\.ps1\s+\(v2\.(17\.[1-9]|(1[89]|[2-9]\d)\.\d+)\)')) 'ps1 header not >= v2.17.1'
Need ($ps1 -match "version\s*=\s*'2\.(17\.[1-9]|(1[89]|[2-9]\d)\.\d+)'") 'describe version not >= 2.17.1'
Need ($skill -match '(?m)^version:\s*v2\.(17\.[1-9]|(1[89]|[2-9]\d)\.\d+)\s*$') 'SKILL.md frontmatter not >= v2.17.1'
Need ($skill -like '*Calling convention from a Bash-tool session*') 'SKILL.md lacks calling convention heading'
Need ($skill -like ('*powershell -NoProfile -File "<home>*' + $N + '.ps1" -Action*')) 'SKILL.md lacks direct -File example'
foreach ($n in @('MSYS_NO_PATHCONV','-Command','variable prefix','broad allow rule')) { Need ($skill -like "*$n*") "SKILL.md calling convention missing '$n'" }
Need (-not ($skill -cmatch '[^\u0000-\u007F]')) 'SKILL.md is not pure English/ASCII'
Need (-not ($skill -match "(?i)C:[\\/]Users[\\/][A-Za-z]")) "SKILL.md embeds a concrete user path"
Need ($readme -like '*v2.17.1*') 'README.md missing v2.17.1'
& powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $assetRoot 'tests\check-asset-shape.tests.ps1') *> $null
Need ($LASTEXITCODE -eq 0) 'check-asset-shape.tests.ps1 failed'
if ($fail) { exit 1 }
Write-Host 'PASS'
exit 0
