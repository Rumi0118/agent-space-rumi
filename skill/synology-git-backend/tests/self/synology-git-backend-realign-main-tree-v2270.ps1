#requires -Version 5.1
# v2.27.0 static checks: realign-main-tree is registered everywhere the contract needs it, the docs and versions agree. ASCII only.
$ErrorActionPreference = 'Stop'
$assetRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
function Read-Text($p) { Get-Content -LiteralPath $p -Raw -Encoding UTF8 }
$tool = 'synology-git-' + 'backend'
$ps1 = Read-Text (Join-Path $assetRoot ($tool + '.ps1'))
$skill = Read-Text (Join-Path $assetRoot 'SKILL.md')
$readme = Read-Text (Join-Path $assetRoot 'README.md')
$fail = $false
function Need($ok, $msg) { if (-not $ok) { Write-Host "FAIL: $msg"; $script:fail = $true } }
Need ($ps1 -match "(?s)\[ValidateSet\([^)]*'realign-main-tree'") 'not in ValidateSet'
Need ($ps1 -match "(?m)^\s*capabilities\s*=\s*@\([^)]*'realign-main-tree'") 'not in describe capabilities'
Need ($ps1 -match "(?m)^\`$mutatingActions\s*=\s*@\([^)]*'realign-main-tree'") 'not in $mutatingActions'
Need ($ps1 -match "(?m)^    'realign-main-tree' \{") 'no action block'
Need ($ps1 -match 'Test-CommitsSupersededByUpstream') 'proof function is not used by the backend'
$h = [regex]::Match(($ps1 -split "`n")[0], '(\d+\.\d+\.\d+)').Groups[1].Value
$d = [regex]::Match($ps1, "(?m)^\s*version\s*=\s*'v?(\d+\.\d+\.\d+)'").Groups[1].Value
$s = [regex]::Match($skill, '(?m)^version:\s*v?(\d+\.\d+\.\d+)').Groups[1].Value
Need ($h -eq '2.27.0' -and $d -eq '2.27.0' -and $s -eq '2.27.0') "versions differ: header=$h describe=$d skill=$s (want 2.27.0)"
Need ($skill -match 'realign-main-tree') 'SKILL.md does not mention realign-main-tree'
Need ($readme -match 'realign-main-tree') 'README.md does not mention realign-main-tree'
Need ($skill -match '27 contract actions') 'SKILL.md does not say 27 contract actions'
Need ($readme.Contains('27 ' + [char]0x500B + [char]0x5951 + [char]0x7D04 + [char]0x52D5 + [char]0x4F5C)) 'README.md does not say 27 (contract actions, zh)'
foreach ($t in 'realign-main-tree-behavior', 'realign-main-tree.tests') {
    Need ($skill -match [regex]::Escape($t)) "SKILL.md does not name $t"
    Need ($readme -match [regex]::Escape($t)) "README.md does not name $t"
}
$spec = Join-Path (Split-Path -Parent (Split-Path -Parent $assetRoot)) ('project\synology-agent-script-maintain\Synology-git-' + 'backend-SPEC.md')
if (Test-Path -LiteralPath $spec) { Need ((Read-Text $spec) -match 'realign-main-tree') 'SPEC section 4 has no realign-main-tree row' }
if ($fail) { exit 1 }
Write-Host 'PASS: realign-main-tree registered and documented, v2.27.0'
exit 0
