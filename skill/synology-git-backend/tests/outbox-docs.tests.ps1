# outbox-docs.tests.ps1 -- the outbox actions are documented.
# Mode: Offline
# SPEC-8.6  concurrent operations (SPEC section 11): outbox-submit / outbox-drain are in SKILL.md, README.md and describe capabilities.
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
Check 'D1 SKILL.md describes both outbox actions' ($sk.Contains('outbox-submit') -and $sk.Contains('outbox-drain') -and $sk.Contains('FAIL:CONFLICT'))
Check 'D2 README.md lists both outbox actions' ($rd.Contains('outbox-submit') -and $rd.Contains('outbox-drain'))
Check 'D3 describe capabilities list both outbox actions' ($be -match "capabilities\s*=\s*@\([^)]*'outbox-submit'[^)]*'outbox-drain'")
Check 'D4 SKILL.md and README.md describe the lock-holder-drains rule and v2.42.0' ($sk -match 'lock holder' -and $sk -match 'v2\.42\.0' -and $rd -match 'lock holder' -and $rd -match 'v2\.42\.0')
Check 'D5 backend header and describe carry 2.42.0 and the rule' ($be.StartsWith('# synology-git-backend.ps1  (v2.42.0)') -and $be -match "version\s*=\s*'2\.42\.0'" -and $qs -match "SgbQVersion\s*=\s*'2\.42\.0'" -and $be -match 'lock holder')
Check 'D6 SKILL.md and README.md describe the lock-holder heartbeat and LOCK_LOST (ob-4, ob-5)' ($sk.Contains('LOCK_LOST') -and $sk -match 'heartbeat' -and $sk -match '600 s' -and $rd.Contains('LOCK_LOST') -and $rd -match 'heartbeat' -and $be.Contains('LOCK_LOST'))
$up = ReadUtf8 (Join-Path $assetDir 'USER-PROMPT.md')
Check 'D7 USER-PROMPT.md v2.42.0 section carries every verbatim ruling of the heartbeat run' ($up -match '(?s)v2\.42\.0\)(.*)$' -and $Matches[1].Contains([string][char]0x88DC + [string][char]0x6210 + [string][char]0x660E + [string][char]0x6587) -and $Matches[1].Contains('/simply-check') -and $Matches[1].Contains('ob-5 '))
if ($fails -gt 0) { Write-Output "FAIL: $fails check(s) failed"; exit 1 }
Write-Output 'OUTBOX-DOCS-TESTS: all ok'
exit 0
