# test-repo-freshness.ps1 -- O2/O3 verification harness for the repo-freshness hooks.
# Builds a throwaway bare "remote" + two clones, stages the three scenarios, runs the real
# hook scripts against them via $env:REPO_FRESHNESS_REPO, and prints stdout + exit code.

$ErrorActionPreference = 'Continue'
$HOOKS = '<USER-HOME>\.claude\hooks\repo-freshness'
$ROOT  = Join-Path $PSScriptRoot 'freshness-test'

if (Test-Path $ROOT) { Remove-Item $ROOT -Recurse -Force }
New-Item -ItemType Directory -Path $ROOT -Force | Out-Null

$remote = Join-Path $ROOT 'remote.git'
$local  = Join-Path $ROOT 'local'
$peer   = Join-Path $ROOT 'peer'

function Git-Q { param([string]$Dir, [string[]]$A) & git -C $Dir @A --quiet 2>$null | Out-Null }

# --- build remote + two clones -------------------------------------------------
& git init --bare $remote --quiet
& git clone $remote $local --quiet
& git -C $local config user.email t@t; & git -C $local config user.name t
'v1' | Set-Content (Join-Path $local 'a.txt')
& git -C $local add -A; & git -C $local commit -q -m 'c1'
& git -C $local push -q origin HEAD:refs/heads/master
& git -C $local branch --set-upstream-to=origin/master --quiet 2>$null | Out-Null

& git clone $remote $peer --quiet
& git -C $peer config user.email p@p; & git -C $peer config user.name p

function Run-Hook {
    param([string]$Label, [string]$Script)
    $env:REPO_FRESHNESS_REPO = $local
    $out = & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $HOOKS $Script)
    $code = $LASTEXITCODE
    Remove-Item Env:REPO_FRESHNESS_REPO -ErrorAction SilentlyContinue
    "=============================================================="
    "SCENARIO: $Label"
    "exit code : $code"
    if ($out) { "stdout    : $out" } else { "stdout    : <empty>" }
}

"##### O2 -- SessionStart hook #####"

# A. up to date
Run-Hook 'A. up-to-date (expect: silent, exit 0)' 'hook-session-start.ps1'

# B. behind: peer pushes, local untouched
'v2' | Set-Content (Join-Path $peer 'b.txt')
& git -C $peer add -A; & git -C $peer commit -q -m 'peer adds b.txt'
& git -C $peer push -q origin HEAD:refs/heads/master
Run-Hook 'B. behind by 1 (expect: reports pulled commits + file list)' 'hook-session-start.ps1'

# C. diverged: local commits AND peer pushes
'local-only' | Set-Content (Join-Path $local 'c.txt')
& git -C $local add -A; & git -C $local commit -q -m 'local c.txt'
'v3' | Set-Content (Join-Path $peer 'd.txt')
& git -C $peer add -A; & git -C $peer commit -q -m 'peer adds d.txt'
& git -C $peer push -q origin HEAD:refs/heads/master
Run-Hook 'C. diverged (expect: WARNING about stale files, exit 0)' 'hook-session-start.ps1'

"`n##### O3 -- UserPromptSubmit drift hook #####"

$env:CLAUDE_CODE_SESSION_ID = 'freshness-test'
$stateFile = Join-Path $HOOKS "state\head-freshness-test.txt"
if (Test-Path $stateFile) { Remove-Item $stateFile -Force }

# D. first run -- no prior state, must be silent
Run-Hook 'D. first run, no prior state (expect: silent)' 'hook-userpromptsubmit-drift.ps1'

# E. no drift -- HEAD unchanged since D
Run-Hook 'E. HEAD unchanged (expect: silent)' 'hook-userpromptsubmit-drift.ps1'

# F. drift -- local advances (simulating a peer session committing into the shared tree)
'drifted' | Set-Content (Join-Path $local 'e.txt')
& git -C $local add -A; & git -C $local commit -q -m 'peer session commits e.txt'
Run-Hook 'F. HEAD moved by 1 (expect: reports count + file list)' 'hook-userpromptsubmit-drift.ps1'

Remove-Item Env:CLAUDE_CODE_SESSION_ID -ErrorAction SilentlyContinue
if (Test-Path $stateFile) { Remove-Item $stateFile -Force }

"`n##### O3 (c) -- no network commands in drift hook #####"
$src = Get-Content (Join-Path $HOOKS 'hook-userpromptsubmit-drift.ps1') -Raw
$net = [regex]::Matches($src, '(?m)^\s*&?\s*git[^\r\n]*\b(fetch|pull|push|ls-remote|clone)\b')
if ($net.Count -eq 0) { "PASS: no fetch/pull/push/ls-remote/clone in executable lines" }
else { "FAIL: found $($net.Count) network git call(s):"; $net | ForEach-Object { "   " + $_.Value.Trim() } }
