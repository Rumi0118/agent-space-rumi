#requires -Version 5.1
# synology-git-backend v2.38.0: SKILL.md and README.md describe the delete-bundle action (43 contract actions),
# USER-PROMPT.md carries the verbatim item text, the header / describe / SgbQVersion versions and the SKILL.md frontmatter are 2.38.0,
# and the version-pinned test files no longer pin 2.37.0.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$bad = 0
function Read-Utf8([string]$rel) { return [IO.File]::ReadAllText((Join-Path $root $rel), [Text.Encoding]::UTF8) }
$skill  = Read-Utf8 'SKILL.md'
$readme = Read-Utf8 'README.md'
$prompt = Read-Utf8 'USER-PROMPT.md'
$be     = Read-Utf8 'synology-git-backend.ps1'
$queue  = Read-Utf8 'git-queue-sheet.ps1'

# SKILL.md: English text, frontmatter version, action count
if ($skill -notmatch '(?m)^version: v2\.38\.0\s*$') { Write-Output 'FAIL: SKILL.md frontmatter version is not v2.38.0'; $bad++ }
foreach ($needle in @('delete-bundle', '-BundleName', '-ConfirmDelete', 'CONFIRM_REQUIRED', 'NOT_FOUND', '43 contract actions')) {
    if (-not $skill.Contains($needle)) { Write-Output "FAIL: SKILL.md lacks '$needle'"; $bad++ }
}

# README.md: action, count and version (the count wording is built from code points: ge-qi-yue-dong-zuo)
$cnt = '43 ' + [string]::new([char[]]@(0x500B, 0x5951, 0x7D04, 0x52D5, 0x4F5C))
foreach ($needle in @('delete-bundle', $cnt, 'v2.38.0')) {
    if (-not $readme.Contains($needle)) { Write-Output "FAIL: README.md lacks '$needle'"; $bad++ }
}

# USER-PROMPT.md: the verbatim entry of this item
if (-not $prompt.Contains('nas-git-bundle-delete-action-20261126')) { Write-Output 'FAIL: USER-PROMPT.md lacks the verbatim entry of the delete-bundle item'; $bad++ }

# versions in the script, the describe block and the queue sheet
if (-not $be.StartsWith('# synology-git-backend.ps1  (v2.38.0)')) { Write-Output 'FAIL: backend header is not v2.38.0'; $bad++ }
if ($be -notmatch "version\s*=\s*'2\.38\.0'") { Write-Output 'FAIL: describe version is not 2.38.0'; $bad++ }
if ($queue -notmatch "SgbQVersion\s*=\s*'2\.38\.0'") { Write-Output 'FAIL: SgbQVersion is not 2.38.0'; $bad++ }

# the version-pinned tests moved to 2.38.0
foreach ($t in @('git-queue-sheet.tests.ps1', 'identity-config-init.tests.ps1', 'stash-actions.tests.ps1', 'sync-local-clone-record-note.tests.ps1')) {
    $txt = Read-Utf8 ('tests\' + $t)
    if ($txt.Contains('2.37.0') -or $txt -match '2\.37\.0|v2\\\.37') { Write-Output "FAIL: tests\$t still pins 2.37.0"; $bad++ }
    if ($txt -notmatch '2\.38\.0|2\\\.38') { Write-Output "FAIL: tests\$t does not pin 2.38.0"; $bad++ }
}

if ($bad) { exit 1 }
Write-Output 'OK delete-bundle documented, versions 2.38.0'
exit 0
