# hook-session-start.ps1
# =============================================================================
# COMPLETE USAGE DOCS:   C:\Users\Synology\.claude\skills\permission-lifecycle\SKILL.md
# CHANGE HISTORY:        C:\Users\Synology\.claude\skills\permission-lifecycle\CHANGELOG.md
# =============================================================================
# SessionStart hook for permission-lifecycle.
# Two jobs per session:
#   1. Daily snapshot: append today's rule list to rule-log.jsonl (skip if already done today)
#   2. Audit reminder: if rule count delta >= threshold, write a pending-audit.json flag
#      (v1.3.0 change: SessionStart hooks cannot output to Claude's context, so this hook
#      no longer calls a TODO script directly. hook-userpromptsubmit-analysis-check.ps1
#      reads this flag and surfaces it in-context; Claude then files the TODO itself and
#      deletes the flag once done.)
#
# Fails silently (exit 0) on any error so a broken hook never blocks sessions.
# All internal text in English (avoid CJK encoding pitfall with powershell -File).

$ErrorActionPreference = 'Stop'

$SCRIPT_DIR    = $PSScriptRoot
$LOG_FILE      = "$SCRIPT_DIR\rule-log.jsonl"
$WATERMARK_FILE = "$SCRIPT_DIR\watermark.json"
$PENDING_AUDIT_FILE = "$SCRIPT_DIR\pending-audit.json"
$USER_SETTINGS = "$env:USERPROFILE\.claude\settings.json"
$LOCAL_SETTINGS = 'C:\ClaudeCode\.claude\settings.local.json'

# Threshold sourced from lib-analysis so all trigger knobs live in one place.
# v1.4.0 raised the default from 10 -> 30 so audits fire on a meaningful sample.
. "$SCRIPT_DIR\lib-analysis.ps1"
$THRESHOLD     = $script:PL_RULE_GROWTH_THRESHOLD

try {
    # Ensure script directory exists
    if (-not (Test-Path $SCRIPT_DIR)) {
        New-Item -ItemType Directory -Force $SCRIPT_DIR | Out-Null
    }

    # --- Read current rules (user settings + this repo's local settings) ---
    $rules = @()
    if (Test-Path $USER_SETTINGS) {
        $u = Get-Content $USER_SETTINGS -Raw -Encoding UTF8 | ConvertFrom-Json
        if ($u.permissions -and $u.permissions.allow) {
            $rules += @($u.permissions.allow)
        }
    }
    if (Test-Path $LOCAL_SETTINGS) {
        $l = Get-Content $LOCAL_SETTINGS -Raw -Encoding UTF8 | ConvertFrom-Json
        if ($l.permissions -and $l.permissions.allow) {
            $rules += @($l.permissions.allow)
        }
    }
    $currentCount = $rules.Count

    # --- Job 1: Daily snapshot (skip if today already recorded) ---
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

    # --- Job 2: Audit reminder ---
    $watermark = 0
    if (Test-Path $WATERMARK_FILE) {
        try {
            $w = Get-Content $WATERMARK_FILE -Raw -Encoding UTF8 | ConvertFrom-Json
            if ($null -ne $w.count) { $watermark = [int]$w.count }
        } catch { }
    }

    $delta = $currentCount - $watermark
    if ($delta -lt $THRESHOLD) { exit 0 }

    $flag = [PSCustomObject]@{
        ts           = (Get-Date).ToString('yyyy-MM-ddTHH:mm:ss')
        currentCount = $currentCount
        watermark    = $watermark
        delta        = $delta
        threshold    = $THRESHOLD
    } | ConvertTo-Json -Compress
    Set-Content -Path $PENDING_AUDIT_FILE -Value $flag -Encoding UTF8

} catch {
    exit 0
}
