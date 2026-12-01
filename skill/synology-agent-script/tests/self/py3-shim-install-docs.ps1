#requires -Version 5.1
# synology-agent-script v1.15.0: SKILL.md and README.md describe the py3-shim-install action (with -ShimDir and -AddToBashrc),
# USER-PROMPT.md carries the user's request, the SKILL.md frontmatter version and the describe version are v1.15.0.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$bad = 0
$skill = [IO.File]::ReadAllText((Join-Path $root 'SKILL.md'), [Text.Encoding]::UTF8)
$readme = [IO.File]::ReadAllText((Join-Path $root 'README.md'), [Text.Encoding]::UTF8)
$prompt = [IO.File]::ReadAllText((Join-Path $root 'USER-PROMPT.md'), [Text.Encoding]::UTF8)
$script = [IO.File]::ReadAllText((Join-Path $root 'script\synology-agent-script.ps1'), [Text.Encoding]::UTF8)
foreach ($pair in @(@('SKILL.md', $skill), @('README.md', $readme))) {
    foreach ($needle in @('py3-shim-install', '-ShimDir', '-AddToBashrc')) {
        if (-not $pair[1].Contains($needle)) { Write-Output "FAIL: $($pair[0]) lacks '$needle'"; $bad++ }
    }
}
if (-not $prompt.Contains('todo-gitbash-python3-shim-pythonhome-20261102')) { Write-Output 'FAIL: USER-PROMPT.md lacks the verbatim entry of the python3 shim item'; $bad++ }
if ($skill -notmatch '(?m)^version: v1\.15\.0\s*$') { Write-Output 'FAIL: SKILL.md frontmatter version is not v1.15.0'; $bad++ }
if ($script -notmatch "version = 'v1\.15\.0'") { Write-Output 'FAIL: describe version is not v1.15.0'; $bad++ }
if ($bad) { exit 1 }
Write-Output 'OK py3-shim-install documented, versions v1.15.0'
exit 0
