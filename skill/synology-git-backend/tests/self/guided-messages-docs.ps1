#requires -Version 5.1
# synology-git-backend v2.39.0: caller-error messages carry an example and a next step (no new blocking).
# This check pins: the header / describe / SgbQVersion / SKILL.md frontmatter versions are 2.39.0, the action count stays 43,
# SKILL.md and README.md explain the guided-message rule and name tests\guided-messages.tests.ps1,
# the backend source carries the helper and the examples, and the version-pinned tests moved to 2.39.0.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$bad = 0
function Read-Utf8([string]$rel) { return [IO.File]::ReadAllText((Join-Path $root $rel), [Text.Encoding]::UTF8) }
$skill  = Read-Utf8 'SKILL.md'
$readme = Read-Utf8 'README.md'
$be     = Read-Utf8 'synology-git-backend.ps1'
$queue  = Read-Utf8 'git-queue-sheet.ps1'

# versions
if ($skill -notmatch '(?m)^version: v2\.41\.0\s*$') { Write-Output 'FAIL: SKILL.md frontmatter version is not v2.41.0'; $bad++ }
if (-not $be.StartsWith('# synology-git-backend.ps1  (v2.41.0)')) { Write-Output 'FAIL: backend header is not v2.41.0'; $bad++ }
if ($be -notmatch "version\s*=\s*'2\.41\.0'") { Write-Output 'FAIL: describe version is not 2.41.0'; $bad++ }
if ($queue -notmatch "SgbQVersion\s*=\s*'2\.41\.0'") { Write-Output 'FAIL: SgbQVersion is not 2.41.0'; $bad++ }
if (-not $readme.Contains('v2.41.0')) { Write-Output 'FAIL: README.md lacks v2.41.0'; $bad++ }

# docs explain the rule and name the test
foreach ($needle in @('unexpanded shell variable', 'Example:', 'guided-messages.tests.ps1', '45 contract actions')) {
    if (-not $skill.Contains($needle)) { Write-Output "FAIL: SKILL.md lacks '$needle'"; $bad++ }
}
foreach ($needle in @('guided-messages.tests.ps1', 'unexpanded shell variable', 'Example:')) {
    if (-not $readme.Contains($needle)) { Write-Output "FAIL: README.md lacks '$needle'"; $bad++ }
}

# backend source: helper, three call sites, examples, safe_next_action text
if (-not $be.Contains('function Get-LocalFileNotFoundMessage')) { Write-Output 'FAIL: backend lacks Get-LocalFileNotFoundMessage'; $bad++ }
$sites = ([regex]::Matches($be, [regex]::Escape('throw (Get-LocalFileNotFoundMessage $LocalFile)'))).Count
if ($sites -ne 3) { Write-Output "FAIL: expected 3 call sites of Get-LocalFileNotFoundMessage, found $sites"; $bad++ }
foreach ($needle in @('-LocalRepo is required', '-Commit is required', 'Example: -BranchName master@')) {
    if (-not $be.Contains($needle)) { Write-Output "FAIL: backend lacks '$needle'"; $bad++ }
}

# the version-pinned tests moved to 2.39.0
foreach ($t in @('git-queue-sheet.tests.ps1', 'identity-config-init.tests.ps1', 'stash-actions.tests.ps1', 'sync-local-clone-record-note.tests.ps1', 'delete-bundle.tests.ps1')) {
    $txt = Read-Utf8 ('tests\' + $t)
    if ($txt -match '2\.38\.0|2\\\.38|v2\\\.38') { Write-Output "FAIL: tests\$t still pins 2.38.0"; $bad++ }
    if ($txt -notmatch '2\.41\.0|2\\\.41') { Write-Output "FAIL: tests\$t does not pin 2.41.0"; $bad++ }
}

if ($bad) { exit 1 }
Write-Output 'OK guided messages documented, versions 2.39.0'
exit 0
