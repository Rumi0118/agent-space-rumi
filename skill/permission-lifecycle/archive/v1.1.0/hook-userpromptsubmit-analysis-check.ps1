# hook-userpromptsubmit-analysis-check.ps1
# Fires on UserPromptSubmit. Once per day: if execution-log has grown
# past threshold since last analysis, injects a one-line reminder so
# Claude knows to suggest running analyze-execution-log.ps1.

$EXEC_LOG       = 'C:\ClaudeCode\work-script\permission-lifecycle\execution-log.jsonl'
$WATERMARK_FILE = 'C:\ClaudeCode\work-script\permission-lifecycle\execution-log-watermark.json'
$FLAG_DIR       = 'C:\ClaudeCode\work-script\permission-lifecycle'
$THRESHOLD      = 100
$TODAY          = (Get-Date).ToString('yyyy-MM-dd')
$FLAG_FILE      = "$FLAG_DIR\analysis-reminded-$TODAY.flag"

try {
    # Only remind once per day
    if (Test-Path $FLAG_FILE) { exit 0 }
    if (-not (Test-Path $EXEC_LOG)) { exit 0 }

    $currentCount = (Get-Content $EXEC_LOG -Encoding UTF8 | Measure-Object -Line).Lines

    $watermark = 0
    if (Test-Path $WATERMARK_FILE) {
        $w = Get-Content $WATERMARK_FILE -Raw -Encoding UTF8 | ConvertFrom-Json
        if ($null -ne $w.count) { $watermark = [int]$w.count }
    }

    $delta = $currentCount - $watermark
    if ($delta -lt $THRESHOLD) { exit 0 }

    # Write flag so we don't remind again today
    "" | Set-Content $FLAG_FILE -Encoding UTF8

    # Inject reminder into Claude's context
    Write-Output "[permission-lifecycle] execution-log has $delta new entries since last analysis (total: $currentCount). When convenient, run analyze-execution-log.ps1 to find patterns worth adding to allow rules or scripting."

} catch {
    exit 0
}
