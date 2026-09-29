# hook-session-start.ps1
# =============================================================================
# COMPLETE USAGE DOCS:   C:\Users\Synology\.claude\skills\permission-lifecycle\README.md
# CHANGE HISTORY:        C:\Users\Synology\.claude\skills\permission-lifecycle\CHANGELOG.md
# =============================================================================
# SessionStart hook for permission-lifecycle SKILL.
# Two jobs per session:
#   1. Daily snapshot: append today's rule list to rule-log.jsonl (skip if already done today)
#   2. Audit reminder: if rule count delta >= threshold, add a TODO item
#
# Fails silently (exit 0) on any error so a broken hook never blocks sessions.
# All internal text in English (avoid CJK encoding pitfall with powershell -File).

$ErrorActionPreference = 'Stop'

$SCRIPT_DIR    = 'C:\ClaudeCode\work-script\permission-lifecycle'
$LOG_FILE      = "$SCRIPT_DIR\rule-log.jsonl"
$WATERMARK_FILE = "$SCRIPT_DIR\watermark.json"
$TODO_SCRIPT   = 'C:\ClaudeCode\work-script\todo-manager\todo-manager.ps1'
$USER_SETTINGS = "$env:USERPROFILE\.claude\settings.json"
$THRESHOLD     = 10

try {
    # Ensure script directory exists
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

    # Guard: skip if there is already an open TODO for permission-lifecycle audit
    if (Test-Path $TODO_SCRIPT) {
        $TODO_FILE = 'C:\ClaudeCode\work-script\todo-manager\TODO.md'
        if (Test-Path $TODO_FILE) {
            $todoContent = [System.IO.File]::ReadAllText($TODO_FILE, [System.Text.Encoding]::UTF8)
            if ($todoContent -match '- \[ \].*permission-lifecycle') { exit 0 }
        }

        $bodyPath = "$env:TEMP\permission-lifecycle-todo-body.txt"
        $body  = "Run permission-lifecycle SKILL audit to review accumulated allow rules.`n`n"
        $body += "Current: $currentCount rules | Watermark: $watermark | Delta: $delta (threshold: $THRESHOLD)`n`n"
        $body += "Steps: load permission-lifecycle SKILL -> follow section C (audit flow) -> update watermark.json"
        [System.IO.File]::WriteAllText($bodyPath, $body, [System.Text.Encoding]::UTF8)

        $title = "[maintenance] permission-lifecycle audit -- $delta new rules since last audit (total: $currentCount)"
        & powershell -ExecutionPolicy Bypass -File $TODO_SCRIPT -Action add -Title $title -BodyFile $bodyPath 2>$null | Out-Null
    }

} catch {
    exit 0
}
