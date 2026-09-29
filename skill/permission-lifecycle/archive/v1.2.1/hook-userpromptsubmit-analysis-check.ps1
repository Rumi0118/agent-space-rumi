# hook-userpromptsubmit-analysis-check.ps1
# =============================================================================
# COMPLETE USAGE DOCS:   C:\Users\Synology\.claude\skills\permission-lifecycle\SKILL.md
# =============================================================================
# Fires on UserPromptSubmit. At most ONCE PER DAY, if the execution log holds a
# command pattern that recurs >= THRESHOLD times AND has no matching allow rule,
# it injects a reminder that NAMES those patterns, so Claude can suggest adding
# an allow rule or wrapping them in a work-script.
#
# WHY THIS IS NOT AN "ALLOW-ONCE COUNTER":
#   A PreToolUse hook runs BEFORE the permission prompt, so no hook can ever see
#   whether the user pressed "allow once" vs "always allow". The honest proxy is
#   "a command that keeps recurring but has no static allow rule" -- that is what
#   this reminder detects. The actual pattern<->rule logic lives in lib-analysis.ps1.
#
# GATES (cheap -> expensive):
#   1. Daily flag  : already reminded today -> exit (no nagging).
#   2. Growth gate : log has not grown since last check -> exit (no re-analysis).
#   3. Full analysis via lib-analysis.ps1 only when there is new activity.
#
# Fails silently (exit 0) on any error so a broken hook never blocks sessions.

$ErrorActionPreference = 'Stop'

$SCRIPT_DIR    = 'C:\ClaudeCode\work-script\permission-lifecycle'
$EXEC_LOG      = "$SCRIPT_DIR\execution-log.jsonl"
$SETTINGS_FILE = "$env:USERPROFILE\.claude\settings.json"
$STATE_FILE    = "$SCRIPT_DIR\analysis-check-state.json"   # { lastLineCount }
$THRESHOLD     = 3
$TODAY         = (Get-Date).ToString('yyyy-MM-dd')
$FLAG_FILE     = "$SCRIPT_DIR\analysis-reminded-$TODAY.flag"

try {
    # --- Gate 1: don't nag more than once per day ---
    if (Test-Path $FLAG_FILE) { exit 0 }
    if (-not (Test-Path $EXEC_LOG)) { exit 0 }

    # --- Gate 2: skip full analysis unless the log grew since last check ---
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
    if ($currentLines -le $lastLines) { exit 0 }

    # --- Gate 3: full analysis (shared logic) ---
    . "$SCRIPT_DIR\lib-analysis.ps1"
    $patterns = @(Get-RulelessPatterns -ExecLog $EXEC_LOG -SettingsFile $SETTINGS_FILE -MinCount $THRESHOLD)
    if ($patterns.Count -eq 0) { exit 0 }

    $lines = $patterns | Select-Object -First 5 | ForEach-Object {
        "  - [$($_.count)x] $($_.tool) | $($_.pattern)"
    }
    $msg  = "[permission-lifecycle] These commands recur (>= $THRESHOLD x) with NO matching allow rule. "
    $msg += "Suggest adding an allow rule or wrapping them in a work-script:`n"
    $msg += ($lines -join "`n")

    # Mark reminded so gate 1 stops further nagging today.
    "" | Set-Content $FLAG_FILE -Encoding UTF8

    Write-Output $msg

} catch {
    exit 0
}
