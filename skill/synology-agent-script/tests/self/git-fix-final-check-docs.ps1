#requires -Version 5.1
# synology-agent-script v1.15.0: SKILL.md and README.md describe the git-fix-final-check action (with -Repos, -CloneRoot, -RemoteBase),
# USER-PROMPT.md carries the verbatim item text, the SKILL.md frontmatter version and the describe version are v1.15.0.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$bad = 0
$skill = [IO.File]::ReadAllText((Join-Path $root 'SKILL.md'), [Text.Encoding]::UTF8)
$readme = [IO.File]::ReadAllText((Join-Path $root 'README.md'), [Text.Encoding]::UTF8)
$prompt = [IO.File]::ReadAllText((Join-Path $root 'USER-PROMPT.md'), [Text.Encoding]::UTF8)
$script = [IO.File]::ReadAllText((Join-Path $root 'script\synology-agent-script.ps1'), [Text.Encoding]::UTF8)
foreach ($pair in @(@('SKILL.md', $skill), @('README.md', $readme))) {
    foreach ($needle in @('git-fix-final-check', '-Repos', '-CloneRoot', '-RemoteBase')) {
        if (-not $pair[1].Contains($needle)) { Write-Output "FAIL: $($pair[0]) lacks '$needle'"; $bad++ }
    }
}
if (-not $prompt.Contains('todo-gitfix-final-check-four-repo-summary-action-20261110')) { Write-Output 'FAIL: USER-PROMPT.md lacks the verbatim entry of the git-fix-final-check item'; $bad++ }
# one sentence of the item text, built from code points: "git-fix " + U+5B8C U+6210 U+524D
$cjk = [string]::new([char[]]@(0x5B8C, 0x6210, 0x524D))
if (-not $prompt.Contains('git-fix ' + $cjk)) { Write-Output 'FAIL: USER-PROMPT.md lacks the item title text'; $bad++ }
if ($skill -notmatch '(?m)^version: v1\.15\.0\s*$') { Write-Output 'FAIL: SKILL.md frontmatter version is not v1.15.0'; $bad++ }
if ($script -notmatch "version = 'v1\.15\.0'") { Write-Output 'FAIL: describe version is not v1.15.0'; $bad++ }
if ($bad) { exit 1 }
Write-Output 'OK git-fix-final-check documented, versions v1.15.0'
exit 0
