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

# Does any allow rule substring-cover this pattern? (heuristic, deliberately
# loose: a rule like Bash(ssh *) covers any "ssh ..." command.)
function Test-PatternCovered {
    param([string]$Pattern, [string[]]$AllowRules)
    foreach ($r in $AllowRules) {
        $ruleCore = $r -replace '^[A-Za-z]+\(', '' -replace '\)$', '' -replace '\*', ''
        if (-not $ruleCore) { continue }
        if ($Pattern -like "*$ruleCore*") { return $true }
        $head = $Pattern.Substring(0, [Math]::Min(20, $Pattern.Length))
        if ($head -and ($ruleCore -like "*$head*")) { return $true }
    }
    return $false
}

# Core signal: command patterns that recur >= MinCount times AND have NO
# matching allow rule. Returns objects {tool; pattern; count}, most frequent
# first. THIS is the honest replacement for the impossible "allow-once count":
# a PreToolUse hook cannot see the allow-once/always choice, so a recurring
# rule-less command is used as the proxy for "repeatedly approved by hand".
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
        if (Test-PatternCovered -Pattern $pattern -AllowRules $rules) { continue }
        $result += [PSCustomObject]@{ tool = $tool; pattern = $pattern; count = $g.Count }
    }
    @($result | Sort-Object count -Descending)
}
