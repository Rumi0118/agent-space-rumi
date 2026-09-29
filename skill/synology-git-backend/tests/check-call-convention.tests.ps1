# check-call-convention.tests.ps1
# Assert MEMORY reference-synology-git-backend-tool.md includes call-convention section.
#
# Exit: 0 pass, 1 fail

$ErrorActionPreference = 'Stop'
$root = Join-Path $PSScriptRoot '..'
$failures = @()

$memPath = 'C:\Users\Synology\.claude\projects\C--AI-cowork\memory\reference_synology_git_backend_tool.md'
if (-not (Test-Path -LiteralPath $memPath)) {
    $failures += "MEMORY file missing: $memPath"
} else {
    $mem = Get-Content -LiteralPath $memPath -Raw -Encoding UTF8
    # Section header candidate patterns (English or CJK title)
    $hasSection = ($mem -match '(?m)^## .*(?:call.?convention|invocation|Call Convention)') `
        -or ($mem -match '(?m)^## .*\p{IsCJKUnifiedIdeographs}.*') # any CJK-titled section - refined below
    # Better: assert the canonical variable name and rule are in the file
    $hasBackendVar = ($mem -match '\$backend\s*=')
    $hasWarnings = ($mem -match '\$sgb') -and ($mem -match '\$tool') -and ($mem -match '\$be')
    if (-not $hasBackendVar) {
        $failures += "MEMORY missing canonical `$backend = '...' variable example"
    }
    if (-not $hasWarnings) {
        $failures += "MEMORY missing warning about drift variants (`$sgb`, `$tool`, `$be`)"
    }
}

# variable-wrap-single-name caveat now lives in the personal LLM wiki (asset-set v0.8.0+
# retired KNOWLEDGE.md); no local file to cross-check against any more.


if ($failures.Count -gt 0) {
    Write-Host ("[FAIL] " + $failures.Count + " issue(s):")
    foreach ($f in $failures) { Write-Host ("  - " + $f) }
    exit 1
}
Write-Host "[PASS] call convention documented in MEMORY"
exit 0
