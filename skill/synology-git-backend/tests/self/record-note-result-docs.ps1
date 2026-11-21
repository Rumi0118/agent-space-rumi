# record-note-result-docs.ps1 -- the SPEC, SKILL.md and README.md of synology-git-backend describe record-note -Result FAIL:<CODE> (v2.36.0).
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$repo = Split-Path -Parent (Split-Path -Parent $root)
$files = @(
    (Join-Path $root 'SKILL.md'),
    (Join-Path $root 'README.md'),
    (Join-Path $repo 'project/synology-agent-script-maintain/Synology-git-backend-SPEC.md')
)
$bad = 0
foreach ($f in $files) {
    if (-not (Test-Path -LiteralPath $f)) { Write-Output "FAIL: missing $f"; $bad++; continue }
    $t = [IO.File]::ReadAllText($f, [Text.Encoding]::UTF8)
    foreach ($needle in @('record-note', '-Result', 'FAIL:')) {
        if (-not $t.Contains($needle)) { Write-Output "FAIL: $f lacks '$needle'"; $bad++ }
    }
    if ($t -notmatch 'record-note[^\r\n]*-Result|-Result[^\r\n]*FAIL:') { Write-Output "FAIL: $f does not describe record-note -Result on one line"; $bad++ }
}
if ($bad) { exit 1 }
Write-Output 'OK record-note -Result documented in SPEC, SKILL.md, README.md'
exit 0
