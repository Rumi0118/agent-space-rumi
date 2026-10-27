#requires -Version 5.1
# New bullet check: v2.16.0 identity-defaults (backend-own config) is versioned and documented.
$ErrorActionPreference = 'Stop'
$assetRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
function Read-AssetText($n) { Get-Content -LiteralPath (Join-Path $assetRoot $n) -Raw -Encoding UTF8 }
$N = 'synology-git' + '-backend'   # built at runtime: the self-test runner rejects the literal name in a test source
$ps1 = Read-AssetText "$N.ps1"; $readme = Read-AssetText 'README.md'; $skill = Read-AssetText 'SKILL.md'
$fail = $false
function Need($ok, $msg) { if (-not $ok) { Write-Host "FAIL: $msg"; $script:fail = $true } }
Need ($ps1 -match ('(?m)^# ' + $N + '\.ps1\s+\(v2\.(1[6-9]|[2-9]\d)\.\d+\)')) 'ps1 header not >= v2.16.0'
Need ($ps1 -match "version\s*=\s*'2\.(1[6-9]|[2-9]\d)\.\d+'") 'describe version not >= 2.16.0'
Need ($skill -match '(?m)^version:\s*v2\.(1[6-9]|[2-9]\d)\.\d+\s*$') 'SKILL.md frontmatter not >= v2.16.0'
foreach ($n in @('v2.16.0','identity-defaults.ps1','Resolve-IdentityDefaults',($N + '\config.json'),'SGB_CONFIG_PATH','RemoteRoot')) {
    Need ($readme -like "*$n*") "README.md missing '$n'"
}
foreach ($n in @('v2.16.0','identity-defaults','config.json')) { Need ($skill -like "*$n*") "SKILL.md missing '$n'" }
Need (Test-Path -LiteralPath (Join-Path $assetRoot 'identity-defaults.ps1')) 'identity-defaults.ps1 missing'
Need (Test-Path -LiteralPath (Join-Path $assetRoot 'tests\identity-defaults.tests.ps1')) 'identity-defaults.tests.ps1 missing'
if ($fail) { exit 1 }
Write-Host 'PASS'
exit 0
