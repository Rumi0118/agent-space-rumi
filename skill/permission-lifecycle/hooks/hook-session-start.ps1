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

# Code: lib lives in ..\script (sibling of this hooks dir). Data: Get-PLDataDir.
# Threshold and rule-count definition both come from lib-analysis so all trigger
# knobs live in one place (v1.4.0 raised the default threshold 10 -> 30).
$LIB           = Join-Path (Split-Path $PSScriptRoot -Parent) 'script\lib-analysis.ps1'
try { . $LIB } catch { exit 0 }
$DATA_DIR      = Get-PLDataDir
$LOG_FILE      = "$DATA_DIR\rule-log.jsonl"
$WATERMARK_FILE = "$DATA_DIR\watermark.json"
$PENDING_AUDIT_FILE = "$DATA_DIR\pending-audit.json"
$THRESHOLD     = $script:PL_RULE_GROWTH_THRESHOLD

try {
    # Ensure data directory exists
    if (-not (Test-Path $DATA_DIR)) {
        New-Item -ItemType Directory -Force $DATA_DIR | Out-Null
    }

    # --- Read current rules: user-wide settings.json only (single definition) ---
    $rules = @(Get-PLUserRules)
    $currentCount = Get-PLRuleCount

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
