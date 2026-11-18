#requires -Version 5.1
# v2.28.0 static checks: reclaim-uploads is registered everywhere the contract needs it, the docs and versions agree. ASCII only.
$ErrorActionPreference = 'Stop'
$assetRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
function Read-Text($p) { Get-Content -LiteralPath $p -Raw -Encoding UTF8 }
$tool = 'synology-git-' + 'backend'
$ps1 = Read-Text (Join-Path $assetRoot ($tool + '.ps1'))
$skill = Read-Text (Join-Path $assetRoot 'SKILL.md')
$readme = Read-Text (Join-Path $assetRoot 'README.md')
$fail = $false
function Need($ok, $msg) { if (-not $ok) { Write-Host "FAIL: $msg"; $script:fail = $true } }
Need ($ps1 -match "(?s)\[ValidateSet\([^)]*'reclaim-uploads'") 'not in ValidateSet'
Need ($ps1 -match "(?m)^\s*capabilities\s*=\s*@\([^)]*'reclaim-uploads'") 'not in describe capabilities'
Need ($ps1 -match "(?m)^\`$mutatingActions\s*=\s*@\([^)]*'reclaim-uploads'") 'not in $mutatingActions'
Need ($ps1 -match "(?m)^    'reclaim-uploads' \{") 'no action block'
Need ($ps1 -match 'Invoke-ReclaimUploads') 'reclaim function is not used by the backend'
$h = [regex]::Match(($ps1 -split "`n")[0], '(\d+\.\d+\.\d+)').Groups[1].Value
$d = [regex]::Match($ps1, "(?m)^\s*version\s*=\s*'v?(\d+\.\d+\.\d+)'").Groups[1].Value
$s = [regex]::Match($skill, '(?m)^version:\s*v?(\d+\.\d+\.\d+)').Groups[1].Value
Need ($h -and $h -eq $d -and $d -eq $s -and [version]$s -ge [version]'2.28.0') "versions differ or below 2.28.0: header=$h describe=$d skill=$s"
Need ($skill -match 'reclaim-uploads') 'SKILL.md does not mention reclaim-uploads'
Need ($readme -match 'reclaim-uploads') 'README.md does not mention reclaim-uploads'
$sn = [regex]::Match($skill, 'its (\d+) contract actions').Groups[1].Value
Need ($sn -and [int]$sn -ge 28) 'SKILL.md does not say >= 28 contract actions'
$rn = [regex]::Match($readme, '(\d+) ' + [char]0x500B + [char]0x5951 + [char]0x7D04 + [char]0x52D5 + [char]0x4F5C).Groups[1].Value
Need ($rn -and [int]$rn -ge 28) 'README.md does not say >= 28 (contract actions, zh)'
foreach ($t in 'reclaim-uploads-behavior', 'reclaim-uploads.tests') {
    Need ($skill -match [regex]::Escape($t)) "SKILL.md does not name $t"
    Need ($readme -match [regex]::Escape($t)) "README.md does not name $t"
}
$spec = Join-Path (Split-Path -Parent (Split-Path -Parent $assetRoot)) ('project\synology-agent-script-maintain\Synology-git-' + 'backend-SPEC.md')
if (Test-Path -LiteralPath $spec) { Need ((Read-Text $spec) -match 'reclaim-uploads') 'SPEC section 4 has no reclaim-uploads row' }
if ($fail) { exit 1 }
Write-Host 'PASS: reclaim-uploads registered and documented, >= v2.28.0'
exit 0
