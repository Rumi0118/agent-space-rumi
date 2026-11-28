# hook-pretooluse-block.ps1
# =============================================================================
# COMPLETE USAGE DOCS:   C:\Users\Synology\.claude\skills\permission-lifecycle\SKILL.md
# =============================================================================
# PreToolUse hook for permission-lifecycle.
# Two jobs:
#   1. Hard-DENY destructive operations (rm -rf, git reset --hard, system-path
#      writes) so they never even reach the allow-once / always-allow prompt.
#   2. Log every Bash/PowerShell request to execution-log.jsonl for the
#      ruleless-recurrence analysis (see analyze-execution-log.ps1).
#
# OUTPUT when denying (current Claude Code documented format):
#   {"hookSpecificOutput":{"hookEventName":"PreToolUse",
#     "permissionDecision":"deny","permissionDecisionReason":"..."}}
#   (The legacy {"decision":"block","reason":"..."} form still works in
#    2026-07 builds but is deprecated; we emit the documented form.)
#
# FALSE-POSITIVE FIX: dangerous-pattern matching runs against a QUOTE-STRIPPED
# copy of the command, so a dangerous token that appears only inside a string
# literal (e.g.  echo "never run rm -rf")  is NOT treated as a real operation.
#
# Fails silently (exit 0) on any error so a broken hook never blocks sessions.

$ErrorActionPreference = 'Stop'

$SCRIPT_DIR      = $PSScriptRoot
# Data dir rule inlined (this hook skips loading lib for speed); must equal Get-PLDataDir.
$DATA_DIR        = if ($env:PL_DATA_DIR) { $env:PL_DATA_DIR } else { Join-Path $env:USERPROFILE '.claude\hooks\permission-lifecycle' }
$AUTH_KW         = [string]::new([char[]]@(0x5141, 0x8A31))  # authorization keyword typed by the user
$EXEC_LOG        = "$DATA_DIR\execution-log.jsonl"
$DENY_LOG        = "$DATA_DIR\deny-log.jsonl"
$WHITELIST_LOG   = "$DATA_DIR\whitelist-log.jsonl"
$AUTOALLOW_LOG   = "$DATA_DIR\autoallow-log.jsonl"

# v1.7.0: destructive whitelist. Checked AFTER destructive regex hits.
# Order matters: destructive first, whitelist second -- whitelist cannot
# accidentally release commands that did not match destructive.
# See SKILL.md Sec.B-1 for maintenance rules; log observability via
# whitelist-log.jsonl (Get-Content ... | Group-Object whitelistReason).
$Whitelist = @(
    @{
        Pattern = '\brm\s+-[a-zA-Z]*r[a-zA-Z]*f[a-zA-Z]*\s+.*(AppData\\Local\\Temp\\claude\\|/AppData/Local/Temp/claude/)'
        Reason  = 'scratchpad-cleanup'
    },
    @{
        # git clean with -X (or -x) flag: clean gitignored (or all untracked) -- relatively safe.
        # Matches -X / -x anywhere in the flag block: -X, -fdX, -Xfd, -xdf, etc.
        Pattern = 'git\s+clean\s+-[a-zA-Z]*[XxdDfF]*[Xx][a-zA-Z]*'
        Reason  = 'git-clean-gitignored-only'
    }
)

# v1.22.0: rule (b) standing authorization (user ruling 2026-10-16). A single
# synology-git-backend.ps1 call whose -RemoteRoot is one of these repos may carry
# -Force without the in-chat keyword. Conditions: -Force occurs exactly once in
# the whole command, inside the backend call's own segment (text after the
# script token, cut at ; | && or a newline), and that segment has exactly one
# -RemoteRoot naming an allowed repo. Passes are logged to whitelist-log.jsonl.
$StandingForceRepos = @('agent-workspace', 'agent-space-rumi')
function Test-StandingForceAuth([string]$c) {
    if ([regex]::Matches($c, '(?<![\w-])-Force\b').Count -ne 1) { return $false }
    $m = [regex]::Match($c, 'synology-git-backend\.ps1')
    if (-not $m.Success) { return $false }
    $seg = ($c.Substring($m.Index + $m.Length) -split '[;|\r\n]|&&', 2)[0]
    if ($seg -notmatch '(?<![\w-])-Force\b') { return $false }
    if ([regex]::Matches($seg, '(?<![\w-])-RemoteRoot\b').Count -ne 1) { return $false }
    $alt = ($StandingForceRepos | ForEach-Object { [regex]::Escape($_) }) -join '|'
    return ($seg -match ('(?<![\w-])-RemoteRoot\s+["'']?/home/jenkins/(' + $alt + ')["'']?(\s|$)'))
}

try {
    $stdin = [Console]::In.ReadToEnd()
    if (-not $stdin) { exit 0 }

    $payload   = $stdin | ConvertFrom-Json
    $toolName  = $payload.tool_name
    $toolInput = $payload.tool_input

    $blockReason = $null

    # === Job 1: Deny dangerous Bash/PowerShell operations ===
    # v1.12.0: widened from Bash-only to Bash+PowerShell so rule (a) and rule
    # (b) below (and the pre-existing destructive-pattern chain) apply
    # regardless of which shell tool_name Claude Code used to run the command.
    if ($toolName -in @('Bash', 'PowerShell')) {
        $cmd = $toolInput.command
        if ($cmd) {
            $cmd = $cmd.Trim()
            # Strip quoted string content before matching so tokens that only
            # live inside quotes are ignored (kills the false-positive where a
            # command merely MENTIONS rm -rf / git reset --hard in a string).
            $scan = $cmd -replace '"[^"]*"', '' -replace "'[^']*'", ''
            if ($scan -match '\brm\s+(-[a-zA-Z]*r[a-zA-Z]*f[a-zA-Z]*|-[a-zA-Z]*f[a-zA-Z]*r[a-zA-Z]*)') {
                $blockReason = "rm -rf is destructive. List paths and ask the user to run manually."
            } elseif ($scan -match '\bdel\b.+(/f|/s|/q)|\brmdir\b.+/s') {
                $blockReason = "Forced deletion cannot be permanently allowed. Show paths and ask the user to run manually."
            } elseif ($scan -match '\bgit\s+reset\s+--hard\b') {
                $blockReason = "git reset --hard discards changes permanently. Explain impact and ask the user to run manually."
            } elseif ($scan -match '\bgit\s+restore\s+\.\b|\bgit\s+checkout\s+--\s+\.') {
                $blockReason = "Discarding all working tree changes is destructive. Ask the user to run manually."
            } elseif ($scan -match '\bgit\s+clean\s+(-[a-zA-Z]*f[a-zA-Z]*)') {
                $blockReason = "git clean -f deletes untracked files. Run git clean -n first and ask the user to confirm."
            } elseif ($scan -match '\bgit\s+push\s+(--force|-f)\b') {
                $blockReason = "git push --force can overwrite remote history. Ask the user to run manually."
            } elseif ($scan -match '\bgit\s+branch\s+-D\b') {
                $blockReason = "git branch -D force-deletes a branch. Ask the user to run manually."
            } elseif ((($scan -match '\bssh\b') -and ($scan -match 'git\.synology\.inc')) -and ($cmd -match 'rumilu') -and ($cmd -match '\b(commit|push|receive-pack)\b')) {
                # rule (a), v1.12.0: raw ssh git write against claude-skills
                # (rumilu/claude-skills.git) bypasses synology-git-backend.ps1's
                # taxonomy/baseline-guard/mutex-lock atomicity. Existing
                # git-guard only protects snq/ and synology/ namespaces
                # (rumilu/ is deliberately exempted there per Q2) -- this is a
                # separate, independent hard-deny, not a modification of that
                # narrower rule.
                # NOTE: 'ssh'/'git.synology.inc' are checked against the
                # quote-stripped $scan (they sit outside the quoted remote
                # command in the common `ssh host "remote cmd"` invocation
                # shape, so stripping does not lose them and a merely-quoted
                # MENTION of ssh+host, e.g. inside an echo string, is still
                # correctly ignored here) -- but 'rumilu'/commit|push|
                # receive-pack are checked against the RAW (unstripped) $cmd,
                # because in a real ssh invocation those tokens legitimately
                # live inside the quoted remote-command argument and would be
                # destroyed by quote-stripping, producing a false negative.
                $blockReason = "Raw ssh git write against git.synology.inc (rumilu/claude-skills) bypasses synology-git-backend.ps1's atomic write/publish mechanism. Use synology-git-backend.ps1 -Action write / push-files instead."
            } elseif (($cmd -match '(?<![\w-])-Force\b') -and ($cmd -notmatch '(?i)(?<![\w-])-Action\s+["'']?(skills-delete|todo-delete|local-file-delete)["'']?(?=\s|$)')) {
                # delete actions carrying the force switch are handled by rule (c) below (one-time uuid), not here
                # rule (b), v1.12.0: any command carrying -Force (e.g. to
                # synology-git-backend.ps1, bypassing the stale-baseline
                # guard) requires the user to have explicitly authorized it
                # in-chat this turn. Locate the most recent genuine human
                # message via transcript_path and require its text to be
                # >5 chars AND contain the authorization keyword.
                #
                # BUGFIX (found during O3 real-call verification, T4): originally
                # this matched quote-stripped $scan, mirroring rule (a)'s design.
                # But unlike rule (a) (which needs 4 co-occurring signal tokens
                # to fire), rule (b) fires on -Force ALONE -- and a very common
                # real invocation shape wraps the whole sub-command in quotes,
                # e.g. `powershell -NoProfile -Command "Copy-Item ... -Force"`.
                # Quote-stripping silently destroyed -Force in that shape,
                # producing a total bypass of the authorization guard (worse
                # than rule (a)'s narrower false-negative, since here there is
                # no other signal to catch it). FIX: match the RAW (unstripped)
                # $cmd instead. Accepted trade-off: this can now also fire on a
                # command that merely MENTIONS -Force inside an unrelated quoted
                # string (e.g. `echo "don't use -Force"`) -- a false positive.
                # For this specific rule the asymmetry is intentional: the cost
                # of a false positive is just one extra required authorization turn,
                # while the cost of the false negative this replaces is a
                # silent, complete bypass of the stale-baseline guard. Disclosed
                # explicitly rather than silently narrowing scope.
                $authorized = $false
                if (Test-StandingForceAuth $cmd) {
                    $authorized = $true
                    try {
                        $sub = if ($cmd.Length -gt 300) { $cmd.Substring(0, 300) } else { $cmd }
                        $wlEntry = [PSCustomObject]@{
                            ts                = (Get-Date).ToString('yyyy-MM-ddTHH:mm:ss')
                            tool              = $toolName
                            subject           = $sub
                            destructiveReason = 'rule (b) -Force'
                            whitelistReason   = 'synology-git-backend-standing-auth'
                        } | ConvertTo-Json -Compress
                        Add-Content -Path $WHITELIST_LOG -Value $wlEntry -Encoding UTF8
                    } catch { }
                }
                $transcriptPath = $payload.transcript_path
                if (-not $authorized -and $transcriptPath -and (Test-Path -LiteralPath $transcriptPath)) {
                    try {
                        # NOTE: Get-Content -Encoding UTF8 was tried first during
                        # real-call verification and was found to mis-decode CJK
                        # bytes on this machine's Windows PowerShell 5.1 runtime,
                        # corrupting the JSON enough that ConvertFrom-Json threw
                        # on every line (silently swallowed -> authorization
                        # always failed, a functional bug distinct from the
                        # known transcript-race risk). Reading via
                        # [System.IO.File]::ReadAllLines with an explicit
                        # UTF8 Encoding object decodes correctly; verified by a
                        # real -Force call during O3 execution.
                        $tLines = [System.IO.File]::ReadAllLines($transcriptPath, [System.Text.Encoding]::UTF8)
                        for ($i = $tLines.Count - 1; $i -ge 0; $i--) {
                            $tLine = $tLines[$i]
                            if (-not $tLine) { continue }
                            try { $entry = $tLine | ConvertFrom-Json } catch { continue }
                            if (-not $entry) { continue }
                            if ($entry.type -eq 'user' -and $entry.message -and ($entry.message.content -is [string]) -and $entry.origin -and $entry.origin.kind -eq 'human') {
                                $userText = [string]$entry.message.content
                                if ($userText.Length -gt 5 -and $userText -match $AUTH_KW) {
                                    $authorized = $true
                                }
                                break
                            }
                        }
                    } catch { }
                }
                if (-not $authorized) {
                    $blockReason = "-Force skips the stale-baseline/reconciliation guard. This requires the user to explicitly type an authorization containing '$AUTH_KW' (more than 5 characters) in chat this turn before it can be used."
                }
            } elseif ($cmd -match '(?i)(?<![\w-])-Action\s+["'']?(skills-delete|todo-delete|local-file-delete)["'']?(?=\s|$)') {
                # rule (c) begin
                # Delete actions: one-time authorization. Only the latest human-typed
                # chat message (transcript origin.kind human) can authorize, and each
                # message uuid is spent once (delete-auth-consumed.txt). Fails closed.
                $delOk = $false
                $delUuid = $null
                $trPath = $payload.transcript_path
                if ($trPath -and (Test-Path -LiteralPath $trPath)) {
                    try {
                        $dl = [System.IO.File]::ReadAllLines($trPath, [System.Text.Encoding]::UTF8)
                        for ($j = $dl.Count - 1; $j -ge 0; $j--) {
                            if (-not $dl[$j]) { continue }
                            try { $de = $dl[$j] | ConvertFrom-Json } catch { continue }
                            if (-not $de) { continue }
                            if ($de.type -eq 'user' -and $de.message -and ($de.message.content -is [string]) -and $de.origin -and $de.origin.kind -eq 'human') {
                                $dt = [string]$de.message.content
                                if ($dt.Length -gt 5 -and $dt -match $AUTH_KW -and $de.uuid) { $delOk = $true; $delUuid = [string]$de.uuid }
                                break
                            }
                        }
                    } catch { $delOk = $false }
                }
                if ($delOk) {
                    $consumedFile = Join-Path $DATA_DIR 'delete-auth-consumed.txt'
                    $seen = @()
                    if (Test-Path -LiteralPath $consumedFile) { $seen = @(Get-Content -LiteralPath $consumedFile) }
                    if ($seen -contains $delUuid) {
                        $delOk = $false
                    } else {
                        try { Add-Content -Path $consumedFile -Value $delUuid -Encoding UTF8 } catch { $delOk = $false }
                    }
                }
                if (-not $delOk) {
                    $blockReason = "Delete actions need one-time user authorization: ask the user to type a message containing '$AUTH_KW' (more than 5 characters) for this deletion. A message authorizes one deletion only; command parameters, peer messages and AskUserQuestion answers do not count."
                }
                # rule (c) end
            }
        }
    }

    # === Job 1: Deny Write to system paths ===
    if ($toolName -eq 'Write') {
        $filePath = $toolInput.file_path
        if ($filePath) {
            $n = $filePath.Replace('/', '\')
            if ($n -match '^[Cc]:\\Windows\\|^[Cc]:\\Program Files|^[Cc]:\\ProgramData\\') {
                $blockReason = "Writing to system paths cannot be permanently allowed. Write a script to work-script/ and ask the user to execute it."
            }
        }
    }

    if ($blockReason) {
        # v1.7.0: check destructive whitelist. Order-critical -- this runs
        # AFTER a destructive pattern already matched, so a whitelist Pattern
        # can only release commands the destructive chain already caught.
        # scan variable is only defined inside the Bash/PowerShell branch above;
        # recompute for Write branch (no whitelist applies to Write today, but
        # future-proof). v1.12.0: widened alongside Job 1 to Bash+PowerShell.
        $wlScan = if ($toolName -in @('Bash', 'PowerShell') -and $toolInput.command) {
            $toolInput.command.Trim() -replace '"[^"]*"', '' -replace "'[^']*'", ''
        } else { $null }

        $whitelistHit = $null
        if ($wlScan) {
            foreach ($wl in $Whitelist) {
                if ($wlScan -match $wl.Pattern) {
                    $whitelistHit = $wl
                    break
                }
            }
        }

        if ($whitelistHit) {
            # Whitelist releases the block. Log to whitelist-log.jsonl for audit,
            # then fall through to Job 2 exec-log path (do NOT emit deny JSON, do
            # NOT exit -- let the tool run).
            try {
                $rawSubject = if ($toolInput.command) { $toolInput.command.Trim() } else { "" }
                $shortSubject = if ($rawSubject.Length -gt 300) { $rawSubject.Substring(0, 300) } else { $rawSubject }
                $wlEntry = [PSCustomObject]@{
                    ts                = (Get-Date).ToString('yyyy-MM-ddTHH:mm:ss')
                    tool              = $toolName
                    subject           = $shortSubject
                    destructiveReason = $blockReason
                    whitelistReason   = $whitelistHit.Reason
                } | ConvertTo-Json -Compress
                Add-Content -Path $WHITELIST_LOG -Value $wlEntry -Encoding UTF8
            } catch { }
            # Clear blockReason and continue to Job 2.
            $blockReason = $null
        }
    }

    if ($blockReason) {
        # v1.6.0: log the deny so the user can see it fired (denies are
        # otherwise invisible -- Claude gets the reason in-context and
        # usually re-routes silently, so without this file no one knows
        # the hook ever caught anything).
        try {
            $rawSubject = if ($toolInput.command)   { $toolInput.command.Trim() }
                          elseif ($toolInput.file_path) { [string]$toolInput.file_path }
                          else { "" }
            $shortSubject = if ($rawSubject.Length -gt 300) { $rawSubject.Substring(0, 300) } else { $rawSubject }
            $denyEntry = [PSCustomObject]@{
                ts      = (Get-Date).ToString('yyyy-MM-ddTHH:mm:ss')
                tool    = $toolName
                subject = $shortSubject
                reason  = $blockReason
            } | ConvertTo-Json -Compress
            Add-Content -Path $DENY_LOG -Value $denyEntry -Encoding UTF8
        } catch { }

        [PSCustomObject]@{
            hookSpecificOutput = [PSCustomObject]@{
                hookEventName            = 'PreToolUse'
                permissionDecision       = 'deny'
                permissionDecisionReason = "[permission-lifecycle] BLOCKED -- $blockReason"
            }
        } | ConvertTo-Json -Compress | Write-Output
        exit 0
    }

    # === Job 3 (v1.24.0): auto-allow commands Claude Code cannot check ===
    # Only Bash commands with an uncheckable structure ($(...), backtick, $var,
    # loops) are considered. Every simple command inside (including those nested
    # in $(...) / backticks) must have a literal name and be covered by an allow
    # rule; any doubt or any error = no decision, so Claude Code prompts as usual.
    # Never reached for a denied command (the deny path above exits first).
    $autoDecision = $null
    if ($toolName -eq 'Bash' -and $toolInput.command) {
        try {
            $libDir = if (Test-Path -LiteralPath (Join-Path $SCRIPT_DIR '..\script\lib-analysis.ps1')) { Join-Path $SCRIPT_DIR '..\script' } else { $SCRIPT_DIR }
            . (Join-Path $libDir 'lib-analysis.ps1')
            if (@(Get-UncheckableReasons -Cmd ([string]$toolInput.command)).Count -gt 0) {
                . (Join-Path $libDir 'lib-autoallow.ps1')
                $userSettings = if ($env:PL_USER_SETTINGS) { $env:PL_USER_SETTINGS } else { Join-Path $env:USERPROFILE '.claude\settings.json' }
                $setFiles = @($userSettings) + @(Get-PLProjectSettingsFiles)
                if ($payload.cwd) {
                    $setFiles += (Join-Path ([string]$payload.cwd) '.claude\settings.json')
                    $setFiles += (Join-Path ([string]$payload.cwd) '.claude\settings.local.json')
                }
                $setFiles = @($setFiles | Select-Object -Unique)
                $allowR = @(Get-AARules -Files $setFiles -Kind 'allow')
                $denyR  = @(Get-AARules -Files $setFiles -Kind 'deny') + @(Get-AARules -Files $setFiles -Kind 'ask')
                $d = Get-AutoAllowDecision -Cmd ([string]$toolInput.command) -AllowRules $allowR -DenyRules $denyR
                if ($d.allow) { $autoDecision = $d }
            }
        } catch { $autoDecision = $null }
    }

    # === Job 2: Log tool requests ===
    # v1.5.0: expanded from Bash/PowerShell to also include Edit/Write so the
    # wildcard analysis can see edits to files without an allow rule (Case 5).
    # Entry shape differs by tool: Bash/PowerShell carry `cmd` (300-char cap);
    # Edit/Write carry `file_path` (full path, no cap so distinct files under
    # a common ancestor don't collapse into one pattern key).
    if ($toolName -in @('Bash', 'PowerShell')) {
        try {
            $rawCmd = if ($toolInput.command) { $toolInput.command.Trim() } else { "" }
            $shortCmd = if ($rawCmd.Length -gt 300) { $rawCmd.Substring(0, 300) } else { $rawCmd }
            $entry = [PSCustomObject]@{
                ts   = (Get-Date).ToString('yyyy-MM-ddTHH:mm:ss')
                tool = $toolName
                cmd  = $shortCmd
                auto = $(if ($autoDecision) { 'allow' } else { $null })
            } | ConvertTo-Json -Compress
            Add-Content -Path $EXEC_LOG -Value $entry -Encoding UTF8
        } catch { }
    } elseif ($toolName -in @('Edit', 'Write')) {
        try {
            $filePath = if ($toolInput.file_path) { [string]$toolInput.file_path } else { "" }
            if ($filePath) {
                $entry = [PSCustomObject]@{
                    ts        = (Get-Date).ToString('yyyy-MM-ddTHH:mm:ss')
                    tool      = $toolName
                    file_path = $filePath
                } | ConvertTo-Json -Compress
                Add-Content -Path $EXEC_LOG -Value $entry -Encoding UTF8
            }
        } catch { }
    }

    if ($autoDecision) {
        # Log first; if the log cannot be written the allow is not emitted
        # (every allow must be countable by analyze).
        try {
            $rawCmd2 = $toolInput.command.Trim()
            $aaEntry = [PSCustomObject]@{
                ts       = (Get-Date).ToString('yyyy-MM-ddTHH:mm:ss')
                tool     = $toolName
                segments = $autoDecision.segments
                cmd      = $(if ($rawCmd2.Length -gt 300) { $rawCmd2.Substring(0, 300) } else { $rawCmd2 })
            } | ConvertTo-Json -Compress
            Add-Content -Path $AUTOALLOW_LOG -Value $aaEntry -Encoding UTF8 -ErrorAction Stop
            [PSCustomObject]@{
                hookSpecificOutput = [PSCustomObject]@{
                    hookEventName            = 'PreToolUse'
                    permissionDecision       = 'allow'
                    permissionDecisionReason = '[permission-lifecycle] auto-allow: every simple command in this uncheckable-structure command is covered by an allow rule'
                }
            } | ConvertTo-Json -Compress | Write-Output
        } catch { }
    }
    exit 0

} catch {
    exit 0
}
