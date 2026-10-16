# analyze-execution-log.ps1
# =============================================================================
# COMPLETE USAGE DOCS:   SKILL.md in the permission-lifecycle skill directory
# =============================================================================
# Verbose, on-demand report over execution-log.jsonl + settings.json allow list:
#   1. Groups Bash/PowerShell requests by pattern; marks each as [ok] / [NO RULE]
#      / [one-off] against the current allow list.
#      Bash/PowerShell commands whose structure cannot be checked before running
#      ($', $(, backtick, $var, for/while loops, git after a leading "cd X;") are
#      classified per entry as [UNCHECKABLE] first; they never become [NO RULE]
#      and never feed wildcard suggestions. A separate count per pattern category
#      is shown. v1.23.0: any other leading "cd X;" segment is stripped and the
#      rest of the command is judged as usual.
#   2. (v1.4.0) Prints unified wildcard-consolidation suggestions from
#      Get-UnifiedSuggestions (exec-log clusters + existing-rule consolidation).
#
# All heuristics live in lib-analysis.ps1 so this report and the UserPromptSubmit
# reminder hook stay in sync.
#
# v1.21.0: by default only entries after the last audit (watermark.json ts, else
# date) are counted (-All = whole log). Entries whose uncovered segments all match
# accepted-prompts.json are class [accepted] and never resurface. Each open
# pattern is reported by its UNCOVERED SEGMENT, the unit an audit decides on.
#
# Usage: powershell -ExecutionPolicy Bypass -File "...\analyze-execution-log.ps1" [-TopN 25] [-MinCount 5] [-All]

param(
    [int]$TopN = 25,
    [int]$MinCount,  # if omitted, use lib-analysis default
    [switch]$All
)

$SCRIPT_DIR    = $PSScriptRoot
. (Join-Path $SCRIPT_DIR 'lib-analysis.ps1')
$EXEC_LOG      = Join-Path (Get-PLDataDir) 'execution-log.jsonl'
$SETTINGS_FILE = Join-Path $env:USERPROFILE ".claude\settings.json"

if (-not $PSBoundParameters.ContainsKey('MinCount')) {
    $MinCount = $script:PL_SIGNAL_A_MIN_COUNT
}

$since = if ($All) { $null } else { Get-PLWindowStart }
$entries = @(Select-PLEntriesSince -Entries @(Get-ExecEntries -ExecLog $EXEC_LOG) -Since $since)
$windowText = if ($since) { "after $since (last audit; -All for whole log)" } else { 'whole log' }
if ($entries.Count -eq 0) {
    Write-Host "No Bash/PowerShell/Edit/Write entries in window: $windowText"
    exit 0
}
$PROJECT_SETTINGS = @(Get-PLProjectSettingsFiles)
$rules = Get-EffectiveAllowRules -SettingsFile $SETTINGS_FILE -ProjectSettingsFile $PROJECT_SETTINGS
$accepted = @(Get-PLAcceptedPatterns)

# Per-entry [UNCHECKABLE] classification (priority over every other class).
# v1.24.0: entries the PreToolUse hook auto-allowed (auto=allow) did not prompt; they are
# counted separately and leave the [UNCHECKABLE] list.
$autoLogged  = @($entries | Where-Object { $_.auto -eq 'allow' })
$uncheckable = @($entries | Where-Object { $_.auto -ne 'allow' -and (Test-UncheckableEntry -Entry $_) })
$checkable   = @($entries | Where-Object { -not (Test-UncheckableEntry -Entry $_) })
$allGroups = @($checkable | Group-Object { Get-PatternKey -Entry $_ } | Sort-Object Count -Descending)
$groups    = @($allGroups | Select-Object -First $TopN)

# Per-entry class; open entries feed the uncovered-segment tally.
$cntOk = 0; $cntAcc = 0; $cntNoRule = 0; $cntOneOff = 0
$classOf = @{}
$segTally = @{}
foreach ($g in $allGroups) {
    $nOpen = 0
    foreach ($e in $g.Group) {
        $c = Get-PLEntryClass -Entry $e -AllowRules $rules -Accepted $accepted
        if ($c.class -eq 'ok') { $cntOk++ }
        elseif ($c.class -eq 'accepted') { $cntAcc++ }
        else {
            $nOpen++
            foreach ($seg in $c.uncovered) {
                # Tally by stem (first two tokens) so arbitrary-argument segments
                # (python -c "...", powershell -Command '...') aggregate instead of
                # each falling under the threshold as a one-off.
                $s1 = ($seg -replace '[\r\n]+', ' ').Trim()
                $stem = (@($s1 -split '\s+' | Select-Object -First 2) -join ' ')
                $k = "$($e.tool)|$stem"
                if (-not $segTally.ContainsKey($k)) { $segTally[$k] = @{ n = 0; v = @{}; ex = $s1 } }
                $segTally[$k].n++
                $segTally[$k].v[$s1] = 1
            }
        }
    }
    if ($nOpen -eq 0) { $classOf[$g.Name] = 'ok' }
    elseif ($g.Count -ge $MinCount) { $classOf[$g.Name] = 'norule'; $cntNoRule += $nOpen }
    else { $classOf[$g.Name] = 'oneoff'; $cntOneOff += $nOpen }
}

Write-Host ""
Write-Host "=== permission-lifecycle: Execution Log Analysis ==="
Write-Host "Window                        : $windowText"
Write-Host "Entries in window             : $($entries.Count) (min-total gate for auto-analysis: $($script:PL_EXECLOG_MIN_TOTAL))"
Write-Host "Date range                    : $($entries[0].ts) ~ $($entries[-1].ts)"
Write-Host "Recurrence threshold          : $MinCount"
Write-Host "Accepted prompts              : $($accepted.Count) (accepted-prompts.json; list-accepted to show)"
Write-Host "Entries by class              : [ok] $cntOk, [accepted] $cntAcc, [NO RULE] $cntNoRule, [one-off] $cntOneOff, [UNCHECKABLE] $($uncheckable.Count)"
Write-Host "Auto-allowed                  : $($autoLogged.Count) (hook allowed uncheckable-structure commands whose every simple command is covered; see autoallow-log.jsonl)"
Write-Host "Top $TopN patterns:"
Write-Host ""

foreach ($g in $groups) {
    $parts   = $g.Name -split '\|', 2
    $tool    = $parts[0]
    $pattern = if ($parts.Count -gt 1) { $parts[1] -replace '[\r\n]+', ' ' } else { '' }
    $mark = switch ($classOf[$g.Name]) { 'ok' { '[ok]      ' } 'norule' { '[NO RULE] ' } default { '[one-off] ' } }
    Write-Host ("  {0}[{1,4}x] {2} | {3}" -f $mark, $g.Count, $tool, $pattern)
}

Write-Host ""
Write-Host "=== [UNCHECKABLE] Bash/PowerShell commands ($($uncheckable.Count)) ==="
Write-Host "  Claude Code cannot check these before running; no allow rule on the command can stop their prompts."
Write-Host "  They are NOT counted as [NO RULE]. Rewrite them first (SKILL: Command-line patterns to avoid)."
if ($uncheckable.Count -eq 0) {
    Write-Host "  (none)"
} else {
    $why = @{
        'ansi-c-quote' = "`$'...' quoting"
        'cmd-subst'    = '$(...) command substitution'
        'backtick'     = 'backtick command substitution'
        'variable'     = '$variable expansion'
        'loop'         = 'for/while loop on the command line'
        'cd-git'       = 'git after a leading "cd X;" (use git -C <dir>)'
    }
    $byCat = @($uncheckable | Group-Object { @(Get-UncheckableReasons -Cmd ([string]$_.cmd))[0] } | Sort-Object Count -Descending)
    foreach ($c in $byCat) {
        Write-Host ("  [{0,4}x] {1} -- {2}" -f $c.Count, $c.Name, $why[$c.Name])
        $c.Group | Group-Object { Get-PatternKey -Entry $_ } | Sort-Object Count -Descending | Select-Object -First 3 | ForEach-Object {
            Write-Host ("           e.g. [{0}x] {1}" -f $_.Count, ($_.Name -replace '[\r\n]', ' '))
        }
    }
}

# Decision list: every uncovered segment recurring >= MinCount, one line each.
Write-Host ""
$open = @($segTally.GetEnumerator() | Where-Object { $_.Value.n -ge $MinCount } | Sort-Object { $_.Value.n } -Descending)
if ($open.Count -gt 0) {
    Write-Host "=== [NO RULE] uncovered segments to decide ($($open.Count)) ==="
    Write-Host "  Each line is one stem (first two tokens of a simple command) no allow rule covers,"
    Write-Host "  counted over the window, with its distinct-variant count and one example."
    Write-Host "  Decide every line in this run with the SKILL C-3 decision table:"
    Write-Host "  add-rule (fixed CLI/script or exact literal) | accept-pattern (arbitrary-execution stem) | standing to-do (needs a new script)."
    foreach ($o in $open) {
        $ex = $o.Value.ex
        if ($ex.Length -gt 90) { $ex = $ex.Substring(0, 90) + '...' }
        Write-Host ("  [{0,4}x {1,3}v] {2}" -f $o.Value.n, $o.Value.v.Count, $o.Name)
        Write-Host ("               e.g. {0}" -f $ex)
    }
} else {
    Write-Host "=== [NO RULE] uncovered segments to decide (0) ==="
    Write-Host "  No recurring uncovered segment in this window. Nothing to decide."
}

# --- Unified wildcard-consolidation suggestions (v1.4.0) -----------------------
Write-Host ""
Write-Host "=== Wildcard Consolidation Suggestions ==="
Write-Host "  exec-log source   : need >= $($script:PL_WILDCARD_MIN_VARIANTS) distinct variants AND >= $($script:PL_WILDCARD_MIN_TOTAL) total occurrences under same stem"
Write-Host "  existing-rules    : need >= $($script:PL_CONSOLIDATION_MIN_RULES) allow rules sharing a token prefix"
Write-Host ""

$unified = @(Get-UnifiedSuggestions -ExecLog $EXEC_LOG -SettingsFile $SETTINGS_FILE -ProjectSettingsFile $PROJECT_SETTINGS -Since $since)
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
