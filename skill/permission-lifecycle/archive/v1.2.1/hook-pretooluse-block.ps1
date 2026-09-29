# hook-pretooluse-block.ps1
# =============================================================================
# COMPLETE USAGE DOCS:   C:\Users\Synology\.claude\skills\permission-lifecycle\SKILL.md
# =============================================================================
# PreToolUse hook for permission-lifecycle SKILL.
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

$SCRIPT_DIR = 'C:\ClaudeCode\work-script\permission-lifecycle'
$EXEC_LOG   = "$SCRIPT_DIR\execution-log.jsonl"

try {
    $stdin = [Console]::In.ReadToEnd()
    if (-not $stdin) { exit 0 }

    $payload   = $stdin | ConvertFrom-Json
    $toolName  = $payload.tool_name
    $toolInput = $payload.tool_input

    $blockReason = $null

    # === Job 1: Deny dangerous Bash operations ===
    if ($toolName -eq 'Bash') {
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
        [PSCustomObject]@{
            hookSpecificOutput = [PSCustomObject]@{
                hookEventName            = 'PreToolUse'
                permissionDecision       = 'deny'
                permissionDecisionReason = "[permission-lifecycle] BLOCKED -- $blockReason"
            }
        } | ConvertTo-Json -Compress | Write-Output
        exit 0
    }

    # === Job 2: Log Bash/PowerShell requests ===
    if ($toolName -in @('Bash', 'PowerShell')) {
        try {
            $rawCmd = if ($toolInput.command) { $toolInput.command.Trim() } else { "" }
            # 300 chars: long enough for the analysis heuristic to see path/flag
            # tokens (e.g. -File "...scratchpad/*.ps1") that determine rule coverage.
            # v1.2.0 used 120 which truncated before such tokens on long paths.
            $shortCmd = if ($rawCmd.Length -gt 300) { $rawCmd.Substring(0, 300) } else { $rawCmd }
            $entry = [PSCustomObject]@{
                ts   = (Get-Date).ToString('yyyy-MM-ddTHH:mm:ss')
                tool = $toolName
                cmd  = $shortCmd
            } | ConvertTo-Json -Compress
            Add-Content -Path $EXEC_LOG -Value $entry -Encoding UTF8
        } catch { }
    }

    exit 0

} catch {
    exit 0
}
