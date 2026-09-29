# hook-pretooluse-block.ps1
# PreToolUse hook for permission-lifecycle SKILL.
# Two jobs:
#   1. Block dangerous operations (rm -rf, git reset --hard, etc.)
#   2. Log Bash/PowerShell executions to execution-log.jsonl for pattern analysis
#
# Output: JSON {"decision": "block", "reason": "..."} to stdout when blocking.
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

    # === Job 1: Block dangerous Bash operations ===
    if ($toolName -eq 'Bash') {
        $cmd = $toolInput.command
        if ($cmd) {
            $cmd = $cmd.Trim()
            if ($cmd -match '\brm\s+(-[a-zA-Z]*r[a-zA-Z]*f[a-zA-Z]*|-[a-zA-Z]*f[a-zA-Z]*r[a-zA-Z]*)') {
                $blockReason = "rm -rf is destructive. List paths and ask the user to run manually."
            } elseif ($cmd -match '\bdel\b.+(/f|/s|/q)|\brmdir\b.+/s') {
                $blockReason = "Forced deletion cannot be permanently allowed. Show paths and ask the user to run manually."
            } elseif ($cmd -match '\bgit\s+reset\s+--hard\b') {
                $blockReason = "git reset --hard discards changes permanently. Explain impact and ask the user to run manually."
            } elseif ($cmd -match '\bgit\s+restore\s+\.\b|\bgit\s+checkout\s+--\s+\.') {
                $blockReason = "Discarding all working tree changes is destructive. Ask the user to run manually."
            } elseif ($cmd -match '\bgit\s+clean\s+(-[a-zA-Z]*f[a-zA-Z]*)') {
                $blockReason = "git clean -f deletes untracked files. Run git clean -n first and ask the user to confirm."
            } elseif ($cmd -match '\bgit\s+push\s+(--force|-f)\b') {
                $blockReason = "git push --force can overwrite remote history. Ask the user to run manually."
            } elseif ($cmd -match '\bgit\s+branch\s+-D\b') {
                $blockReason = "git branch -D force-deletes a branch. Ask the user to run manually."
            }
        }
    }

    # === Job 1: Block Write to system paths ===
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
        [PSCustomObject]@{ decision = 'block'; reason = "[permission-lifecycle] BLOCKED -- $blockReason" } |
            ConvertTo-Json -Compress | Write-Output
        exit 0
    }

    # === Job 2: Log Bash/PowerShell executions ===
    if ($toolName -in @('Bash', 'PowerShell')) {
        try {
            $rawCmd = if ($toolInput.command) { $toolInput.command.Trim() } else { "" }
            $shortCmd = if ($rawCmd.Length -gt 120) { $rawCmd.Substring(0, 120) } else { $rawCmd }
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
