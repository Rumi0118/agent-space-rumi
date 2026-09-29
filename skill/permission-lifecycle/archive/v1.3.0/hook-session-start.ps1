# hook-session-start.ps1
# =============================================================================
# COMPLETE USAGE DOCS:   C:\Users\Synology\.claude\skills\permission-lifecycle\README.md
# CHANGE HISTORY:        C:\Users\Synology\.claude\skills\permission-lifecycle\CHANGELOG.md
# =============================================================================
# SessionStart hook for permission-lifecycle SKILL.
# Two jobs per session:
#   1. Daily snapshot: append today's rule list to rule-log.jsonl (skip if
#      already done today).
#   2. Audit marker: if rule count delta >= threshold, write pending-audit.json
#      so hook-userpromptsubmit-analysis-check can ask Claude to add a TODO
#      item via the todo-management SKILL. (v1.3.0: no longer calls the deleted
#      todo-manager.ps1 directly.)
#
# Fails silently (exit 0) on any error so a broken hook never blocks sessions.
# All internal text in English (avoid CJK encoding pitfall with powershell -File).

$ErrorActionPreference = 'Stop'

$SCRIPT_DIR     = 'C:\ClaudeCode\work-script\permission-lifecycle'
$LOG_FILE       = "$SCRIPT_DIR\rule-log.jsonl"
$WATERMARK_FILE = "$SCRIPT_DIR\watermark.json"
$PENDING_FILE   = "$SCRIPT_DIR\pending-audit.json"
$USER_SETTINGS  = "$env:USERPROFILE\.claude\settings.json"
$THRESHOLD      = 10

try {
    if (-not (Test-Path $SCRIPT_DIR)) {
        New-Item -ItemType Directory -Force $SCRIPT_DIR | Out-Null
    }

    # --- Read current rules ---
    $rules = @()
    if (Test-Path $USER_SETTINGS) {
        $u = Get-Content $USER_SETTINGS -Raw -Encoding UTF8 | ConvertFrom-Json
        if ($u.permissions -and $u.permissions.allow) {
            $rules = @($u.permissions.allow)
        }
    }
    $currentCount = $rules.Count

    # --- Job 1: Daily snapshot ---
    $today = (Get-Date).ToString('yyyy-MM-dd')
    $alreadySnapped = $false
    if (Test-Path $LOG_FILE) {
        $lastLine = Get-Content $LOG_FILE -Tail 1 -Encoding UTF8
        if ($lastLine) {
            try {
                $lastEntry = $lastLine | ConvertFrom-Json
                if ($lastEntry.date -eq $today) { $alreadySnapped = $true }
            } catch { }
        }
    }
    if (-not $alreadySnapped) {
        $snapshot = [PSCustomObject]@{
            date  = $today
            ts    = (Get-Date).ToString('yyyy-MM-ddTHH:mm:ss')
            count = $currentCount
            rules = $rules
        } | ConvertTo-Json -Compress
        Add-Content -Path $LOG_FILE -Value $snapshot -Encoding UTF8
    }

    # --- Job 2: Audit marker (was: call todo-manager.ps1 -- removed in v1.3.0) ---
    $watermark = 0
    if (Test-Path $WATERMARK_FILE) {
        try {
            $w = Get-Content $WATERMARK_FILE -Raw -Encoding UTF8 | ConvertFrom-Json
            if ($null -ne $w.count) { $watermark = [int]$w.count }
        } catch { }
    }
    $delta = $currentCount - $watermark

    if ($delta -ge $THRESHOLD) {
        # Overwrite so ts is always fresh; UserPromptSubmit hook picks this up
        # and asks Claude to add a TODO via the todo-management SKILL.
        [PSCustomObject]@{
            ts           = (Get-Date).ToString('yyyy-MM-ddTHH:mm:ss')
            currentCount = $currentCount
            watermark    = $watermark
            delta        = $delta
            threshold    = $THRESHOLD
        } | ConvertTo-Json | Set-Content $PENDING_FILE -Encoding UTF8
    }

} catch {
    exit 0
}
