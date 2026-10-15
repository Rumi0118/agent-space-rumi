# analyze-execution-log.ps1
# =============================================================================
# COMPLETE USAGE DOCS:   SKILL.md in the permission-lifecycle skill directory
# =============================================================================
# Verbose, on-demand report over execution-log.jsonl + settings.json allow list:
#   1. Groups Bash/PowerShell requests by pattern; marks each as [ok] / [NO RULE]
#      / [one-off] against the current allow list.
#      Bash/PowerShell commands whose structure cannot be checked before running
#      ($', $(, backtick, $var, for/while loops, leading "cd X;") are classified
#      per entry as [UNCHECKABLE] first; they never become [NO RULE] and never
#      feed wildcard suggestions. A separate count per pattern category is shown.
#   2. (v1.4.0) Prints unified wildcard-consolidation suggestions from
#      Get-UnifiedSuggestions (exec-log clusters + existing-rule consolidation).
#
# All heuristics live in lib-analysis.ps1 so this report and the UserPromptSubmit
# reminder hook stay in sync.
#
# Usage: powershell -ExecutionPolicy Bypass -File "...\analyze-execution-log.ps1" [-TopN 25] [-MinCount 5]

param(
    [int]$TopN = 25,
    [int]$MinCount  # if omitted, use lib-analysis default
)

$SCRIPT_DIR    = $PSScriptRoot
. (Join-Path $SCRIPT_DIR 'lib-analysis.ps1')
$EXEC_LOG      = Join-Path (Get-PLDataDir) 'execution-log.jsonl'
$SETTINGS_FILE = Join-Path $env:USERPROFILE ".claude\settings.json"

if (-not $PSBoundParameters.ContainsKey('MinCount')) {
    $MinCount = $script:PL_SIGNAL_A_MIN_COUNT
}

$entries = Get-ExecEntries -ExecLog $EXEC_LOG
if ($entries.Count -eq 0) {
    Write-Host "No Bash/PowerShell entries found in $EXEC_LOG"
    exit 0
}
$PROJECT_SETTINGS = @(Get-PLProjectSettingsFiles)
$rules = Get-EffectiveAllowRules -SettingsFile $SETTINGS_FILE -ProjectSettingsFile $PROJECT_SETTINGS

# Per-entry [UNCHECKABLE] classification (priority over every other class).
$uncheckable = @($entries | Where-Object { Test-UncheckableEntry -Entry $_ })
$checkable   = @($entries | Where-Object { -not (Test-UncheckableEntry -Entry $_) })
$allGroups = @($checkable | Group-Object { Get-PatternKey -Entry $_ } | Sort-Object Count -Descending)
$groups    = @($allGroups | Select-Object -First $TopN)

$cntOk = 0; $cntNoRule = 0; $cntOneOff = 0
$classOf = @{}
foreach ($g in $allGroups) {
    $parts = $g.Name -split '\|', 2
    $covered = Test-CommandCovered -Cmd (Get-EntryRaw -Entry $g.Group[0]) -Tool $parts[0] -AllowRules $rules
    if ($covered)                   { $classOf[$g.Name] = 'ok';     $cntOk += $g.Count }
    elseif ($g.Count -ge $MinCount) { $classOf[$g.Name] = 'norule'; $cntNoRule += $g.Count }
    else                            { $classOf[$g.Name] = 'oneoff'; $cntOneOff += $g.Count }
}

Write-Host ""
Write-Host "=== permission-lifecycle: Execution Log Analysis ==="
Write-Host "Total Bash/PowerShell entries : $($entries.Count) (min-total gate for auto-analysis: $($script:PL_EXECLOG_MIN_TOTAL))"
Write-Host "Date range                    : $($entries[0].ts) ~ $($entries[-1].ts)"
Write-Host "Recurrence threshold          : $MinCount"
Write-Host "Entries by class              : [ok] $cntOk, [NO RULE] $cntNoRule, [one-off] $cntOneOff, [UNCHECKABLE] $($uncheckable.Count)"
Write-Host "Top $TopN patterns:"
Write-Host ""

$flagged = @()
foreach ($g in $groups) {
    $parts   = $g.Name -split '\|', 2
    $tool    = $parts[0]
    $pattern = if ($parts.Count -gt 1) { $parts[1] } else { '' }
    if ($classOf[$g.Name] -eq 'ok') {
        $mark = "[ok]      "
    } elseif ($classOf[$g.Name] -eq 'norule') {
        $mark = "[NO RULE] "
        $flagged += $g
    } else {
        $mark = "[one-off] "
    }
    Write-Host ("  {0}[{1,4}x] {2} | {3}" -f $mark, $g.Count, $tool, $pattern)
}

Write-Host ""
Write-Host "=== [UNCHECKABLE] Bash/PowerShell commands ($($uncheckable.Count)) ==="
Write-Host "  Claude Code cannot check these before running; no allow rule can stop their prompts."
Write-Host "  They are NOT counted as [NO RULE] and never get a rule. Rewrite them instead."
if ($uncheckable.Count -eq 0) {
    Write-Host "  (none)"
} else {
    $why = @{
        'ansi-c-quote' = "`$'...' quoting"
        'cmd-subst'    = '$(...) command substitution'
        'backtick'     = 'backtick command substitution'
        'variable'     = '$variable expansion'
        'loop'         = 'for/while loop on the command line'
        'cd-prefix'    = 'leading "cd X;" prefix'
    }
    $byCat = @($uncheckable | Group-Object { @(Get-UncheckableReasons -Cmd ([string]$_.cmd))[0] } | Sort-Object Count -Descending)
    foreach ($c in $byCat) {
        Write-Host ("  [{0,4}x] {1} -- {2}" -f $c.Count, $c.Name, $why[$c.Name])
        $c.Group | Group-Object { Get-PatternKey -Entry $_ } | Sort-Object Count -Descending | Select-Object -First 3 | ForEach-Object {
            Write-Host ("           e.g. [{0}x] {1}" -f $_.Count, ($_.Name -replace '[\r\n]', ' '))
        }
    }
}

Write-Host ""
if ($flagged.Count -gt 0) {
    Write-Host "--- Recurring (>= $MinCount) patterns with NO allow rule ($($flagged.Count)) ---"
    Write-Host "For each, decide: add an allow rule? wrap in a work-script? accept as one-time?"
} else {
    Write-Host "No recurring rule-less patterns. Nothing to action here."
}

# --- Unified wildcard-consolidation suggestions (v1.4.0) -----------------------
Write-Host ""
Write-Host "=== Wildcard Consolidation Suggestions ==="
Write-Host "  exec-log source   : need >= $($script:PL_WILDCARD_MIN_VARIANTS) distinct variants AND >= $($script:PL_WILDCARD_MIN_TOTAL) total occurrences under same stem"
Write-Host "  existing-rules    : need >= $($script:PL_CONSOLIDATION_MIN_RULES) allow rules sharing a token prefix"
Write-Host ""

$unified = @(Get-UnifiedSuggestions -ExecLog $EXEC_LOG -SettingsFile $SETTINGS_FILE -ProjectSettingsFile $PROJECT_SETTINGS)
if ($unified.Count -eq 0) {
    Write-Host "  (no consolidation candidates surfaced)"
} else {
    foreach ($u in $unified) {
        $srcStr = ($u.sources -join '+')
        $tag = ''
        if ($u.execLogTotalCount -gt 0) { $tag += " log:$($u.execLogTotalCount)x/$($u.execLogVariants)v" }
        if ($u.existingRuleCount -gt 0) { $tag += " rules:$($u.existingRuleCount)" }
        Write-Host ("  * {0}  [{1}]{2}" -f $u.suggestedRule, $srcStr, $tag)
        if ($u.existingRules -and $u.existingRules.Count -gt 0) {
            foreach ($er in $u.existingRules) { Write-Host "      replaces: $er" }
        }
        if ($u.coversDestructive -and $u.coversDestructive.Count -gt 0) {
            Write-Host "      NOTE: also matches destructive pattern(s): $($u.coversDestructive -join ', ')"
            Write-Host "            (still blocked by hook-pretooluse-block hard-deny - safe to allow)"
        }
    }
}

# --- Edit/Write path-cluster suggestions (v1.5.1) ------------------------------
Write-Host ""
Write-Host "=== Edit/Write Path Clusters ==="
Write-Host "  need >= $($script:PL_SIGNAL_A_MIN_COUNT) total hits AND >= 2 distinct file paths under a common directory"
Write-Host "  (fills the temp-file / session-scratchpad gap where each filename is unique)"
Write-Host ""

$pathClusters = @(Get-EditWritePathClusters -ExecLog $EXEC_LOG -SettingsFile $SETTINGS_FILE -ProjectSettingsFile $PROJECT_SETTINGS)
if ($pathClusters.Count -eq 0) {
    Write-Host "  (no Edit/Write path clusters surfaced)"
} else {
    foreach ($c in $pathClusters) {
        Write-Host ("  * {0}  [{1}x / {2} files]" -f $c.suggestedRule, $c.totalCount, $c.distinctPaths)
        foreach ($p in ($c.samplePaths | Select-Object -First 3)) {
            Write-Host "      e.g. $p"
        }
        if ($c.coversDestructive -and $c.coversDestructive.Count -gt 0) {
            Write-Host "      NOTE: covers system path(s): $($c.coversDestructive -join ', ')"
            Write-Host "            (Write to those still blocked by hook-pretooluse-block hard-deny)"
        }
    }
}
