# v1.24.0: auto-allow of uncheckable-structure commands. Unit tests on the decision
# library and end-to-end tests on the PreToolUse hook (allow / no-allow / logging).
. "$PSScriptRoot\_common.ps1"
. "$script:SkillDir\script\lib-analysis.ps1"
. "$script:SkillDir\script\lib-autoallow.ps1"

$rules = @('Bash(ls *)', 'Bash(echo *)', 'Bash(git status:*)', 'Bash(cygpath *)', 'Bash(wc *)', 'Bash(date)')
$deny  = @('Bash(curl *)')
function Dec([string]$c) { (Get-AutoAllowDecision -Cmd $c -AllowRules $rules -DenyRules $deny).allow }

# --- unit: allowed ---
$ok = @(
    'echo $(date)',
    'echo `date`',
    'S=$(cygpath C:/x); ls $S',
    'for n in 1 2 3; do echo $n; done',
    'while true; do ls /tmp; done',
    'ls "$(echo /tmp)" | wc -l',
    'echo "x $(echo y)" && ls $HOME',
    'git status $(echo -s)',
    'echo $(ls $(echo /tmp))',
    'echo $((1 + 2)) $(date)',
    'ls /tmp 2>&1 $(date)',
    'ls $x > /dev/null',
    'FOO=1 ls $x'
)
foreach ($c in $ok) { Assert-True (Dec $c) "allow: $c" }

# --- unit: not allowed ---
$no = @(
    'echo $(curl http://x)',                    # nested command not covered (and deny rule)
    'echo $(whoami)',                           # nested command has no rule
    '$cmd args',                                # dynamic command name
    '${cmd} args',
    'ls; $(echo rm) x',
    'eval "ls $x"',
    'source ./x.sh',
    '. ./x.sh',
    'exec ls $x',
    'bash -c "ls $x"',
    'sh -c ''ls''',
    'powershell -NoProfile -Command "ls $x"',
    'for n in 1 2; do rm $n; done',             # body command not covered
    'ls $(echo a) | xargs rm',                  # piped command not covered
    'echo <(whoami)',                           # process substitution, not covered
    'echo $(rm -rf /tmp/x)',                    # hard-deny-like
    'echo "$(git reset --hard)"',
    'ls $x > out.txt',                          # file redirect
    'echo $(date) >> log.txt',
    'PATH=/evil ls $x',
    'ls $(echo a',                              # unbalanced
    'cat <<EOF' + "`n" + '$(date)' + "`n" + 'EOF',  # heredoc is not judged
    'curl http://x $(date)',                    # deny rule
    'echo -Force $(date)'                       # -Force text
)
foreach ($c in $no) { Assert-True (-not (Dec $c)) "no-allow: $c" }

# --- end to end through the hook ---
$hook = Join-Path $script:SkillDir 'hooks\hook-pretooluse-block.ps1'
$tmp = New-TempDir
$old = @{ d = $env:PL_DATA_DIR; u = $env:PL_USER_SETTINGS; p = $env:PL_PROJECT_SETTINGS }
try {
    $env:PL_DATA_DIR = Join-Path $tmp 'data'
    New-Item -ItemType Directory -Force $env:PL_DATA_DIR | Out-Null
    $env:PL_USER_SETTINGS = Join-Path $tmp 'settings.json'
    $env:PL_PROJECT_SETTINGS = Join-Path $tmp 'none.json'
    $obj = [ordered]@{ permissions = [ordered]@{ allow = @($rules); deny = @($deny) } }
    Write-Fixture -Path $env:PL_USER_SETTINGS -Text ($obj | ConvertTo-Json -Depth 5)

    function Invoke-Hook([string]$Cmd, [string]$Tool = 'Bash') {
        $p = [ordered]@{ tool_name = $Tool; tool_input = @{ command = $Cmd }; cwd = $tmp } | ConvertTo-Json -Compress -Depth 5
        $out = $p | powershell -NoProfile -ExecutionPolicy Bypass -File $hook
        return ($out | Out-String)
    }

    $r1 = Invoke-Hook 'echo $(date)'
    Assert-True ($r1 -match '"permissionDecision":"allow"') 'hook: covered $(...) command -> allow'
    $r2 = Invoke-Hook 'echo $(whoami)'
    Assert-True (-not ($r2 -match 'permissionDecision')) 'hook: uncovered $(...) command -> no decision (prompt)'
    $r3 = Invoke-Hook 'rm -rf /tmp/x $(date)'
    Assert-True ($r3 -match '"permissionDecision":"deny"') 'hook: hard-deny unchanged'
    $r4 = Invoke-Hook 'ls /tmp'
    Assert-True (-not ($r4 -match 'permissionDecision')) 'hook: checkable command -> hook stays silent'
    $r5 = Invoke-Hook 'echo $(date)' 'PowerShell'
    Assert-True (-not ($r5 -match 'permissionDecision')) 'hook: PowerShell tool is never auto-allowed'

    $aa = Join-Path $env:PL_DATA_DIR 'autoallow-log.jsonl'
    $lines = @(Get-Content $aa -ErrorAction SilentlyContinue)
    Assert-True ($lines.Count -eq 1) 'autoallow-log has exactly one entry per allow'
    Assert-True ($lines.Count -ge 1 -and ($lines[0] | ConvertFrom-Json).cmd -eq 'echo $(date)') 'autoallow-log entry records the command'
    $ex = @(Get-Content (Join-Path $env:PL_DATA_DIR 'execution-log.jsonl') | ForEach-Object { $_ | ConvertFrom-Json })
    Assert-True (@($ex | Where-Object { $_.auto -eq 'allow' }).Count -eq 1) 'execution-log marks the allowed entry auto=allow'

    # analyze counts the allows
    $an = & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $script:SkillDir 'script\analyze-execution-log.ps1') -All 2>&1 | Out-String
    Assert-True ($an -match 'Auto-allowed\s*:\s*1\b') 'analyze reports the auto-allow count'

    # error path: corrupt settings -> no allow, no crash
    Set-Content -Path $env:PL_USER_SETTINGS -Value '{ not json'
    $r6 = Invoke-Hook 'echo $(date)'
    Assert-True (-not ($r6 -match 'permissionDecision')) 'hook: unreadable settings -> no allow'
    # error path: autoallow log not writable -> no allow
    Write-Fixture -Path $env:PL_USER_SETTINGS -Text ($obj | ConvertTo-Json -Depth 5)
    Remove-Item $aa -Force
    New-Item -ItemType Directory -Path $aa | Out-Null
    $r7 = Invoke-Hook 'echo $(date)'
    Assert-True (-not ($r7 -match 'permissionDecision')) 'hook: log not writable -> no allow'
} finally {
    $env:PL_DATA_DIR = $old.d; $env:PL_USER_SETTINGS = $old.u; $env:PL_PROJECT_SETTINGS = $old.p
}
Exit-Result
