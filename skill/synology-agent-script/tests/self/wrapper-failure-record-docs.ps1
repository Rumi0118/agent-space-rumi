#requires -Version 5.1
# synology-agent-script v1.10.0: SKILL.md and README.md say that git-sync-upload-ahead failures (and manual handling after a wrapper
# failure) are recorded with record-note -Result FAIL:<CODE>, a failed attempt never only NOTE; the describe version and the
# SKILL.md frontmatter version are v1.10.0.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$bad = 0
$skill = [IO.File]::ReadAllText((Join-Path $root 'SKILL.md'), [Text.Encoding]::UTF8)
$readme = [IO.File]::ReadAllText((Join-Path $root 'README.md'), [Text.Encoding]::UTF8)
$script = [IO.File]::ReadAllText((Join-Path $root 'script\synology-agent-script.ps1'), [Text.Encoding]::UTF8)
foreach ($pair in @(@('SKILL.md', $skill), @('README.md', $readme))) {
    foreach ($needle in @('record-note', '-Result', 'FAIL:')) {
        if (-not $pair[1].Contains($needle)) { Write-Output "FAIL: $($pair[0]) lacks '$needle'"; $bad++ }
    }
}
if ($skill -notmatch 'Manual handling after a wrapper failure[\s\S]{0,400}record-note[\s\S]{0,300}never only\s+`NOTE`') { Write-Output 'FAIL: SKILL.md lacks the manual-handling rule (failed attempt never only NOTE)'; $bad++ }
if ($skill -notmatch '(?m)^version: v1\.1[01]\.\d+\s*$') { Write-Output 'FAIL: SKILL.md frontmatter version is not v1.10.0 or v1.11.0'; $bad++ }
if ($script -notmatch "version = 'v1\.1[01]\.\d+'") { Write-Output 'FAIL: describe version is not v1.10.0 or v1.11.0'; $bad++ }
if ($bad) { exit 1 }
Write-Output 'OK wrapper failure recording documented, versions v1.10.0 or later'
exit 0
