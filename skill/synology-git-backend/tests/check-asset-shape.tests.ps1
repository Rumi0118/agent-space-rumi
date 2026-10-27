# check-asset-shape.tests.ps1
# Mode: Offline
# SPEC-8.8  asset file-shape and result consistency
# Verify asset conforms to asset-set v0.9+ functional-kind shape.
# NOTE: no CJK literals in this script (PS 5.1 CP950 parse hazard).
#
# Exit code:
#   0  shape correct
#   1  any assertion failed

$ErrorActionPreference = 'Stop'
$root = Join-Path $PSScriptRoot '..'
$failures = @()

# Present files
$mustExist = @('README.md','USER-PROMPT.md','SKILL.md')
foreach ($f in $mustExist) {
    $p = Join-Path $root $f
    if (-not (Test-Path -LiteralPath $p)) {
        $failures += "missing: $f"
    }
}

# Absent files (legacy asset-verify / asset-governance shape; KNOWLEDGE.md retired
# asset-set v0.8.0+ -- caveats go to the personal LLM wiki via /wiki-save instead)
$mustNotExist = @('CHANGELOG.md','CHECKLIST.md','PURPOSE.md','KNOWLEDGE.md')
foreach ($f in $mustNotExist) {
    $p = Join-Path $root $f
    if (Test-Path -LiteralPath $p) {
        $failures += "should be removed: $f"
    }
}

# README.md flat bullets: no `## ` sub-section heading in body
$readmePath = Join-Path $root 'README.md'
if (Test-Path -LiteralPath $readmePath) {
    $body = Get-Content -LiteralPath $readmePath -Raw -Encoding UTF8
    if ($body -match '(?m)^## ') {
        $failures += "README.md contains '## ' sub-section headings (asset-set v0.6+ requires flat bullet list)"
    }
    $bulletCount = ([regex]::Matches($body, '(?m)^- .+$')).Count
    if ($bulletCount -lt 5) {
        $failures += "README.md has $bulletCount bullets, expected >= 5 goal bullets"
    }
}

# USER-PROMPT.md must contain historical anchor markers (version strings and dates from prior lifecycle)
$upPath = Join-Path $root 'USER-PROMPT.md'
if (Test-Path -LiteralPath $upPath) {
    $up = Get-Content -LiteralPath $upPath -Raw -Encoding UTF8
    $hasVersionMarker = ($up -match 'v[12]\.[0-9]+\.[0-9]+')
    $hasDateMarker    = ($up -match '2026-0[678]-[0-9]{2}')
    if (-not ($hasVersionMarker -and $hasDateMarker)) {
        $failures += "USER-PROMPT.md missing historical anchor (need both a vX.Y.Z version string and a 2026-06/07/08 date)"
    }
}

# SKILL.md must have Loading / Completion sections; body English-only (no CJK)
$skPath = Join-Path $root 'SKILL.md'
if (Test-Path -LiteralPath $skPath) {
    $sk = Get-Content -LiteralPath $skPath -Raw -Encoding UTF8
    foreach ($section in @('## Loading','## Completion')) {
        if ($sk -notmatch [regex]::Escape($section)) {
            $failures += "SKILL.md missing section: $section"
        }
    }
    # Strip YAML frontmatter before scanning for CJK
    $skBody = $sk -replace '(?s)^---.*?---\s*',''
    if ($skBody -match '\p{IsCJKUnifiedIdeographs}') {
        $failures += "SKILL.md body contains CJK characters (asset-set v0.9+ requires English body)"
    }
}

if ($failures.Count -gt 0) {
    Write-Host ("[FAIL] " + $failures.Count + " issue(s):")
    foreach ($f in $failures) { Write-Host ("  - " + $f) }
    exit 1
}
Write-Host "[PASS] asset shape conforms to asset-set v0.9+"
exit 0
