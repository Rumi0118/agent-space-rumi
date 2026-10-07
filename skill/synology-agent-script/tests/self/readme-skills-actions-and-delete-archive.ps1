#requires -Version 5.1
# README bullet coverage (synology-agent-script README #1, #3): the skills-*
# actions (drift/sync-folder/add/delete/init/show-config) remain wired in the
# script, and skills-delete still performs the archive flow -- remote tar.gz to
# 08-archive/skill/, then the backend's write + remove-commit actions. Static
# inspection only (no network, no side effects). Portable via $PSScriptRoot.
$ErrorActionPreference = 'Stop'

$scriptPath = Join-Path $PSScriptRoot '..\..\script\synology-agent-script.ps1'
$src = Get-Content -Raw -LiteralPath $scriptPath
$failures = @()

foreach ($a in @('skills-drift','skills-sync-folder','skills-add','skills-delete','skills-init','skills-show-config')) {
    if ($src -notmatch ("(?m)^\s*'" + [regex]::Escape($a) + "'\s*\{")) {
        $failures += "dispatch entry missing for $a"
    }
}

$m = [regex]::Match($src, '(?s)function Do-SkillsDelete\s*\{(.*?)\r?\nfunction Do-SkillsInit')
if (-not $m.Success) {
    $failures += "could not locate Do-SkillsDelete body"
} else {
    $body = $m.Groups[1].Value
    if ($body -notmatch '08-archive/skill/') { $failures += "skills-delete no longer targets 08-archive/skill/" }
    if ($body -notmatch '\.tar\.gz')          { $failures += "skills-delete no longer builds a tar.gz archive" }
    if ($body -notmatch "Action\s*=\s*'write'")         { $failures += "skills-delete no longer calls the backend write action" }
    if ($body -notmatch "Action\s*=\s*'remove-commit'") { $failures += "skills-delete no longer calls the backend remove-commit action" }
    $iw = $body.IndexOf("Action = 'write'")
    $ir = $body.IndexOf("Action = 'remove-commit'")
    if ($iw -ge 0 -and $ir -ge 0 -and $iw -gt $ir) {
        $failures += "skills-delete must archive (write) before removing (remove-commit)"
    }
}

if ($failures.Count -gt 0) {
    Write-Host ("[FAIL] " + $failures.Count + " issue(s):")
    foreach ($f in $failures) { Write-Host ("  - " + $f) }
    exit 1
}
Write-Host "[PASS] readme-skills-actions-and-delete-archive"
exit 0
