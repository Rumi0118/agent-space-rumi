# Self-test: README.md and SKILL.md must not point at the retired
# "other deployment copies" item or say the old copies must be replaced.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$slug = 'todo-backend-v2130-other-' + 'deployment-copies-sync-20261007'
$phrase = 'must be replaced by a ' + 'deployment'
$bad = 0
foreach ($n in 'README.md','SKILL.md') {
    $t = [IO.File]::ReadAllText((Join-Path $root $n))
    if ($t.Contains($slug)) { Write-Output "FAIL: $n still points at $slug"; $bad++ }
    if ($t.Contains($phrase)) { Write-Output "FAIL: $n still says: $phrase"; $bad++ }
}
if ($bad -gt 0) { exit 1 }
Write-Output 'PASS: README.md and SKILL.md carry no stale deployment-copy pointer'
exit 0
