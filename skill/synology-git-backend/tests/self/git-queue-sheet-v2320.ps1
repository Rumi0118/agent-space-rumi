#requires -Version 5.1
# v2.32.0 checks: the git queue sheet (git-queue-sheet.ps1) and the queue-hold / queue-release actions are registered,
# documented in SKILL.md / README.md / the SPEC, the versions agree (>= 2.32.0), and the offline queue suite passes. ASCII only.
$ErrorActionPreference = 'Stop'
$assetRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
function Read-Text($p) { Get-Content -LiteralPath $p -Raw -Encoding UTF8 }
$tool = 'synology-git-' + 'backend'
$ps1 = Read-Text (Join-Path $assetRoot ($tool + '.ps1'))
$skill = Read-Text (Join-Path $assetRoot 'SKILL.md')
$readme = Read-Text (Join-Path $assetRoot 'README.md')
$fail = $false
function Need($ok, $msg) { if (-not $ok) { Write-Host "FAIL: $msg"; $script:fail = $true } }
Need (Test-Path -LiteralPath (Join-Path $assetRoot 'git-queue-sheet.ps1')) 'git-queue-sheet.ps1 is missing'
Need ($ps1 -match 'git-queue-sheet\.ps1') 'the backend does not load git-queue-sheet.ps1'
foreach ($a in 'queue-hold', 'queue-release') {
    Need ($ps1 -match "(?s)\[ValidateSet\([^)]*'$a'") "$a not in ValidateSet"
    Need ($ps1 -match "(?m)^\s*capabilities\s*=\s*@\([^)]*'$a'") "$a not in describe capabilities"
    Need ($skill -match [regex]::Escape($a)) "SKILL.md does not mention $a"
    Need ($readme -match [regex]::Escape($a)) "README.md does not mention $a"
}
Need ($ps1 -match "(?m)^\s*capabilities\s*=\s*@\([^)]*'git-queue-sheet'") 'git-queue-sheet not in describe capabilities'
Need ($ps1 -match '\[string\]\$QueueToken') 'no -QueueToken parameter'
Need ($ps1 -match 'Enter-SgbQueue') 'mutating actions do not enter the queue'
$h = [regex]::Match(($ps1 -split "`n")[0], '(\d+\.\d+\.\d+)').Groups[1].Value
$d = [regex]::Match($ps1, "(?m)^\s*version\s*=\s*'v?(\d+\.\d+\.\d+)'").Groups[1].Value
$s = [regex]::Match($skill, '(?m)^version:\s*v?(\d+\.\d+\.\d+)').Groups[1].Value
Need ($h -and $h -eq $d -and $d -eq $s) "versions differ: header=$h describe=$d skill=$s"
Need ($s -and [version]$s -ge [version]'2.32.0') "version $s is below 2.32.0"
$n = [regex]::Match($skill, 'its (\d+) contract actions').Groups[1].Value
Need ($n -and [int]$n -ge 36) "SKILL.md line 20 action count '$n' is below 36"
$zh = [string]::new([char[]]@(0x500B, 0x5951, 0x7D04, 0x52D5, 0x4F5C))
$rn = [regex]::Match($readme, '(\d+) ' + $zh).Groups[1].Value
Need ($rn -and [int]$rn -ge 36) "README.md action count '$rn' is below 36"
Need ($rn -eq $n) "SKILL.md ($n) and README.md ($rn) action counts differ"
foreach ($t in 'git-queue-sheet.tests', 'git-queue-sheet-v2320', 'SHEET_DOWN', 'STALE_TAKEOVER', 'CUT_IN', 'PUSHED_UNDER') {
    Need ($skill -match [regex]::Escape($t)) "SKILL.md does not name $t"
    Need ($readme -match [regex]::Escape($t)) "README.md does not name $t"
}
$spec = Join-Path (Split-Path -Parent (Split-Path -Parent $assetRoot)) ('project\synology-agent-script-maintain\Synology-git-' + 'backend-SPEC.md')
$queueZh = 'git ' + [string]::new([char[]]@(0x6392, 0x968A))
if (Test-Path -LiteralPath $spec) { Need ((Read-Text $spec).Contains($queueZh)) 'SPEC section 3 does not mention the git queue' }
$suite = Join-Path $assetRoot 'tests\git-queue-sheet.tests.ps1'
Need (Test-Path -LiteralPath $suite) 'tests/git-queue-sheet.tests.ps1 is missing'
if (Test-Path -LiteralPath $suite) {
    $prev = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    try { $out = & powershell -NoProfile -ExecutionPolicy Bypass -File $suite 2>&1 | ForEach-Object { "$_" }; $code = $LASTEXITCODE } finally { $ErrorActionPreference = $prev }
    Need ($code -eq 0) "git-queue-sheet.tests failed: $((@($out) | Where-Object { $_ -match 'FAIL' }) -join ' / ')"
}
if ($fail) { exit 1 }
Write-Host 'PASS: git queue sheet and queue-hold/queue-release registered, documented and tested'
exit 0
