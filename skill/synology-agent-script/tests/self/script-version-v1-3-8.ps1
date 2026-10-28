#requires -Version 5.1
    if ($note -notmatch '(?i)fetch[\s\S]*?(fail|closed)') {
        $failures += "note does not state that a failed fetch refuses the upload (fail-closed)"
    }
    if ($note -notmatch '(?i)(does not|not) lock') {
        $failures += "note does not state that the NAS is not locked between the check and the upload"
    }
    if ($note -notmatch '(?i)uncommitted') {
        $failures += "note does not state that uncommitted NAS working-tree changes are not seen"
    }
    if ($note -match '(?i)can never overwrite') {
        $failures += "note still claims a forced upload can never overwrite NAS-side changes"
    }
# Regression check: synology-agent-script.ps1's header version comment, its
# 'describe' action's JSON version field, and SKILL.md's frontmatter version all
# read the same version, at least v1.3.8, and SKILL.md's git-sync-* implementation note documents that
# git-sync-upload-ahead always passes -Force to the backend (with the reason
# and the ancestor check that replaces the baseline guard). Portable: resolves
# paths via $PSScriptRoot rather than a hardcoded machine path.
# Supersedes script-version-v1-3-7.ps1 (same per-version landing check, bumped).
$ErrorActionPreference = 'Stop'

$scriptPath = Join-Path $PSScriptRoot '..\..\script\synology-agent-script.ps1'
$skillPath  = Join-Path $PSScriptRoot '..\..\SKILL.md'
foreach ($p in @($scriptPath, $skillPath)) {
    if (-not (Test-Path -LiteralPath $p)) {
        Write-Host "[FAIL] 1 issue(s):"
        Write-Host "  - file missing: $p"
        exit 1
    }
}

$lines = Get-Content -LiteralPath $scriptPath
$skill = Get-Content -Raw -LiteralPath $skillPath
$failures = @()

$headV = [regex]::Match($lines[0], 'synology-agent-script\.ps1\s+v(\d+\.\d+\.\d+)')
if (-not $headV.Success -or [version]$headV.Groups[1].Value -lt [version]'1.3.8') {
    $failures += "header version comment (line 1) is not v1.3.8 or later -- got: $($lines[0])"
}

$describeVersionLine = $lines | Where-Object { $_ -match "version\s*=\s*'v[\d.]+'" } | Select-Object -First 1
if (-not $describeVersionLine) {
    $failures += "could not locate describe action's version = '...' line"
} elseif ($headV.Success -and $describeVersionLine -notmatch ("version\s*=\s*'v" + [regex]::Escape($headV.Groups[1].Value) + "'")) {
    $failures += "describe action's version field differs from the header version -- got: $describeVersionLine"
}

if (-not $headV.Success -or $skill -notmatch ('(?m)^version:\s*v' + [regex]::Escape($headV.Groups[1].Value) + '\s*$')) {
    $failures += "SKILL.md frontmatter version differs from the header version"
}

if ([IO.File]::ReadAllBytes($skillPath) | Where-Object { $_ -gt 127 } | Select-Object -First 1) {
    $failures += "non-ASCII byte found in SKILL.md"
}

$amNote = [regex]::Match($skill, '## archive-move implementation note(.*?)(\r?\n## )', 'Singleline')
if (-not $amNote.Success) {
    $failures += "could not locate 'archive-move implementation note' section"
} elseif ($amNote.Groups[1].Value -notmatch 'archiveShareRoot[\s\S]*?(backfill|missing)' -or $amNote.Groups[1].Value -notmatch '-DestShare') {
    $failures += "archive-move note does not document the config backfill of a missing archiveShareRoot"
}

$noteMatch = [regex]::Match($skill, '## git-sync-\* implementation note(.*?)(\r?\n## )', 'Singleline')
if (-not $noteMatch.Success) {
    $failures += "could not locate 'git-sync-* implementation note' section"
} else {
    $note = $noteMatch.Groups[1].Value
    if ($note -notmatch 'git-sync-upload-ahead[\s\S]*?always[\s\S]*?-Force') {
        $failures += "note does not state that git-sync-upload-ahead always passes -Force"
    }
    if ($note -notmatch '(?i)baseline') {
        $failures += "note does not mention the baseline guard as the reason"
    }
    if ($note -notmatch '(?i)ancestor') {
        $failures += "note does not mention the ancestor check that guards DIVERGED"
    }
    if ($note -notmatch '(?i)fetch[\s\S]*?(fail|closed)') {
        $failures += "note does not state that a failed fetch refuses the upload (fail-closed)"
    }
    if ($note -notmatch '(?i)(does not|not) lock') {
        $failures += "note does not state that the NAS is not locked between the check and the upload"
    }
    if ($note -notmatch '(?i)uncommitted') {
        $failures += "note does not state that uncommitted NAS working-tree changes are not seen"
    }
    if ($note -match '(?i)can never overwrite') {
        $failures += "note still claims a forced upload can never overwrite NAS-side changes"
    }
}

if ($failures.Count -gt 0) {
    Write-Host ("[FAIL] " + $failures.Count + " issue(s):")
    foreach ($f in $failures) { Write-Host ("  - " + $f) }
    exit 1
}
Write-Host "[PASS] script-version-v1.3.8"
exit 0
