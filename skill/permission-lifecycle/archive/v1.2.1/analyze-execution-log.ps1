# analyze-execution-log.ps1
# =============================================================================
# COMPLETE USAGE DOCS:   C:\Users\Synology\.claude\skills\permission-lifecycle\SKILL.md
# =============================================================================
# Verbose, on-demand report over execution-log.jsonl: groups Bash/PowerShell
# requests by command pattern, marks each pattern as covered by an allow rule,
# recurring-with-no-rule (the actionable ones), or one-off.
#
# The pattern <-> allow-rule matching heuristic lives in lib-analysis.ps1 so
# this report and the UserPromptSubmit reminder hook stay in sync.
#
# Usage: powershell -ExecutionPolicy Bypass -File "...\analyze-execution-log.ps1" [-TopN 25] [-MinCount 3]

param([int]$TopN = 25, [int]$MinCount = 3)

$SCRIPT_DIR    = 'C:\ClaudeCode\work-script\permission-lifecycle'
$EXEC_LOG      = "$SCRIPT_DIR\execution-log.jsonl"
$SETTINGS_FILE = "$env:USERPROFILE\.claude\settings.json"

. "$SCRIPT_DIR\lib-analysis.ps1"

$entries = Get-ExecEntries -ExecLog $EXEC_LOG
if ($entries.Count -eq 0) {
    Write-Host "No Bash/PowerShell entries found in $EXEC_LOG"
    exit 0
}
$rules = Get-AllowRules -SettingsFile $SETTINGS_FILE

$groups = $entries |
    Group-Object { Get-PatternKey -Entry $_ } |
    Sort-Object Count -Descending |
    Select-Object -First $TopN

Write-Host ""
Write-Host "=== permission-lifecycle: Execution Log Analysis ==="
Write-Host "Total Bash/PowerShell entries : $($entries.Count)"
Write-Host "Date range                    : $($entries[0].ts) ~ $($entries[-1].ts)"
Write-Host "Recurrence threshold          : $MinCount"
Write-Host "Top $TopN patterns:"
Write-Host ""

$flagged = @()
foreach ($g in $groups) {
    $parts   = $g.Name -split '\|', 2
    $tool    = $parts[0]
    $pattern = if ($parts.Count -gt 1) { $parts[1] } else { '' }
    $sampleCmd = [string]$g.Group[0].cmd
    $covered = Test-CommandCovered -Cmd $sampleCmd -Tool $tool -AllowRules $rules

    if ($covered) {
        $mark = "[ok]      "
    } elseif ($g.Count -ge $MinCount) {
        $mark = "[NO RULE] "
        $flagged += $g
    } else {
        $mark = "[one-off] "
    }
    Write-Host ("  {0}[{1,4}x] {2} | {3}" -f $mark, $g.Count, $tool, $pattern)
}

Write-Host ""
if ($flagged.Count -gt 0) {
    Write-Host "--- Recurring (>= $MinCount) patterns with NO allow rule ($($flagged.Count)) ---"
    Write-Host "For each, decide: add an allow rule? wrap in a work-script? accept as one-time?"
} else {
    Write-Host "No recurring rule-less patterns. Nothing to action."
}
