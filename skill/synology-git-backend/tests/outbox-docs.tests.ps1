# outbox-docs.tests.ps1 -- the outbox actions are documented and the version is 2.40.0 everywhere it is stated.
# Mode: Offline
# SPEC-8.6  concurrent operations (SPEC section 11): outbox-submit / outbox-drain are in the section 4 action table, SKILL.md and README.md.
# ASCII only. PS 5.1 compatible.
$ErrorActionPreference = 'Stop'
$assetDir = Split-Path $PSScriptRoot -Parent
$fails = 0
function Check([string]$name, [bool]$ok, [string]$detail = '') {
    if ($ok) { Write-Output "  ok   $name" } else { Write-Output "  FAIL $name $detail"; $script:fails++ }
}
function ReadUtf8([string]$p) { return [IO.File]::ReadAllText($p, [Text.Encoding]::UTF8) }
$be = ReadUtf8 (Join-Path $assetDir 'synology-git-backend.ps1')
$qs = ReadUtf8 (Join-Path $assetDir 'git-queue-sheet.ps1')
$sk = ReadUtf8 (Join-Path $assetDir 'SKILL.md')
$rd = ReadUtf8 (Join-Path $assetDir 'README.md')
Check 'V1 backend header is v2.40.0' ($be.StartsWith('# synology-git-backend.ps1  (v2.40.0)'))
Check 'V2 describe version is 2.40.0' ($be -match "version\s*=\s*'2\.40\.0'")
Check 'V3 SgbQVersion is 2.40.0' ($qs -match "SgbQVersion\s*=\s*'2\.40\.0'")
Check 'V4 SKILL.md frontmatter is v2.40.0' ($sk -match '(?m)^version: v2\.40\.0\s*$')
Check 'V5 README.md carries v2.40.0' ($rd.Contains('v2.40.0'))
Check 'D1 SKILL.md describes both outbox actions' ($sk.Contains('outbox-submit') -and $sk.Contains('outbox-drain') -and $sk.Contains('FAIL:CONFLICT'))
Check 'D2 README.md lists both outbox actions' ($rd.Contains('outbox-submit') -and $rd.Contains('outbox-drain'))
Check 'D3 describe capabilities list both outbox actions' ($be -match "capabilities\s*=\s*@\([^)]*'outbox-submit'[^)]*'outbox-drain'")
$spec = Join-Path $assetDir '..\..\project\synology-agent-script-maintain\Synology-git-backend-SPEC.md'
if (-not (Test-Path -LiteralPath $spec)) { $spec = Join-Path $env:USERPROFILE '.claude\agent-space-rumi\project\synology-agent-script-maintain\Synology-git-backend-SPEC.md' }
$sp = ReadUtf8 $spec
Check 'S1 SPEC section 4 action table has a row naming outbox-submit and outbox-drain' ($sp -match '(?m)^\|[^\r\n]*outbox-submit[^\r\n]*outbox-drain[^\r\n]*\|\s*$')
if ($fails -gt 0) { Write-Output "FAIL: $fails check(s) failed"; exit 1 }
Write-Output 'OUTBOX-DOCS-TESTS: all ok'
exit 0
