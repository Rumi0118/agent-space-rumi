# hook-userpromptsubmit-analysis-check.ps1
# =============================================================================
# COMPLETE USAGE DOCS:   C:\Users\Synology\.claude\skills\permission-lifecycle\SKILL.md
# =============================================================================
# Fires on UserPromptSubmit. At most ONCE PER DAY, if either signal fires,
# injects a message asking Claude to add TODO items via the todo-management
# SKILL (v1.3.0: routes through TODO instead of prompting to add rule now):
#
#   Signal A: patterns recur >= THRESHOLD times with NO matching allow rule
#             (from lib-analysis.ps1)
#   Signal B: rule count delta from watermark >= 10 (marker written by
#             hook-session-start.ps1 -> pending-audit.json)
#
# WHY THIS IS NOT AN "ALLOW-ONCE COUNTER":
#   A PreToolUse hook runs BEFORE the permission prompt, so no hook can ever
#   see whether the user pressed "allow once" vs "always allow". The honest
#   proxy is "a command that keeps recurring but has no static allow rule".
#
# GATES (cheap -> expensive):
#   1. Daily flag  : already reminded today -> exit.
#   2. Growth gate : execution-log has not grown since last check -> skip
#      Signal A analysis but still check Signal B.
#   3. Full pattern analysis via lib-analysis.ps1 when needed.
#
# Fails silently (exit 0) on any error so a broken hook never blocks sessions.

$ErrorActionPreference = 'Stop'

$SCRIPT_DIR    = 'C:\ClaudeCode\work-script\permission-lifecycle'
$EXEC_LOG      = "$SCRIPT_DIR\execution-log.jsonl"
$SETTINGS_FILE = "$env:USERPROFILE\.claude\settings.json"
$STATE_FILE    = "$SCRIPT_DIR\analysis-check-state.json"
$PENDING_FILE  = "$SCRIPT_DIR\pending-audit.json"
$THRESHOLD     = 3
$TODAY         = (Get-Date).ToString('yyyy-MM-dd')
$FLAG_FILE     = "$SCRIPT_DIR\analysis-reminded-$TODAY.flag"

try {
    # Gate 1: don't nag more than once per day (covers both signals)
    if (Test-Path $FLAG_FILE) { exit 0 }

    $sections = @()

    # --- Signal A: ruleless recurring patterns ---
    if (Test-Path $EXEC_LOG) {
        # Gate 2: skip pattern analysis unless the log grew since last check
        $currentLines = (Get-Content $EXEC_LOG -Encoding UTF8 | Measure-Object -Line).Lines
        $lastLines = 0
        if (Test-Path $STATE_FILE) {
            try {
                $st = Get-Content $STATE_FILE -Raw -Encoding UTF8 | ConvertFrom-Json
                if ($null -ne $st.lastLineCount) { $lastLines = [int]$st.lastLineCount }
            } catch { }
        }
        try {
            @{ lastLineCount = $currentLines; ts = (Get-Date).ToString('yyyy-MM-ddTHH:mm:ss') } |
                ConvertTo-Json | Set-Content $STATE_FILE -Encoding UTF8
        } catch { }

        if ($currentLines -gt $lastLines) {
            . "$SCRIPT_DIR\lib-analysis.ps1"
            $patterns = @(Get-RulelessPatterns -ExecLog $EXEC_LOG -SettingsFile $SETTINGS_FILE -MinCount $THRESHOLD)
            if ($patterns.Count -gt 0) {
                $lines = $patterns | Select-Object -First 5 | ForEach-Object {
                    "    - [$($_.count)x] $($_.tool) | $($_.pattern)"
                }
                $body  = "Signal A: ruleless recurring commands (>= $THRESHOLD x, no matching allow rule).`n"
                $body += "Add an allow rule for each, or wrap in a work-script.`n"
                $body += "Top patterns:`n"
                $body += ($lines -join "`n")
                $sections += "  Item - Title: [maintenance] permission-lifecycle - review $($patterns.Count) ruleless recurring patterns`n    Body:`n$body"
            }
        }
    }

    # --- Signal B: audit-delta marker from hook-session-start ---
    if (Test-Path $PENDING_FILE) {
        try {
            $p = Get-Content $PENDING_FILE -Raw -Encoding UTF8 | ConvertFrom-Json
            $body  = "Signal B: allow rule count grew past watermark.`n"
            $body += "Current: $($p.currentCount) | Watermark: $($p.watermark) | Delta: $($p.delta) (threshold: $($p.threshold))`n"
            $body += "Load permission-lifecycle SKILL Section C -> run audit flow -> update watermark.json.`n"
            $body += "After adding this TODO, DELETE $PENDING_FILE so the next SessionStart can re-mark if still over threshold."
            $sections += "  Item - Title: [maintenance] permission-lifecycle audit -- delta $($p.delta) new rules (total: $($p.currentCount))`n    Body:`n$body"
        } catch { }
    }

    if ($sections.Count -eq 0) { exit 0 }

    # --- Compose and emit ---
    $msg  = "[permission-lifecycle] Detected rule-hygiene issues. Please add the following item(s) as TODO via the todo-management SKILL (category [maintenance]):`n`n"
    $msg += ($sections -join "`n`n")
    $msg += "`n`nAfter adding, no further reminders today (daily flag set)."

    "" | Set-Content $FLAG_FILE -Encoding UTF8
    Write-Output $msg

} catch {
    exit 0
}
