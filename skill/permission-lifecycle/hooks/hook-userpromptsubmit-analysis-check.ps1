# hook-userpromptsubmit-analysis-check.ps1
# =============================================================================
# COMPLETE USAGE DOCS:   C:\Users\Synology\.claude\skills\permission-lifecycle\SKILL.md
# =============================================================================
# Fires on UserPromptSubmit. At most ONCE PER DAY, if any signal fires, injects
# a message asking Claude to update the permission-lifecycle-audit project's
# STATE.md (asset-set project kind, overwrite-in-place, not TODO accumulation).
#
# SIGNALS:
#   Signal A: unified wildcard-consolidation suggestions (v1.4.0).
#             Sources merged in lib-analysis Get-UnifiedSuggestions:
#               * exec-log     -- ruleless commands clustering into a wildcard
#               * existing-rules -- >= N literal rules sharing a prefix
#             Falls back to individual ruleless patterns from
#             Get-RulelessPatterns if no wildcard candidates surface.
#   Signal B: rule-count delta from watermark >= threshold (marker written by
#             hook-session-start.ps1 -> pending-audit.json).
#
# WHY THIS IS NOT AN "ALLOW-ONCE COUNTER":
#   A PreToolUse hook runs BEFORE the permission prompt, so no hook can ever
#   see whether the user pressed "allow once" vs "always allow". The honest
#   proxy is "a command that keeps recurring but has no static allow rule".
#
# GATES (cheap -> expensive):
#   1. Daily flag             : already reminded today -> exit.
#   2. Exec-log growth gate   : log hasn't grown since last check -> skip
#                               Signal A analysis but still check Signal B.
#   3. Exec-log MIN-TOTAL gate (v1.4.0) : if the log has fewer than
#                               PL_EXECLOG_MIN_TOTAL entries total, sample is
#                               too small to draw wildcard conclusions -> skip
#                               Signal A entirely (Signal B still runs).
#   4. Full unified-suggestion analysis via lib-analysis.
#
# Fails silently (exit 0) on any error so a broken hook never blocks sessions.

$ErrorActionPreference = 'Stop'

# Code: lib lives in ..\script (sibling of this hooks dir). Data: Get-PLDataDir.
$LIB           = Join-Path (Split-Path $PSScriptRoot -Parent) 'script\lib-analysis.ps1'
try { . $LIB; $DATA_DIR = Get-PLDataDir } catch { exit 0 }
$EXEC_LOG      = "$DATA_DIR\execution-log.jsonl"
$SETTINGS_FILE = "$env:USERPROFILE\.claude\settings.json"
try { $PROJECT_SETTINGS = @(Get-PLProjectSettingsFiles) } catch { $PROJECT_SETTINGS = @() }
$STATE_FILE    = "$DATA_DIR\analysis-check-state.json"
$PENDING_FILE  = "$DATA_DIR\pending-audit.json"
$TODAY         = (Get-Date).ToString('yyyy-MM-dd')
$FLAG_FILE     = "$DATA_DIR\analysis-reminded-$TODAY.flag"

try {
    # Gate 1: don't nag more than once per day (covers both signals)
    if (Test-Path $FLAG_FILE) { exit 0 }

    $sections = @()

    # --- Signal A: unified wildcard-consolidation suggestions --------------
    if (Test-Path $EXEC_LOG) {
        $currentLines = (Get-Content $EXEC_LOG -Encoding UTF8 | Measure-Object -Line).Lines

        # Gate 2: skip pattern analysis unless the log grew since last check.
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

        # Gate 3 (v1.4.0): require minimum total exec-log size before analyzing.
        # Under this bar the sample is too small to draw wildcard conclusions.
        $hasEnoughSamples = ($currentLines -ge $script:PL_EXECLOG_MIN_TOTAL)

        if (($currentLines -gt $lastLines) -and $hasEnoughSamples) {
            # (v1.5.1) Path clusters for Edit/Write (temp file pattern gap) --
            # independent of the Bash/PowerShell wildcard suggestions below.
            $pathClusters = @(Get-EditWritePathClusters -ExecLog $EXEC_LOG -SettingsFile $SETTINGS_FILE -ProjectSettingsFile $PROJECT_SETTINGS)
            if ($pathClusters.Count -gt 0) {
                $lines = @()
                foreach ($c in ($pathClusters | Select-Object -First 5)) {
                    $tag = " [$($c.totalCount)x/$($c.distinctPaths) files]"
                    $lines += "    - $($c.suggestedRule)$tag"
                    if ($c.samplePaths -and $c.samplePaths.Count -gt 0) {
                        $preview = ($c.samplePaths | Select-Object -First 2) -join ' , '
                        $lines += "        e.g. $preview"
                    }
                    if ($c.coversDestructive -and $c.coversDestructive.Count -gt 0) {
                        $lines += "        (covers system path(s): $($c.coversDestructive -join ', ') -- Write to those blocked by PreToolUse hard-deny)"
                    }
                }
                $body  = "Signal A (Edit/Write path clusters, v1.5.1): file operations churning under a common directory.`n"
                $body += "Threshold: total >= $($script:PL_SIGNAL_A_MIN_COUNT) AND distinct paths >= 2 (single-file churn is reported separately below).`n"
                $body += "Candidates:`n"
                $body += ($lines -join "`n")
                $sections += "  STATE entry: permission-lifecycle - $($pathClusters.Count) Edit/Write path cluster(s)`n    Body:`n$body"
            }

            $unified = @(Get-UnifiedSuggestions -ExecLog $EXEC_LOG -SettingsFile $SETTINGS_FILE -ProjectSettingsFile $PROJECT_SETTINGS -Since (Get-PLWindowStart))

            if ($unified.Count -gt 0) {
                $lines = @()
                foreach ($u in ($unified | Select-Object -First 5)) {
                    $srcStr = ($u.sources -join '+')
                    $tag = ''
                    if ($u.execLogTotalCount -gt 0) { $tag += " [log:$($u.execLogTotalCount)x/$($u.execLogVariants)v]" }
                    if ($u.existingRuleCount -gt 0) { $tag += " [rules:$($u.existingRuleCount)]" }
                    $riskNote = ''
                    if ($u.coversDestructive -and $u.coversDestructive.Count -gt 0) {
                        $riskNote = "  (also matches destructive pattern(s): $($u.coversDestructive -join ', ') -- still blocked by PreToolUse hard-deny)"
                    }
                    $lines += "    - $($u.suggestedRule)  [$srcStr]$tag"
                    if ($u.existingRules -and $u.existingRules.Count -gt 0) {
                        $lines += "        replaces: $($u.existingRules -join ', ')"
                    }
                    if ($riskNote) { $lines += $riskNote }
                }
                $body  = "Signal A: unified wildcard-consolidation suggestions.`n"
                $body += "Merge sources: exec-log (>= $($script:PL_WILDCARD_MIN_VARIANTS) variants, "
                $body += ">= $($script:PL_WILDCARD_MIN_TOTAL) total) + existing-rules (>= $($script:PL_CONSOLIDATION_MIN_RULES) rules sharing prefix).`n"
                $body += "Top suggestions:`n"
                $body += ($lines -join "`n")
                $sections += "  STATE entry: permission-lifecycle - $($unified.Count) wildcard consolidation candidate(s)`n    Body:`n$body"
            } else {
                # Fallback: no wildcard clusters, but individual ruleless patterns may still exist.
                $patterns = @(Get-RulelessPatterns -ExecLog $EXEC_LOG -SettingsFile $SETTINGS_FILE -ProjectSettingsFile $PROJECT_SETTINGS -Since (Get-PLWindowStart))
                if ($patterns.Count -gt 0) {
                    $lines = $patterns | Select-Object -First 5 | ForEach-Object {
                        "    - [$($_.count)x] $($_.tool) | $($_.pattern)"
                    }
                    $body  = "Signal A (fallback): individual ruleless recurring patterns (no wildcard cluster).`n"
                    $body += "Consider adding an allow rule for each, or wrapping in a work-script.`n"
                    $body += "Top patterns:`n"
                    $body += ($lines -join "`n")
                    $sections += "  STATE entry: permission-lifecycle - $($patterns.Count) ruleless recurring pattern(s)`n    Body:`n$body"
                }
            }
        }
    }

    # --- Signal B: audit-delta marker from hook-session-start --------------
    if (Test-Path $PENDING_FILE) {
        try {
            $p = Get-Content $PENDING_FILE -Raw -Encoding UTF8 | ConvertFrom-Json
            $body  = "Signal B: allow rule count grew past watermark.`n"
            $body += "Current: $($p.currentCount) | Watermark: $($p.watermark) | Delta: $($p.delta) (threshold: $($p.threshold))`n"
            $body += "Load permission-lifecycle SKILL Section C -> run audit flow -> update watermark.json.`n"
            $body += "After adding this TODO, DELETE $PENDING_FILE so the next SessionStart can re-mark if still over threshold."
            $sections += "  STATE entry: permission-lifecycle audit -- delta $($p.delta) new rules (total: $($p.currentCount))`n    Body:`n$body"
        } catch { }
    }

    if ($sections.Count -eq 0) { exit 0 }

    # --- Compose and emit ---
    $msg  = "[permission-lifecycle] Detected rule-hygiene issues. Please update permission-lifecycle-audit/STATE.md with the following item(s):`n`n"
    $msg += ($sections -join "`n`n")
    $msg += "`n`nAfter adding, no further reminders today (daily flag set)."

    "" | Set-Content $FLAG_FILE -Encoding UTF8
    Write-Output $msg

} catch {
    exit 0
}
