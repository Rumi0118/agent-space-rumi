#requires -Version 5.1
# Contract criterion 9 (sgb real upstream tip item): the backend version is above 2.24.1 and the wrapper version is above 1.3.8;
# each version equals its SKILL frontmatter version; the backend describe version equals its header.
$ErrorActionPreference = 'Stop'
$assetRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$wrapRoot = Join-Path (Split-Path -Parent $assetRoot) 'synology-agent-script'
function Read-Text($p) { Get-Content -LiteralPath $p -Raw -Encoding UTF8 }
$tool = 'synology-git-' + 'backend'
$bPs1 = Read-Text (Join-Path $assetRoot ($tool + '.ps1'))
$bSkill = Read-Text (Join-Path $assetRoot 'SKILL.md')
$wPs1 = Read-Text (Join-Path $wrapRoot 'script\synology-agent-script.ps1')
$wSkill = Read-Text (Join-Path $wrapRoot 'SKILL.md')
$fail = $false
function Need($ok, $msg) { if (-not $ok) { Write-Host "FAIL: $msg"; $script:fail = $true } }
function Ver($m) { if ($m.Success) { [version]$m.Groups[1].Value } else { $null } }
$bHead = Ver ([regex]::Match(($bPs1 -split "`n")[0], '(\d+\.\d+\.\d+)'))
$bDesc = Ver ([regex]::Match($bPs1, "(?m)^\s*version\s*=\s*'v?(\d+\.\d+\.\d+)'"))
$bSk = Ver ([regex]::Match($bSkill, '(?m)^version:\s*v?(\d+\.\d+\.\d+)'))
$wHead = Ver ([regex]::Match(($wPs1 -split "`n")[0], '(\d+\.\d+\.\d+)'))
$wDesc = Ver ([regex]::Match($wPs1, "(?m)^\s*version\s*=\s*'v?(\d+\.\d+\.\d+)'"))
$wSk = Ver ([regex]::Match($wSkill, '(?m)^version:\s*v?(\d+\.\d+\.\d+)'))
Need ($bHead -and $bHead -gt [version]'2.24.1') "backend header version $bHead is not above 2.24.1"
Need ($bHead -and $bDesc -and $bHead -eq $bDesc) "backend describe version $bDesc differs from header $bHead"
Need ($bHead -and $bSk -and $bHead -eq $bSk) "backend SKILL frontmatter version $bSk differs from header $bHead"
Need ($wHead -and $wHead -gt [version]'1.3.8') "wrapper header version $wHead is not above 1.3.8"
Need ($wHead -and $wDesc -and $wHead -eq $wDesc) "wrapper describe version $wDesc differs from header $wHead"
Need ($wHead -and $wSk -and $wHead -eq $wSk) "wrapper SKILL frontmatter version $wSk differs from header $wHead"
if ($fail) { exit 1 }
Write-Host "PASS: backend $bHead, wrapper $wHead, all versions consistent"
exit 0
