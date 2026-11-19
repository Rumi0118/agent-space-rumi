#requires -Version 5.1
# v2.33.0 checks: the git queue sheet carries the I-M columns (summary, detail, held-at, job note, version),
# describe lists capability git-queue-fail-detail, the versions agree (>= 2.33.0), SKILL.md / README.md / the SPEC
# describe the columns, and the offline queue suite passes. ASCII only.
$ErrorActionPreference = 'Stop'
$assetRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
function Read-Text($p) { Get-Content -LiteralPath $p -Raw -Encoding UTF8 }
$tool = 'synology-git-' + 'backend'
$ps1 = Read-Text (Join-Path $assetRoot ($tool + '.ps1'))
$mod = Read-Text (Join-Path $assetRoot 'git-queue-sheet.ps1')
$skill = Read-Text (Join-Path $assetRoot 'SKILL.md')
$readme = Read-Text (Join-Path $assetRoot 'README.md')
$fail = $false
function Need($ok, $msg) { if (-not $ok) { Write-Host "FAIL: $msg"; $script:fail = $true } }
Need ($ps1 -match "(?m)^\s*capabilities\s*=\s*@\([^)]*'git-queue-fail-detail'") 'git-queue-fail-detail not in describe capabilities'
$h = [regex]::Match(($ps1 -split "`n")[0], '(\d+\.\d+\.\d+)').Groups[1].Value
$d = [regex]::Match($ps1, "(?m)^\s*version\s*=\s*'v?(\d+\.\d+\.\d+)'").Groups[1].Value
$s = [regex]::Match($skill, '(?m)^version:\s*v?(\d+\.\d+\.\d+)').Groups[1].Value
Need ($h -and $h -eq $d -and $d -eq $s) "versions differ: header=$h describe=$d skill=$s"
Need ($s -and [version]$s -ge [version]'2.33.0') "version $s is below 2.33.0"
Need ($mod -match "A:M") 'git-queue-sheet.ps1 does not use the A:M range'
Need ($mod -match 'SGB_QUEUE_NOTE') 'git-queue-sheet.ps1 does not read SGB_QUEUE_NOTE'
foreach ($t in 'git-queue-fail-detail', 'SGB_QUEUE_NOTE') {
    Need ($skill -match [regex]::Escape($t)) "SKILL.md does not name $t"
    Need ($readme -match [regex]::Escape($t)) "README.md does not name $t"
}
$spec = Join-Path (Split-Path -Parent (Split-Path -Parent $assetRoot)) ('project\synology-agent-script-maintain\Synology-git-' + 'backend-SPEC.md')
$sumZh = [string]::new([char[]]@(0x6458, 0x8981))
$verZh = [string]::new([char[]]@(0x7248, 0x672C))
Need (Test-Path -LiteralPath $spec) 'SPEC file is missing'
if (Test-Path -LiteralPath $spec) {
    $st = Read-Text $spec
    Need ($st.Contains('SGB_QUEUE_NOTE')) 'SPEC does not name SGB_QUEUE_NOTE'
    Need ($st.Contains($sumZh) -and $st.Contains($verZh)) 'SPEC does not describe the I (summary) and M (version) columns'
}
$suite = Join-Path $assetRoot 'tests\git-queue-sheet.tests.ps1'
Need (Test-Path -LiteralPath $suite) 'tests/git-queue-sheet.tests.ps1 is missing'
if (Test-Path -LiteralPath $suite) {
    $prev = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    try { $out = & powershell -NoProfile -ExecutionPolicy Bypass -File $suite 2>&1 | ForEach-Object { "$_" }; $code = $LASTEXITCODE } finally { $ErrorActionPreference = $prev }
    Need ($code -eq 0) "git-queue-sheet.tests failed: $((@($out) | Where-Object { $_ -match 'FAIL' }) -join ' / ')"
}
if ($fail) { exit 1 }
Write-Host 'PASS: git queue sheet I-M columns registered, documented and tested'
exit 0
