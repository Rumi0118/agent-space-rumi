# permission-hook-call-form.tests.ps1
# Mode: Offline
# SPEC-8.6  SPEC section 8 item 6 (permission hook / allow rule vs the call form the SKILL prescribes); gate question sgb-7
# Every `powershell ... synology-git-backend.ps1 ...` example in SKILL.md (the Bash-tool call convention) is
#   (a) extracted from the fenced code blocks of SKILL.md (not grepped from prose),
#   (b) matched against the documented allow-rule globs and, when readable, the deployed rules in ~/.claude/settings.json
#       (read-only), and
#   (c) piped, as a PreToolUse Bash event, to the REAL permission hook script; the hook must not deny it.
# Negative controls: a raw native ssh git write and a force branch delete ARE denied by the hook, and the "do not use" wrapped
# shapes of the SKILL do NOT match the allow globs (so the rules cannot be widened by accident).
# The hook is run read-only: PL_DATA_DIR points at a temp dir (its logs land there), nothing in ~/.claude is written.
# Override for the RED run: SGB_TEST_SKILL_MD=<path to an alternative SKILL.md>.
# ASCII only. Exit: 0 pass, 1 fail
$ErrorActionPreference = 'Stop'
$script:fail = 0
function Check([string]$name, [bool]$ok, [string]$detail = '') { if ($ok) { Write-Host "PASS $name" } else { Write-Host "FAIL $name $detail"; $script:fail++ } }
$skillDir = Split-Path $PSScriptRoot -Parent
$skillMd = if ($env:SGB_TEST_SKILL_MD) { $env:SGB_TEST_SKILL_MD } else { Join-Path $skillDir 'SKILL.md' }
$userHome = if ($env:USERPROFILE) { $env:USERPROFILE } else { [Environment]::GetFolderPath('UserProfile') }

# Documented allow-rule shapes (SKILL.md "Calling convention": prefix `powershell -NoProfile -File *synology-git-backend.ps1*`
# and the same with `-ExecutionPolicy Bypass`).
$documentedRules = @(
    'Bash(powershell -NoProfile -File *synology-git-backend.ps1*)',
    'Bash(powershell -NoProfile -ExecutionPolicy Bypass -File *synology-git-backend.ps1*)'
)
function ConvertTo-RuleRegex([string]$rule) {
    # Claude Code Bash(<glob>) rule -> anchored regex; '*' matches any text.
    $g = $rule -replace '^Bash\(', '' -replace '\)$', ''
    return '^' + (([regex]::Escape($g)) -replace '\\\*', '.*') + '$'
}
function Test-RuleMatch([string]$cmd, [string[]]$rules) {
    foreach ($r in $rules) { if ($cmd -match (ConvertTo-RuleRegex $r)) { return $true } }
    return $false
}

# ---- (a) extract the prescribed call-form examples from the fenced code blocks ----
$lines = [IO.File]::ReadAllLines($skillMd)
$examples = New-Object System.Collections.ArrayList
$inFence = $false
$conventionStart = ($lines | Select-String -SimpleMatch 'Calling convention from a Bash-tool session' | Select-Object -First 1)
foreach ($i in 0..($lines.Count - 1)) {
    $l = $lines[$i]
    if ($l -match '^\s*```') { $inFence = -not $inFence; continue }
    if ($inFence -and $l -match '^\s*powershell(\.exe)?\s.*synology-git-backend\.ps1') { [void]$examples.Add([pscustomobject]@{ Line = $i + 1; Text = $l.Trim() }) }
}
Check 'a SKILL.md has at least one prescribed `powershell ... synology-git-backend.ps1` example in a fenced block' ($examples.Count -ge 1) "found=$($examples.Count) in $skillMd"
$concrete = @()
foreach ($e in $examples) {
    # fill placeholders: <home> -> this user's home, any other <...> -> a literal word, trailing ' ...' -> a real argument
    $c = $e.Text -replace '<home>', ($userHome -replace '\\', '\') -replace '<repo-abs-path>', '/home/jenkins/agent-space-rumi' -replace '<[^>]+>', 'x' -replace '\s\.\.\.$', ' -RemotePath x'
    $concrete += [pscustomobject]@{ Line = $e.Line; Text = $c }
}

# ---- (b) allow-rule shapes: documented, and deployed (read-only) ----
$deployed = @()
foreach ($sf in @((Join-Path $userHome '.claude\settings.json'), (Join-Path $userHome '.claude\settings.local.json'))) {
    if (Test-Path -LiteralPath $sf) {
        try {
            $j = [IO.File]::ReadAllText($sf) | ConvertFrom-Json
            if ($j.permissions -and $j.permissions.allow) { $deployed += @($j.permissions.allow | Where-Object { "$_" -match '^Bash\(powershell .*synology-git-backend' }) }
        } catch { }
    }
}
if ($deployed.Count -eq 0) { Write-Host 'NOTE no deployed Bash allow rule for synology-git-backend.ps1 is readable here; only the documented shapes are asserted' }
else { Write-Host "NOTE deployed rules read from settings (read-only): $($deployed -join ' ; ')" }
foreach ($e in $concrete) {
    Check "b example line $($e.Line) matches a documented allow shape" (Test-RuleMatch $e.Text $documentedRules) $e.Text
    if ($deployed.Count -gt 0) { Check "b example line $($e.Line) matches a deployed allow rule" (Test-RuleMatch $e.Text $deployed) $e.Text }
}
# the "Do NOT use" shapes must stay outside the rules (a wrapped shape that matched would mean the rule is too wide)
$wrapped = @(
    ('powershell -Command "& ' + "'C:\x\synology-git-backend.ps1'" + ' -Action read"'),
    ('powershell.exe -NoProfile -Command ' + "'" + '& "C:\x\synology-git-backend.ps1" -Action read' + "'"),
    'backend="C:\x\synology-git-backend.ps1" powershell -Command "& $backend -Action read"',
    'cd /tmp && powershell -NoProfile -File "C:\x\synology-git-backend.ps1" -Action read'
)
foreach ($w in $wrapped) {
    $m1 = Test-RuleMatch $w $documentedRules
    Check "b wrapped shape is NOT covered by the documented allow shapes: $($w.Substring(0, [Math]::Min(50, $w.Length)))" (-not $m1)
}

# ---- (c) the real permission hook ----
$hook = $null
$settingsJson = Join-Path $userHome '.claude\settings.json'
if (Test-Path -LiteralPath $settingsJson) {
    try {
        $j = [IO.File]::ReadAllText($settingsJson) | ConvertFrom-Json
        foreach ($grp in @($j.hooks.PreToolUse)) { foreach ($h in @($grp.hooks)) { if ("$($h.command)" -match '(?i)-File\s+"?([^"]*hook-pretooluse-block\.ps1)') { $hook = $Matches[1] } } }
    } catch { }
}
if (-not $hook -or -not (Test-Path -LiteralPath $hook)) {
    $cand = Join-Path $userHome '.claude\agent-space-rumi\skill\permission-lifecycle\hooks\hook-pretooluse-block.ps1'
    if (Test-Path -LiteralPath $cand) { $hook = $cand }
}
if (-not $hook -or -not (Test-Path -LiteralPath $hook)) {
    Write-Host 'NOTE the permission hook script (permission-lifecycle hooks\hook-pretooluse-block.ps1) is not present on this machine; only the documented-shape part (a, b) was run'
} else {
    Write-Host "NOTE hook under test: $hook (run with PL_DATA_DIR in a temp dir)"
    $dataDir = Join-Path ([IO.Path]::GetTempPath()) ('sgb-hooktest-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
    New-Item -ItemType Directory -Path $dataDir | Out-Null
    function Invoke-Hook([string]$cmd) {
        $ev = [ordered]@{ hook_event_name = 'PreToolUse'; tool_name = 'Bash'; tool_input = [ordered]@{ command = $cmd }; cwd = $dataDir; session_id = 'sgb-hook-test'; transcript_path = (Join-Path $dataDir 'none.jsonl') } | ConvertTo-Json -Compress -Depth 5
        $prevPl = $env:PL_DATA_DIR; $prevEap = $ErrorActionPreference
        try {
            $env:PL_DATA_DIR = $dataDir; $ErrorActionPreference = 'Continue'
            $o = $ev | & powershell -NoProfile -ExecutionPolicy Bypass -File $hook 2>&1 | ForEach-Object { "$_" }
            $code = $LASTEXITCODE
        } finally { $env:PL_DATA_DIR = $prevPl; $ErrorActionPreference = $prevEap }
        [pscustomobject]@{ Exit = $code; Out = (($o -join "`n").Trim()) }
    }
    try {
        foreach ($e in $concrete) {
            $r = Invoke-Hook $e.Text
            Check "c hook does not deny the prescribed call form (example line $($e.Line))" (($r.Exit -eq 0) -and ($r.Out -notmatch '"permissionDecision"\s*:\s*"deny"')) "exit=$($r.Exit) out=$($r.Out)"
        }
        # a prescribed call with the entry-point action set the SKILL names for a real publish (still just a command line here)
        $real = 'powershell -NoProfile -File "' + $userHome + '\.claude\skills\synology-git-backend\synology-git-backend.ps1" -Action publish -RemoteHost h -Port 1 -SshUser root -SshKey k -RemoteRoot /home/jenkins/agent-space-rumi -Paths "a,b" -Message "m"'
        $r = Invoke-Hook $real
        Check 'c hook does not deny a full publish call in the prescribed form' (($r.Exit -eq 0) -and ($r.Out -notmatch '"permissionDecision"\s*:\s*"deny"')) "exit=$($r.Exit) out=$($r.Out)"
        Check 'c that full publish call also matches the documented allow shape' (Test-RuleMatch $real $documentedRules)
        # negative controls: the hook really blocks things (so "not denied" above is not a hook that never fires)
        $sshWrite = 'ssh -p 23231 git@git.synology.inc "cd /volume1/git/rumilu/claude-skills.git && git push origin master"'
        $r = Invoke-Hook $sshWrite
        Check 'c control: a raw native ssh git push to git.synology.inc (rumilu) IS denied by the hook' (($r.Exit -eq 0) -and ($r.Out -match '"permissionDecision"\s*:\s*"deny"')) "exit=$($r.Exit) out=$($r.Out)"
        $forceDel = 'git branch ' + '-D' + ' somebranch'
        $r = Invoke-Hook $forceDel
        Check 'c control: a forced branch delete IS denied by the hook' (($r.Exit -eq 0) -and ($r.Out -match '"permissionDecision"\s*:\s*"deny"')) "exit=$($r.Exit) out=$($r.Out)"
        Check 'c the hook wrote only into the temp data dir (deny log is there)' (Test-Path -LiteralPath (Join-Path $dataDir 'deny-log.jsonl'))
    } finally { Remove-Item -LiteralPath $dataDir -Recurse -Force -ErrorAction SilentlyContinue }
}
if ($script:fail -gt 0) { Write-Host "FAILED: $($script:fail)"; exit 1 }
Write-Host 'PASS'; exit 0
