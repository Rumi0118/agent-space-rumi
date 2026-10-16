# lib-analysis.ps1
# =============================================================================
# Shared analysis helpers for the permission-lifecycle SKILL.
# Dot-sourced by:
#   - analyze-execution-log.ps1               (manual/verbose report)
#   - hook-userpromptsubmit-analysis-check.ps1 (per-prompt reminder)
#   - hook-session-start.ps1                  (audit threshold constant only)
#
# This file DEFINES FUNCTIONS + CONSTANTS ONLY and has no side effects on load,
# so it is safe to dot-source from a hook. Keeping the pattern <-> allow-rule
# matching heuristic AND all trigger thresholds in ONE place stops the hook and
# the analyzer from drifting apart.
# =============================================================================

# --- Thresholds (all in one place; tune here) ---------------------------------
# v1.4.0: raised so analysis runs on a meaningful sample size.
$script:PL_RULE_GROWTH_THRESHOLD  = 30   # Hook 1 delta (rule count grew >= this) -> pending-audit.json
$script:PL_EXECLOG_MIN_TOTAL      = 200  # UserPromptSubmit gate: skip analysis until log has >= this many entries
$script:PL_SIGNAL_A_MIN_COUNT     = 5    # Get-RulelessPatterns: pattern must recur >= this to matter
$script:PL_WILDCARD_MIN_VARIANTS  = 5    # Get-WildcardSuggestions: >= this many distinct arg-variants under same stem
$script:PL_WILDCARD_MIN_TOTAL     = 15   # Get-WildcardSuggestions: >= this many total occurrences under same stem
$script:PL_CONSOLIDATION_MIN_RULES = 3   # Get-RuleConsolidation: >= this many existing rules sharing a prefix

# --- Data directory, rule count, scratch filter -------------------------------

# Single resolver for the runtime-data directory (logs, watermark, flags).
# Code lives in the skill dir; data lives here. Never derived from $PSScriptRoot.
# hook-pretooluse-block.ps1 inlines the same rule (no lib load for speed); the
# self-test asserts both agree.
function Get-PLDataDir {
    if ($env:PL_DATA_DIR) { return $env:PL_DATA_DIR }
    return (Join-Path $env:USERPROFILE '.claude\hooks\permission-lifecycle')
}

# Single rule-count definition: user-wide settings.json permissions.allow only.
# Used by update-watermark and the SessionStart hook so they cannot drift.
# Returns the rules array via Get-PLUserRules; the count via Get-PLRuleCount.
function Get-PLUserRules {
    param([string]$SettingsPath)
    if (-not $SettingsPath) { $SettingsPath = Join-Path $env:USERPROFILE '.claude\settings.json' }
    $rules = @()
    if (Test-Path $SettingsPath) {
        $s = Get-Content $SettingsPath -Raw -Encoding UTF8 | ConvertFrom-Json
        if ($s.permissions -and $s.permissions.allow) { $rules = @($s.permissions.allow) }
    }
    return $rules
}

function Get-PLRuleCount {
    param([string]$SettingsPath)
    return @(Get-PLUserRules -SettingsPath $SettingsPath).Count
}

# True when a path/command text points into a scratch location whose entries
# should never become rule candidates: \tmp\, \tmp_*, \scratchpad\, \staging\,
# \.trash\, \Temp\ (forward slashes normalised first).
function Test-PLScratchText {
    param([string]$Text)
    if (-not $Text) { return $false }
    $n = $Text -replace '/', '\'
    return [bool]($n -match '(?i)\\(tmp|scratchpad|staging|\.trash|temp)\\' -or $n -match '(?i)\\tmp_')
}

# --- Log & settings I/O -------------------------------------------------------

# Read execution-log.jsonl and return parsed entries for tools we analyze.
# v1.5.0: Edit/Write added so path-based ruleless patterns show up too.
# Entry shape:
#   Bash/PowerShell : { ts; tool; cmd }
#   Edit/Write      : { ts; tool; file_path }
function Get-ExecEntries {
    param([string]$ExecLog)
    if (-not (Test-Path $ExecLog)) { return @() }
    # Scratch-location entries are dropped here (the single input point for every
    # analysis function), so they never feed any candidate or parent-prefix key.
    @(Get-Content $ExecLog -Encoding UTF8 |
        Where-Object { $_ } |
        ForEach-Object { try { $_ | ConvertFrom-Json } catch { $null } } |
        Where-Object { $_ -and $_.tool -in @('Bash', 'PowerShell', 'Edit', 'Write') } |
        Where-Object {
            $txt = if ($_.tool -in @('Edit', 'Write')) { [string]$_.file_path } else { [string]$_.cmd }
            -not (Test-PLScratchText -Text $txt)
        })
}

# --- Uncheckable command structures -------------------------------------------
# Claude Code cannot check some command structures before running them, so it
# prompts no matter what allow rules exist. These entries must never be
# suggested as allow rules. Returns the reason keys for one Bash/PowerShell
# command, in fixed priority order (first = primary reason); empty = checkable.
#   ansi-c-quote : $'...'            cmd-subst : $(...)       backtick : `...`
#   variable     : $name ${..} $?    loop      : for/while/until ... do
#   cd-git       : leading "cd X;" followed by a git segment (git after a cd
#                  into another directory prompts whatever the rules say)
# Text inside single quotes (other than $'...') is literal and is not scanned.
# v1.23.0: a leading "cd X;" alone is no longer uncheckable; it is stripped by
# Remove-PLLeadingCd and the rest of the command is judged.

# The command with a leading "cd <dir>" segment and its separator removed
# (unchanged when it has none). A cd into a working directory is read-only and
# needs no rule, so audits judge only the rest.
function Remove-PLLeadingCd {
    param([string]$Cmd)
    if (-not $Cmd) { return $Cmd }
    [regex]::Replace($Cmd, '^\s*cd\s+[^;&|\r\n]+?\s*(?:;|&&|\|\||\r?\n)\s*', '')
}

function Get-UncheckableReasons {
    param([string]$Cmd)
    $r = @()
    if (-not $Cmd) { return $r }
    $hasAnsi = $Cmd -match '\$'''
    $t = [regex]::Replace($Cmd, '\$''(?:\\.|[^''\\])*''', '')
    $t = [regex]::Replace($t, '''[^'']*''', '')
    if ($hasAnsi)                          { $r += 'ansi-c-quote' }
    if ($t -match '\$\(')                  { $r += 'cmd-subst' }
    if ($t -match '`')                     { $r += 'backtick' }
    if ($t -match '\$[A-Za-z_?!#@*0-9{]')  { $r += 'variable' }
    if ($t -match '(?:^|[;&|(]\s*)(?:for|while|until)\s[^\r\n]*\bdo\b') { $r += 'loop' }
    $rest = Remove-PLLeadingCd -Cmd $Cmd
    if ($rest -ne $Cmd -and @(Split-CommandSegments -Cmd $rest | Where-Object { $_ -match '^git(\s|$)' }).Count -gt 0) { $r += 'cd-git' }
    return $r
}

# True when the entry is a Bash/PowerShell entry with an uncheckable structure.
function Test-UncheckableEntry {
    param($Entry)
    if (-not $Entry -or $Entry.tool -notin @('Bash', 'PowerShell')) { return $false }
    return (@(Get-UncheckableReasons -Cmd ([string]$Entry.cmd)).Count -gt 0)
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

# v1.18.0: project-level settings files whose allow rules also count as "covered".
# Coverage judgments only; rule WRITES still go to user-wide settings.json (sec. D).
# PL_PROJECT_SETTINGS (os-path-separator-joined list) overrides the default set:
# <cwd>\.claude\settings.local.json and ~\.claude\settings.local.json.
function Get-PLProjectSettingsFiles {
    $list = @()
    if ($env:PL_PROJECT_SETTINGS) {
        $list = @($env:PL_PROJECT_SETTINGS -split ';' | Where-Object { $_ })
    } else {
        $list = @((Join-Path (Get-Location).Path '.claude\settings.local.json'),
                  (Join-Path $env:USERPROFILE '.claude\settings.local.json'))
    }
    @($list | Where-Object { $_ -and (Test-Path $_) } | Select-Object -Unique)
}

# User-wide allow rules plus project-level ones (deduped). A missing or corrupt
# project file contributes nothing; it never throws.
function Get-EffectiveAllowRules {
    param([string]$SettingsFile, [string[]]$ProjectSettingsFile)
    $all = @(Get-AllowRules -SettingsFile $SettingsFile)
    foreach ($f in @($ProjectSettingsFile)) {
        if ($f) { $all += @(Get-AllowRules -SettingsFile $f) }
    }
    @($all | Select-Object -Unique)
}

# Stable grouping key for a log entry.
# Bash/PowerShell : "<tool>|<first N chars of cmd>"  (truncated for grouping)
# Edit/Write      : "<tool>|<full file_path>"        (v1.5.0; NOT truncated,
#                    otherwise distinct files under a common ancestor collapse)
function Get-PatternKey {
    param($Entry, [int]$KeyLen = 50)
    if ($Entry.tool -in @('Edit', 'Write')) {
        $p = if ($Entry.file_path) { [string]$Entry.file_path } else { '' }
        return "$($Entry.tool)|$p"
    }
    $c = if ($Entry.cmd) { [string]$Entry.cmd } else { '' }
    "$($Entry.tool)|$($c.Substring(0, [Math]::Min($KeyLen, $c.Length)))"
}

# Extract the "raw command / path" from an entry, tool-aware.
# Bash/PowerShell : entry.cmd
# Edit/Write      : entry.file_path
function Get-EntryRaw {
    param($Entry)
    if ($Entry.tool -in @('Edit', 'Write')) {
        if ($Entry.file_path) { return [string]$Entry.file_path } else { return '' }
    }
    if ($Entry.cmd) { return [string]$Entry.cmd } else { return '' }
}

# --- Coverage check (tool-aware, wildcard-preserving) -------------------------
# A rule "ToolName(pattern-with-*-wildcards)" matches a command iff:
#   (a) the log entry's tool exactly equals ToolName, AND
#   (b) the raw command matches the pattern under PowerShell's -like semantics
#       (which honors '*' and '?' -- the same wildcards Claude Code's matcher uses).
# Split a command into its simple-command segments the way the permission matcher sees
# them: on ';', '&&', '||', '|' and newline, outside quotes. Everything from the first
# unquoted heredoc marker '<<' on belongs to the heredoc and is NOT split. '&' alone
# (e.g. 2>&1) is not a separator. Empty segments are dropped.
function Split-CommandSegments {
    param([string]$Cmd)
    $segs = New-Object System.Collections.ArrayList
    $cur = New-Object System.Text.StringBuilder
    $inQuote = ''
    $n = $Cmd.Length
    for ($i = 0; $i -lt $n; $i++) {
        $ch = $Cmd[$i]
        if ($inQuote) {
            [void]$cur.Append($ch)
            if ($ch -eq $inQuote) { $inQuote = '' }
            continue
        }
        if ($ch -eq '"' -or $ch -eq "'") { $inQuote = $ch; [void]$cur.Append($ch); continue }
        if ($ch -eq '<' -and ($i + 1) -lt $n -and $Cmd[$i + 1] -eq '<') {
            [void]$cur.Append($Cmd.Substring($i)); break
        }
        $isSep = $false
        if ($ch -eq ';' -or $ch -eq "`n" -or $ch -eq "`r") { $isSep = $true }
        elseif ($ch -eq '|') { $isSep = $true; if (($i + 1) -lt $n -and $Cmd[$i + 1] -eq '|') { $i++ } }
        elseif ($ch -eq '&' -and ($i + 1) -lt $n -and $Cmd[$i + 1] -eq '&') { $isSep = $true; $i++ }
        if ($isSep) {
            $t = $cur.ToString().Trim()
            if ($t.Length -gt 0) { [void]$segs.Add($t) }
            [void]$cur.Clear()
        } else { [void]$cur.Append($ch) }
    }
    $t = $cur.ToString().Trim()
    if ($t.Length -gt 0) { [void]$segs.Add($t) }
    return [string[]]$segs.ToArray()
}

function Test-SegmentCovered {
    param([string]$Cmd, [string]$Tool, [string[]]$AllowRules)
    foreach ($r in $AllowRules) {
        if ($r -notmatch '^([A-Za-z]+)\((.*)\)$') { continue }
        $ruleTool    = $Matches[1]
        $rulePattern = $Matches[2]
        if ($ruleTool -ne $Tool) { continue }
        # A rule with an invalid wildcard (e.g. unbalanced '[') must not abort the analysis.
        try { if ($Cmd -like $rulePattern) { return $true } } catch { }
    }
    return $false
}

# v1.19.0: a compound command is covered only if EVERY segment is covered by some rule
# (the permission matcher checks each simple command separately). A single-segment
# command behaves exactly as before.
function Test-CommandCovered {
    param([string]$Cmd, [string]$Tool, [string[]]$AllowRules)
    $segs = @(Split-CommandSegments -Cmd $Cmd)
    if ($segs.Count -le 1) { return (Test-SegmentCovered -Cmd $Cmd -Tool $Tool -AllowRules $AllowRules) }
    foreach ($seg in $segs) {
        if (-not (Test-SegmentCovered -Cmd $seg -Tool $Tool -AllowRules $AllowRules)) { return $false }
    }
    return $true
}

# Legacy wrapper kept for callers passing a truncated pattern key without tool.
# NEW callers should use Test-CommandCovered against the raw command instead.
function Test-PatternCovered {
    param([string]$Pattern, [string[]]$AllowRules)
    if (Test-CommandCovered -Cmd $Pattern -Tool 'Bash' -AllowRules $AllowRules) { return $true }
    if (Test-CommandCovered -Cmd $Pattern -Tool 'PowerShell' -AllowRules $AllowRules) { return $true }
    return $false
}

# v1.21.0: the segments of a command that no rule covers (empty = covered). This is
# what an audit decides on: one rule or acceptance per uncovered segment, not per
# whole compound command. v1.23.0: a leading "cd <dir>" segment is stripped first.
function Get-UncoveredSegments {
    param([string]$Cmd, [string]$Tool, [string[]]$AllowRules)
    $Cmd = Remove-PLLeadingCd -Cmd $Cmd
    $segs = @(Split-CommandSegments -Cmd $Cmd)
    if ($segs.Count -eq 0) { $segs = @($Cmd) }
    @($segs | Where-Object { -not (Test-SegmentCovered -Cmd $_ -Tool $Tool -AllowRules $AllowRules) })
}

# --- Audit window and accepted prompts (v1.21.0) -------------------------------

# Start of the current audit window: watermark.json "ts" (ISO, local time, same
# format as execution-log "ts"), else its "date", else $null (= whole log).
# Returned as a string; exec-log ts strings compare lexically.
function Get-PLWindowStart {
    param([string]$WatermarkFile)
    if (-not $WatermarkFile) { $WatermarkFile = Join-Path (Get-PLDataDir) 'watermark.json' }
    if (-not (Test-Path $WatermarkFile)) { return $null }
    try { $w = Get-Content $WatermarkFile -Raw -Encoding UTF8 | ConvertFrom-Json } catch { return $null }
    if ($w.ts)   { return [string]$w.ts }
    if ($w.date) { return [string]$w.date }
    return $null
}

# Entries strictly after the window start ($null start = all entries).
function Select-PLEntriesSince {
    param($Entries, [string]$Since)
    if (-not $Since) { return @($Entries) }
    @($Entries | Where-Object { [string]$_.ts -gt $Since })
}

# Accepted prompts: "Tool(pattern)" strings the user chose to keep confirming by
# hand (arbitrary-execution stems). Stored in <data dir>\accepted-prompts.json as
# an array of { rule; reason; date }. Never written to any settings file.
function Get-PLAcceptedFile {
    Join-Path (Get-PLDataDir) 'accepted-prompts.json'
}

function Get-PLAcceptedPatterns {
    param([string]$AcceptedFile)
    if (-not $AcceptedFile) { $AcceptedFile = Get-PLAcceptedFile }
    if (-not (Test-Path $AcceptedFile)) { return @() }
    try { $a = Get-Content $AcceptedFile -Raw -Encoding UTF8 | ConvertFrom-Json } catch { return @() }
    @(@($a) | Where-Object { $_ -and $_.rule -is [string] } | ForEach-Object { [string]$_.rule })
}

# Classify one Bash/PowerShell entry: 'ok' (every segment covered by an allow
# rule), 'accepted' (every uncovered segment matches an accepted prompt) or
# 'open' (at least one segment still needs a decision). Returns
# { class; uncovered } where uncovered lists the still-open segments.
function Get-PLEntryClass {
    param($Entry, [string[]]$AllowRules, [string[]]$Accepted)
    $tool = [string]$Entry.tool
    $unc = @(Get-UncoveredSegments -Cmd (Get-EntryRaw -Entry $Entry) -Tool $tool -AllowRules $AllowRules)
    if ($unc.Count -eq 0) { return [PSCustomObject]@{ class = 'ok'; uncovered = @() } }
    $open = @($unc | Where-Object { -not (Test-SegmentCovered -Cmd $_ -Tool $tool -AllowRules $Accepted) })
    if ($open.Count -eq 0) { return [PSCustomObject]@{ class = 'accepted'; uncovered = @() } }
    [PSCustomObject]@{ class = 'open'; uncovered = $open }
}

# --- Tokenizer ---------------------------------------------------------------
# Split a command string into tokens by whitespace, treating single- and
# double-quoted substrings as ONE token (quotes retained). Empty tokens filtered.
function Split-CommandTokens {
    param([string]$Cmd)
    $tokens = @()
    $current = ''
    $inQuote = ''  # '' | '"' | "'"
    for ($i = 0; $i -lt $Cmd.Length; $i++) {
        $ch = $Cmd[$i]
        if ($inQuote) {
            $current += $ch
            if ($ch -eq $inQuote) { $inQuote = '' }
        } elseif ($ch -eq '"' -or $ch -eq "'") {
            $current += $ch
            $inQuote = $ch
        } elseif ($ch -eq ' ' -or $ch -eq "`t") {
            if ($current.Length -gt 0) { $tokens += $current; $current = '' }
        } else {
            $current += $ch
        }
    }
    if ($current.Length -gt 0) { $tokens += $current }
    return ,$tokens
}

# --- Signal A: ruleless recurring patterns -----------------------------------
# Patterns that recur >= MinCount times AND have NO matching allow rule.
# Returns objects {tool; pattern; count}, most frequent first.
# NOT an "allow-once counter" -- a PreToolUse hook cannot see the allow-once
# choice; this is the closest observable proxy for "repeatedly approved by hand".
function Get-RulelessPatterns {
    param(
        [string]$ExecLog,
        [string]$SettingsFile,
        [string[]]$ProjectSettingsFile,
        [int]$MinCount = $script:PL_SIGNAL_A_MIN_COUNT,
        [int]$KeyLen = 50,
        [string]$Since
    )
    $entries = @(Get-ExecEntries -ExecLog $ExecLog | Where-Object { -not (Test-UncheckableEntry -Entry $_) })
    $entries = @(Select-PLEntriesSince -Entries $entries -Since $Since)
    if ($entries.Count -eq 0) { return @() }
    $rules = Get-EffectiveAllowRules -SettingsFile $SettingsFile -ProjectSettingsFile $ProjectSettingsFile
    $accepted = @(Get-PLAcceptedPatterns)

    $groups = $entries | Group-Object { Get-PatternKey -Entry $_ -KeyLen $KeyLen }

    $result = @()
    foreach ($g in $groups) {
        if ($g.Count -lt $MinCount) { continue }
        $parts   = $g.Name -split '\|', 2
        $tool    = $parts[0]
        $pattern = if ($parts.Count -gt 1) { $parts[1] } else { '' }
        # v1.5.0: extract sample raw command/path tool-aware
        if ((Get-PLEntryClass -Entry $g.Group[0] -AllowRules $rules -Accepted $accepted).class -ne 'open') { continue }
        $result += [PSCustomObject]@{ tool = $tool; pattern = $pattern; count = $g.Count }
    }
    @($result | Sort-Object count -Descending)
}

# --- Source A: wildcard suggestions from execution-log ------------------------
# For each log entry, generate all (tool, first-K-tokens) prefix keys and count
# how many DISTINCT trailing-token strings appear under each prefix. If a prefix
# accumulates >= MinVariants distinct suffixes AND >= MinTotal total occurrences,
# suggest "Tool(prefix *)".
#
# Post-filter:
#   * Skip candidates whose sample command is already covered by an allow rule.
#   * Dedup: prefer the LONGEST qualifying prefix (most specific / safest rule).
#     If a longer prefix qualifies, any shorter prefix that is a strict prefix of
#     the longer one is dropped -- it's broader and would subsume the safer rule.
function Get-WildcardSuggestions {
    param(
        [string]$ExecLog,
        [string]$SettingsFile,
        [string[]]$ProjectSettingsFile,
        [int]$MinVariants = $script:PL_WILDCARD_MIN_VARIANTS,
        [int]$MinTotal    = $script:PL_WILDCARD_MIN_TOTAL,
        [string]$Since
    )
    $entries = @(Get-ExecEntries -ExecLog $ExecLog | Where-Object { -not (Test-UncheckableEntry -Entry $_) })
    $entries = @(Select-PLEntriesSince -Entries $entries -Since $Since)
    if ($entries.Count -eq 0) { return @() }
    # v1.5.0: wildcard suggestions apply ONLY to command-shaped tools.
    # Edit/Write paths use `\` separators (not whitespace) so the token-based
    # stem-grouping doesn't apply. Their surfacing goes through the
    # Get-RulelessPatterns fallback list instead.
    $entries = @($entries | Where-Object { $_.tool -in @('Bash', 'PowerShell') })
    if ($entries.Count -eq 0) { return @() }
    $rules = Get-EffectiveAllowRules -SettingsFile $SettingsFile -ProjectSettingsFile $ProjectSettingsFile
    # v1.21.0: accepted prompts count as covered here, so an accepted stem is never re-suggested.
    $rules = @($rules) + @(Get-PLAcceptedPatterns)

    $map = @{}
    foreach ($e in $entries) {
        $tool = [string]$e.tool
        # v1.23.0: never suggest a "cd" wildcard; cluster on the rest of the command.
        $cmd  = Remove-PLLeadingCd -Cmd ([string]$e.cmd)
        if (-not $cmd) { continue }
        $tokens = Split-CommandTokens -Cmd $cmd
        if ($tokens.Count -lt 2) { continue }
        $upperK = $tokens.Count - 1
        for ($k = 1; $k -le $upperK; $k++) {
            $prefix = ($tokens[0..($k-1)]) -join ' '
            $suffix = ($tokens[$k..($tokens.Count-1)]) -join ' '
            $key = "$tool|$prefix"
            if (-not $map.ContainsKey($key)) {
                $map[$key] = @{
                    tool = $tool
                    prefix = $prefix
                    prefixTokenCount = $k
                    totalCount = 0
                    suffixes = @{}
                    sampleCmd = $cmd
                }
            }
            $map[$key].totalCount++
            $map[$key].suffixes[$suffix] = $true
        }
    }

    $candidates = @()
    foreach ($v in $map.Values) {
        if ($v.totalCount -lt $MinTotal) { continue }
        if ($v.suffixes.Count -lt $MinVariants) { continue }
        if (Test-CommandCovered -Cmd $v.sampleCmd -Tool $v.tool -AllowRules $rules) { continue }
        $candidates += [PSCustomObject]@{
            tool             = $v.tool
            prefix           = $v.prefix
            prefixTokenCount = $v.prefixTokenCount
            totalCount       = $v.totalCount
            distinctVariants = $v.suffixes.Count
            suggestedRule    = "$($v.tool)($($v.prefix) *)"
            sampleCmd        = $v.sampleCmd
        }
    }

    # Dedup: prefer longer (more specific) prefix.
    # Sort DESC by prefix length; keep a candidate only if no already-kept candidate
    # has a prefix strictly extending this one's prefix. If a kept candidate has
    # prefix that starts with (this.prefix + ' '), the current one is broader and
    # dropped.
    $candidates = @($candidates | Sort-Object prefixTokenCount -Descending)
    $kept = @()
    foreach ($c in $candidates) {
        $isBroaderOfKept = $false
        foreach ($k in $kept) {
            if ($c.tool -eq $k.tool -and $k.prefix.StartsWith($c.prefix + ' ')) {
                $isBroaderOfKept = $true; break
            }
        }
        if (-not $isBroaderOfKept) { $kept += $c }
    }
    @($kept | Sort-Object totalCount -Descending)
}

# --- Source B: consolidation of existing allow rules --------------------------
# For each rule in settings.json allow list, tokenize the pattern and record
# (tool, first-K-tokens) prefix keys. If >= MinRules distinct existing rules
# share a prefix, suggest collapsing them into "Tool(prefix *)".
#
# Post-filter:
#   * Skip if the suggested wildcard rule already exists literally.
#   * Skip prefixes ending in '*' (already a wildcard).
#   * Dedup: prefer LONGER prefix (more specific consolidation).
function Get-RuleConsolidation {
    param(
        [string]$SettingsFile,
        [string[]]$Rules,
        [int]$MinRules = $script:PL_CONSOLIDATION_MIN_RULES
    )
    # -Rules takes an in-memory array directly (e.g. rules already read from a
    # project-level file via text-surgery elsewhere); when omitted, falls back
    # to the original -SettingsFile behavior unchanged.
    $rules = if ($PSBoundParameters.ContainsKey('Rules')) { @($Rules) } else { Get-AllowRules -SettingsFile $SettingsFile }
    if ($rules.Count -eq 0) { return @() }

    $parsed = @()
    foreach ($r in $rules) {
        if ($r -notmatch '^([A-Za-z]+)\((.*)\)$') { continue }
        $tokens = Split-CommandTokens -Cmd $Matches[2]
        if ($tokens.Count -eq 0) { continue }
        $parsed += [PSCustomObject]@{
            raw = $r; tool = $Matches[1]; pattern = $Matches[2]; tokens = $tokens
        }
    }

    $map = @{}
    foreach ($p in $parsed) {
        if ($p.tokens.Count -lt 2) { continue }
        # Skip rule if its FIRST token is already '*' or contains only wildcards.
        if ($p.tokens[0] -eq '*') { continue }
        $upperK = [Math]::Min($p.tokens.Count - 1, 4)
        for ($k = 1; $k -le $upperK; $k++) {
            $prefix = ($p.tokens[0..($k-1)]) -join ' '
            # Skip if the prefix itself already ends with a wildcard token.
            if ($p.tokens[$k-1] -eq '*') { continue }
            $key = "$($p.tool)|$prefix"
            if (-not $map.ContainsKey($key)) { $map[$key] = @() }
            $map[$key] += $p
        }
    }

    $candidates = @()
    foreach ($k in $map.Keys) {
        $groupRules = @($map[$k])
        # De-dup rules by .raw in case a rule contributed to multiple prefix depths
        $distinctRawRules = @($groupRules | Select-Object -ExpandProperty raw -Unique)
        if ($distinctRawRules.Count -lt $MinRules) { continue }
        $parts = $k -split '\|', 2
        $tool = $parts[0]
        $prefix = $parts[1]
        $suggestedRule = "$tool($prefix *)"
        if ($rules -contains $suggestedRule) { continue }
        $candidates += [PSCustomObject]@{
            tool               = $tool
            prefix             = $prefix
            prefixTokenCount   = ($prefix -split ' ').Count
            existingRules      = $distinctRawRules
            existingRuleCount  = $distinctRawRules.Count
            suggestedRule      = $suggestedRule
        }
    }

    $candidates = @($candidates | Sort-Object prefixTokenCount -Descending)
    $kept = @()
    foreach ($c in $candidates) {
        $isBroaderOfKept = $false
        foreach ($k in $kept) {
            if ($c.tool -eq $k.tool -and $k.prefix.StartsWith($c.prefix + ' ')) {
                $isBroaderOfKept = $true; break
            }
        }
        if (-not $isBroaderOfKept) { $kept += $c }
    }
    @($kept | Sort-Object existingRuleCount -Descending)
}

# --- Edit/Write path-cluster suggestions (v1.5.1) ----------------------------
# Fills the "temp file pattern gap" v1.5.0 left open: when every Edit/Write hit
# uses a distinct filename (session-id scratchpad, timestamped reports, tmpXYZ.txt),
# Get-RulelessPatterns groups by full path so each hit stays under MinCount and
# never surfaces.
#
# For each Edit/Write entry, generates ancestor-prefix candidate keys from the
# direct parent all the way up to the drive root:
#   C:\A\B\C\file.ext ->  C:\A\B\C\*.ext   (leaf-level, extension-aware)
#                          C:\A\B\C\**
#                          C:\A\B\**
#                          C:\A\**
#                          C:\**
# Each candidate accumulates totalCount and distinctPaths. A candidate qualifies iff:
#   totalCount >= MinCount AND distinctPaths >= MinDistinctPaths (default 2 --
#   single-file churn is Get-RulelessPatterns' job, don't double-report).
#
# Dedup: prefer the LONGEST-prefix qualifying candidate. If a longer candidate
# already covers the same paths, shorter (broader) candidates that are strict
# prefixes are dropped.
#
# Extension-specific vs recursive at same prefix: if `<pre>\*.<ext>` and
# `<pre>\**` have identical totalCount they cover the same paths -- keep the
# ext-specific (more precise). Otherwise both surface.
#
# Destructive annotation: system-path coverage only (C:\Windows / Program Files /
# ProgramData) per v1.5.1 design; user-home and network drives NOT flagged.
function Get-EditWritePathClusters {
    param(
        [string]$ExecLog,
        [string]$SettingsFile,
        [string[]]$ProjectSettingsFile,
        [int]$MinCount        = $script:PL_SIGNAL_A_MIN_COUNT,
        [int]$MinDistinctPaths = 2
    )
    $entries = @(Get-ExecEntries -ExecLog $ExecLog | Where-Object { $_.tool -in @('Edit', 'Write') })
    if ($entries.Count -eq 0) { return @() }
    $rules = Get-EffectiveAllowRules -SettingsFile $SettingsFile -ProjectSettingsFile $ProjectSettingsFile

    # $map[key] = @{ tool; pattern; suggestedRule; totalCount; distinctPaths (set) }
    $map = @{}
    foreach ($e in $entries) {
        $tool = [string]$e.tool
        $path = [string]$e.file_path
        if (-not $path) { continue }
        $norm = ($path -replace '/', '\').TrimEnd('\')
        $segs = @(($norm -split '\\') | Where-Object { $_.Length -gt 0 })
        if ($segs.Count -lt 2) { continue }  # need drive + at least one dir

        # Leaf extension (may be empty for "Makefile"-style files)
        $leaf = $segs[-1]
        $ext = ''
        $dotIdx = $leaf.LastIndexOf('.')
        if ($dotIdx -gt 0 -and $dotIdx -lt $leaf.Length - 1) {
            $ext = $leaf.Substring($dotIdx)  # ".txt" etc.
        }
        $parentCount = $segs.Count - 1

        # Emit candidates from direct-parent up to drive root
        $emit = {
            param([string]$Pattern)
            $k = "$tool|$Pattern"
            if (-not $map.ContainsKey($k)) {
                $map[$k] = @{
                    tool          = $tool
                    pattern       = $Pattern
                    suggestedRule = "$tool($Pattern)"
                    totalCount    = 0
                    distinctPaths = @{}
                }
            }
            $map[$k].totalCount++
            $map[$k].distinctPaths[$path] = $true
        }
        for ($lvl = $parentCount; $lvl -ge 1; $lvl--) {
            $prefix = ($segs[0..($lvl - 1)] -join '\')
            if ($lvl -eq $parentCount -and $ext) {
                & $emit "$prefix\*$ext"
            }
            & $emit "$prefix\**"
        }
    }

    # Filter by thresholds + rule coverage
    $candidates = @()
    foreach ($v in $map.Values) {
        if ($v.totalCount -lt $MinCount) { continue }
        if ($v.distinctPaths.Count -lt $MinDistinctPaths) { continue }
        $samplePath = ($v.distinctPaths.Keys | Select-Object -First 1)
        if (Test-CommandCovered -Cmd $samplePath -Tool $v.tool -AllowRules $rules) { continue }

        # prefixDepth = number of concrete (non-wildcard) segments before the wildcard tail
        $prefixDepth = @(($v.pattern -split '\\') | Where-Object { $_ -and $_ -notmatch '^\*' }).Count

        # Destructive annotation: system paths only.
        # Bidirectional: annotate if either
        #   (a) rule prefix is strictly under sp (e.g. Write(C:\Windows\System32\**)), OR
        #   (b) rule pattern is broad enough to cover sp (e.g. Write(C:\**))
        $destructiveCovered = @()
        $prefixNoStar = $v.pattern -replace '\\\*.*$', ''
        foreach ($sp in @('C:\Windows', 'C:\Program Files', 'C:\ProgramData')) {
            $covers = $false
            if ($prefixNoStar.StartsWith("$sp\", [System.StringComparison]::OrdinalIgnoreCase) -or
                $prefixNoStar.Equals($sp, [System.StringComparison]::OrdinalIgnoreCase)) {
                $covers = $true
            } elseif (("$sp\probe.txt") -like $v.pattern) {
                $covers = $true
            }
            if ($covers) { $destructiveCovered += $sp }
        }

        $candidates += [PSCustomObject]@{
            tool              = $v.tool
            pattern           = $v.pattern
            suggestedRule     = $v.suggestedRule
            totalCount        = $v.totalCount
            distinctPaths     = $v.distinctPaths.Count
            samplePaths       = @($v.distinctPaths.Keys | Select-Object -First 3)
            prefixDepth       = $prefixDepth
            coversDestructive = $destructiveCovered
        }
    }

    # Dedup: longest prefix wins. If kept candidate's prefix extends this one's
    # prefix, current is broader -> drop. Additionally: at same prefix, prefer
    # `*.ext` over `**` when they have identical totalCount (same coverage).
    $candidates = @($candidates | Sort-Object -Property prefixDepth,totalCount -Descending)
    $kept = @()
    foreach ($c in $candidates) {
        # Extract prefix (everything before the wildcard tail)
        $cPrefix = $c.pattern -replace '\\\*.*$', ''
        $drop = $false
        foreach ($k in $kept) {
            if ($c.tool -ne $k.tool) { continue }
            $kPrefix = $k.pattern -replace '\\\*.*$', ''
            # Case 1: kept extends current -> current is broader, drop
            if ($kPrefix -ne $cPrefix -and $kPrefix.StartsWith($cPrefix + '\')) {
                $drop = $true; break
            }
            # Case 2: same prefix, same totalCount -> keep whichever came first
            # (sorting put *.ext BEFORE ** at equal depth because sort is stable
            # and ext-specific was emitted first). Simpler: if same prefix and
            # kept.totalCount == current.totalCount, drop current.
            if ($kPrefix -eq $cPrefix -and $k.totalCount -eq $c.totalCount) {
                $drop = $true; break
            }
        }
        if (-not $drop) { $kept += $c }
    }
    @($kept | Sort-Object totalCount -Descending)
}

# --- Unified suggestions (Source A + Source B, merged) ------------------------
# Merges Get-WildcardSuggestions and Get-RuleConsolidation by suggestedRule.
# Adds a risk annotation: does the suggested wildcard match any known
# destructive command pattern? (These are STILL blocked by hook-pretooluse-block,
# but the annotation makes the interaction explicit for the user's review.)
function Get-UnifiedSuggestions {
    param(
        [string]$ExecLog,
        [string]$SettingsFile,
        [string[]]$ProjectSettingsFile,
        [int]$MinVariants     = $script:PL_WILDCARD_MIN_VARIANTS,
        [int]$MinTotal        = $script:PL_WILDCARD_MIN_TOTAL,
        [int]$MinExistingRules = $script:PL_CONSOLIDATION_MIN_RULES,
        [string]$Since
    )
    $sourceA = @(Get-WildcardSuggestions -ExecLog $ExecLog -SettingsFile $SettingsFile -ProjectSettingsFile $ProjectSettingsFile `
                    -MinVariants $MinVariants -MinTotal $MinTotal -Since $Since)
    $sourceB = @(Get-RuleConsolidation -SettingsFile $SettingsFile -MinRules $MinExistingRules)

    $byRule = [ordered]@{}
    foreach ($a in $sourceA) {
        $byRule[$a.suggestedRule] = [PSCustomObject]@{
            suggestedRule       = $a.suggestedRule
            sources             = @('exec-log')
            execLogTotalCount   = $a.totalCount
            execLogVariants     = $a.distinctVariants
            existingRules       = @()
            existingRuleCount   = 0
            sampleCmd           = $a.sampleCmd
        }
    }
    foreach ($b in $sourceB) {
        if ($byRule.Contains($b.suggestedRule)) {
            $byRule[$b.suggestedRule].sources += 'existing-rules'
            $byRule[$b.suggestedRule].existingRules = $b.existingRules
            $byRule[$b.suggestedRule].existingRuleCount = $b.existingRuleCount
        } else {
            $byRule[$b.suggestedRule] = [PSCustomObject]@{
                suggestedRule     = $b.suggestedRule
                sources           = @('existing-rules')
                execLogTotalCount = 0
                execLogVariants   = 0
                existingRules     = $b.existingRules
                existingRuleCount = $b.existingRuleCount
                sampleCmd         = ''
            }
        }
    }

    # Risk annotation: does the suggested wildcard cover destructive patterns?
    # Note: these are also blocked at PreToolUse (Sec.B) -- annotation is for user context.
    #
    # v1.7.0 clarification: this array is PURE AUDIT ANNOTATION only. It does NOT
    # sync with the destructive-whitelist mechanism in hook-pretooluse-block.ps1
    # (Sec.B-1). The hook's `$Whitelist` array (canonical source for what escapes
    # hard-deny) lives in the hook script and is intentionally separate -- that
    # is a behaviour list; this is a visual risk indicator for Get-UnifiedSuggestions.
    $destructive = @(
        'rm -rf *', 'rm -r *', 'del /f *', 'del /s *', 'rmdir /s *',
        'git reset --hard*', 'git restore .*', 'git checkout -- *',
        'git clean -f*', 'git clean -df*',
        'git push --force*', 'git push -f*', 'git branch -D *'
    )
    $result = @()
    foreach ($k in $byRule.Keys) {
        $item = $byRule[$k]
        $covered = @()
        if ($item.suggestedRule -match '^([A-Za-z]+)\((.*)\)$') {
            $rulePattern = $Matches[2]
            foreach ($dp in $destructive) {
                if ($dp -like $rulePattern) { $covered += $dp }
            }
        }
        $item | Add-Member -MemberType NoteProperty -Name 'coversDestructive' -Value $covered -Force
        $result += $item
    }

    # Sort: rules that appear in BOTH sources first (strongest evidence),
    # then by (execLogTotalCount + existingRuleCount*3) as a rough impact score.
    @($result | Sort-Object `
        @{Expression={$_.sources.Count}; Descending=$true}, `
        @{Expression={$_.execLogTotalCount + $_.existingRuleCount * 3}; Descending=$true})
}
