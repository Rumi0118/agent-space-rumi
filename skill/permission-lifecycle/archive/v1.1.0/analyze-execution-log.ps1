# analyze-execution-log.ps1
# Reads execution-log.jsonl, groups by tool+command pattern,
# flags entries that have no matching allow rule, and updates watermark.
#
# Usage: powershell -ExecutionPolicy Bypass -File "...\analyze-execution-log.ps1"

param([int]$TopN = 25)

$EXEC_LOG       = 'C:\ClaudeCode\work-script\permission-lifecycle\execution-log.jsonl'
$WATERMARK_FILE = 'C:\ClaudeCode\work-script\permission-lifecycle\execution-log-watermark.json'
$SETTINGS_FILE  = "$env:USERPROFILE\.claude\settings.json"

if (-not (Test-Path $EXEC_LOG)) {
    Write-Host "No execution log found at $EXEC_LOG"
    exit 0
}

# Read log
$entries = Get-Content $EXEC_LOG -Encoding UTF8 |
    Where-Object { $_ } |
    ForEach-Object {
        try { $_ | ConvertFrom-Json } catch { $null }
    } | Where-Object { $_ }

$cmdEntries = $entries | Where-Object { $_.tool -in @('Bash', 'PowerShell') }

# Read current allow rules
$allowRules = @()
if (Test-Path $SETTINGS_FILE) {
    try {
        $s = Get-Content $SETTINGS_FILE -Raw -Encoding UTF8 | ConvertFrom-Json
        if ($s.permissions -and $s.permissions.allow) {
            $allowRules = @($s.permissions.allow)
        }
    } catch { }
}

# Group by tool + first 50 chars of command
$groups = $cmdEntries |
    Group-Object { "$($_.tool)|$($_.cmd.Substring(0, [Math]::Min(50, $_.cmd.Length)))" } |
    Sort-Object Count -Descending |
    Select-Object -First $TopN

Write-Host ""
Write-Host "=== permission-lifecycle: Execution Log Analysis ==="
Write-Host "Total Bash/PowerShell entries : $($cmdEntries.Count)"
Write-Host "Date range                    : $($entries[0].ts) ~ $($entries[-1].ts)"
Write-Host "Top $TopN patterns:"
Write-Host ""

$noRule = @()
foreach ($g in $groups) {
    $parts   = $g.Name -split '\|', 2
    $tool    = $parts[0]
    $pattern = $parts[1]

    # Check if any existing allow rule substring-matches the pattern
    $covered = $allowRules | Where-Object {
        $ruleCore = $_ -replace '^[A-Za-z]+\(', '' -replace '\)$', '' -replace '\*', ''
        $pattern -like "*$ruleCore*" -or $ruleCore -like "*$($pattern.Substring(0,[Math]::Min(20,$pattern.Length)))*"
    }

    $status = if ($covered) { "[ok]     " } else { "[NO RULE]" }
    Write-Host "  $status [$("{0,4}" -f $g.Count)x] $tool | $pattern"
    if (-not $covered) { $noRule += $g }
}

Write-Host ""
if ($noRule.Count -gt 0) {
    Write-Host "--- Patterns with NO matching allow rule ($($noRule.Count)) ---"
    Write-Host "For each, decide: add allow rule? wrap in script? accept as one-time?"
} else {
    Write-Host "All patterns have matching allow rules."
}

Write-Host ""
Write-Host "--- Update watermark after review ---"
$newCount = $cmdEntries.Count
Write-Host "Run to mark as reviewed:"
Write-Host "  @{count=$newCount; date='$((Get-Date).ToString('yyyy-MM-dd'))'} | ConvertTo-Json | Set-Content '$WATERMARK_FILE' -Encoding UTF8"
