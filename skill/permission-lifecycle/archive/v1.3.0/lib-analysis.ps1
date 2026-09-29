# lib-analysis.ps1
# =============================================================================
# Shared analysis helpers for the permission-lifecycle SKILL.
# Dot-sourced by:
#   - analyze-execution-log.ps1              (manual/verbose report)
#   - hook-userpromptsubmit-analysis-check.ps1 (per-prompt reminder)
#
# This file DEFINES FUNCTIONS ONLY and has no side effects on load, so it is
# safe to dot-source from a hook. Keeping the pattern <-> allow-rule matching
# heuristic in ONE place stops the hook and the analyzer from drifting apart.
# =============================================================================

# Read execution-log.jsonl and return parsed Bash/PowerShell entries only.
function Get-ExecEntries {
    param([string]$ExecLog)
    if (-not (Test-Path $ExecLog)) { return @() }
    @(Get-Content $ExecLog -Encoding UTF8 |
        Where-Object { $_ } |
        ForEach-Object { try { $_ | ConvertFrom-Json } catch { $null } } |
        Where-Object { $_ -and $_.tool -in @('Bash', 'PowerShell') })
}

# Read the user-level allow rules from settings.json.
function Get-AllowRules {
    param([string]$SettingsFile)
    $rules = @()
    if (Test-Path $SettingsFile) {
        try {
            $s = Get-Content $SettingsFile -Raw -Encoding UTF8 | ConvertFrom-Json
            if ($s.permissions -and $s.permissions.allow) { $rules = @($s.permissions.allow) }
        } catch { }
    }
    return $rules
}

# Stable grouping key for a log entry: "<tool>|<first N chars of cmd>".
function Get-PatternKey {
    param($Entry, [int]$KeyLen = 50)
    $c = if ($Entry.cmd) { [string]$Entry.cmd } else { '' }
    "$($Entry.tool)|$($c.Substring(0, [Math]::Min($KeyLen, $c.Length)))"
}

# TOOL-AWARE, WILDCARD-PRESERVING coverage check (v1.2.1).
# A rule "ToolName(pattern-with-*-wildcards)" matches a command iff:
#   (a) the log entry's tool exactly equals ToolName, AND
#   (b) the raw command matches the pattern under PowerShell's -like semantics
#       (which honors '*' and '?' — the same wildcards Claude Code's matcher uses).
# The previous heuristic (v1.2.0) stripped '*' from rules and did substring
# matching across tools, producing both false positives (cross-tool substring
# hits) and false negatives (wildcard rules like "Bash(powershell*-File*x*)"
# were reduced to a non-matching literal). We check against the RAW command,
# not the truncated pattern key, so long rules whose wildcards land past the
# 50-char key boundary still match correctly.
function Test-CommandCovered {
    param([string]$Cmd, [string]$Tool, [string[]]$AllowRules)
    foreach ($r in $AllowRules) {
        if ($r -notmatch '^([A-Za-z]+)\((.*)\)$') { continue }
        $ruleTool    = $Matches[1]
        $rulePattern = $Matches[2]
        if ($ruleTool -ne $Tool) { continue }
        if ($Cmd -like $rulePattern) { return $true }
    }
    return $false
}

# Legacy wrapper kept for callers that still pass a truncated pattern key.
# NEW callers should use Test-CommandCovered against the raw command instead.
function Test-PatternCovered {
    param([string]$Pattern, [string[]]$AllowRules)
    # Try both Bash and PowerShell (best-effort — this API is lossy because a
    # bare pattern has no tool prefix). Prefer Test-CommandCovered when possible.
    if (Test-CommandCovered -Cmd $Pattern -Tool 'Bash' -AllowRules $AllowRules) { return $true }
    if (Test-CommandCovered -Cmd $Pattern -Tool 'PowerShell' -AllowRules $AllowRules) { return $true }
    return $false
}

# Core signal: command patterns that recur >= MinCount times AND have NO
# matching allow rule. Returns objects {tool; pattern; count}, most frequent
# first. THIS is the honest replacement for the impossible "allow-once count":
# a PreToolUse hook cannot see the allow-once/always choice, so a recurring
# rule-less command is used as the proxy for "repeatedly approved by hand".
#
# v1.2.1: coverage now checks against a SAMPLE RAW COMMAND from the group
# (not the truncated pattern key), using tool-aware wildcard matching.
function Get-RulelessPatterns {
    param(
        [string]$ExecLog,
        [string]$SettingsFile,
        [int]$MinCount = 3,
        [int]$KeyLen = 50
    )
    $entries = Get-ExecEntries -ExecLog $ExecLog
    if ($entries.Count -eq 0) { return @() }
    $rules = Get-AllowRules -SettingsFile $SettingsFile

    $groups = $entries | Group-Object { Get-PatternKey -Entry $_ -KeyLen $KeyLen }

    $result = @()
    foreach ($g in $groups) {
        if ($g.Count -lt $MinCount) { continue }
        $parts   = $g.Name -split '\|', 2
        $tool    = $parts[0]
        $pattern = if ($parts.Count -gt 1) { $parts[1] } else { '' }
        # Use the first raw command in the group as the coverage sample.
        $sampleCmd = [string]$g.Group[0].cmd
        if (Test-CommandCovered -Cmd $sampleCmd -Tool $tool -AllowRules $rules) { continue }
        $result += [PSCustomObject]@{ tool = $tool; pattern = $pattern; count = $g.Count }
    }
    @($result | Sort-Object count -Descending)
}
