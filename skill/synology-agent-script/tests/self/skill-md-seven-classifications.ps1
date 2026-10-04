#requires -Version 5.1
# Regression check: SKILL.md's "git-sync-* implementation note" documents all
# seven git-sync-status classifications (including NAS_UNREACHABLE with its
# precedence note), the frontmatter version reads v1.3.1, and the file still
# opens with ## Loading and ends with ## Completion. Portable: resolves the
# SKILL.md path via $PSScriptRoot rather than a hardcoded machine path.
$ErrorActionPreference = 'Stop'

$skillPath = Join-Path $PSScriptRoot '..\..\SKILL.md'
if (-not (Test-Path -LiteralPath $skillPath)) {
    Write-Host "[FAIL] 1 issue(s):"
    Write-Host "  - SKILL.md missing: $skillPath"
    exit 1
}

$text = Get-Content -Raw -LiteralPath $skillPath
$failures = @()

if ($text -notmatch 'version:\s*v1\.3\.1') {
    $failures += "frontmatter version is not v1.3.1"
}

$noteMatch = [regex]::Match($text, '## git-sync-\* implementation note(.*?)(\r?\n## )', 'Singleline')
if (-not $noteMatch.Success) {
    $failures += "could not locate 'git-sync-* implementation note' section"
} else {
    $note = $noteMatch.Groups[1].Value
    foreach ($cls in @('OK', 'LOCAL_AHEAD', 'LOCAL_BEHIND', 'DIVERGED', 'DIRTY', 'NO_LOCAL_CLONE', 'NAS_UNREACHABLE')) {
        if ($note -notmatch [regex]::Escape($cls)) {
            $failures += "git-sync-* implementation note missing classification: $cls"
        }
    }
    if ($note -notmatch 'NAS_UNREACHABLE' -or $note -notmatch '(?i)DIRTY') {
        $failures += "git-sync-* implementation note missing a precedence note for NAS_UNREACHABLE relative to DIRTY"
    }
}

if ($text -notmatch '## Loading') {
    $failures += "missing ## Loading section"
}
if ($text -notmatch '## Completion') {
    $failures += "missing ## Completion section"
}

if ($text -match '[^\x00-\x7F]') {
    $failures += "non-ASCII byte found in SKILL.md (CJK or other non-ASCII character introduced)"
}

if ($text -match 'C:\\\\Users\\\\[A-Za-z0-9_]+\\\\') {
    $failures += "hardcoded absolute machine path found in SKILL.md"
}

if ($failures.Count -gt 0) {
    Write-Host ("[FAIL] " + $failures.Count + " issue(s):")
    foreach ($f in $failures) { Write-Host ("  - " + $f) }
    exit 1
}
Write-Host "[PASS] skill-md-seven-classifications"
exit 0
