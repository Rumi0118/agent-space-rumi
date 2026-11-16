# permission-lifecycle-clean.ps1
# =============================================================================
# COMPLETE USAGE DOCS: <permission-lifecycle-hook-script>\..\..\skills\permission-lifecycle\SKILL.md Sec.C-3
# =============================================================================
# Unified CLI entry for permission-lifecycle rule-audit operations.
# Introduced in v1.8.0 to consolidate the ad-hoc Get-Content / Set-Content /
# Remove-Item snippets that used to live inline in SKILL.md Sec.C-3 into a single
# testable script with a -Action verb interface (asset-* family convention).
#
# This script does NOT run as a hook -- it is invoked manually by Claude (or a
# user) during rule-audit workflow. Failure exits non-zero (unlike hooks which
# silently exit 0). All mutating actions support -DryRun.
#
# Actions:
#   permission-lifecycle-clean.ps1 -Action rule-log-tail [-Last N]
#   permission-lifecycle-clean.ps1 -Action list-stale [-Since N]
#   permission-lifecycle-clean.ps1 -Action analyze [-TopN N] [-MinCount N] [-All]
#   permission-lifecycle-clean.ps1 -Action update-watermark [-DryRun]
#   permission-lifecycle-clean.ps1 -Action clear-audit-flag [-DryRun]
#   permission-lifecycle-clean.ps1 -Action whitelist-log-tail [-Last N]
#   permission-lifecycle-clean.ps1 -Action whitelist-log-groups
#   permission-lifecycle-clean.ps1 -Action deny-log-tail [-Last N]
#   permission-lifecycle-clean.ps1 -Action remove-rule -Rule "<rule>" [-DryRun]
#   permission-lifecycle-clean.ps1 -Action add-rule    -Rule "<rule>" [-DryRun]
#   permission-lifecycle-clean.ps1 -Action clean-project-rules -ProjectSettingsPath "<path>" [-DryRun]
#   permission-lifecycle-clean.ps1 -Action accept-pattern -Rule "<Tool(pattern)>" [-Reason "<why>"] [-DryRun]
#   permission-lifecycle-clean.ps1 -Action list-accepted
#
# Design decisions:
# - Code locates its sibling lib via $PSScriptRoot; log/state files live in the
#   data dir from Get-PLDataDir (PL_DATA_DIR, else ~/.claude/hooks/permission-lifecycle).
# - Only touches user-wide ~/.claude/settings.json (permission-lifecycle Sec.D
#   direction: never write project-level rules from audit flow).
# - remove-rule / add-rule ONLY act on `permissions.allow`. `permissions.deny`
#   and other keys are untouched.
# - Uses ConvertTo-Json -Depth 20 to preserve nested structures in settings.json.
# - clean-project-rules is the ONE exception that touches a project-level
#   settings.local.json path (via -ProjectSettingsPath). It stays Sec.D-compliant
#   because it only ever REMOVES rules from that file (corrupted / already
#   covered by a user-wide rule) -- consistent with Sec.D's existing "stale
#   rules: remove from both" precedent. Consolidation suggestions are
#   report-only and never written back to the project-level file; applying a
#   suggestion requires a separate manual `add-rule` against the user-wide
#   settings.json. It parses `permissions.allow` via targeted regex text-surgery
#   (never a full-document ConvertFrom-Json) because PowerShell 5.1's
#   ConvertFrom-Json is known to throw on some real-world project-level
#   settings.local.json files that Node's JSON.parse accepts without issue
#   (decided 2026-09-08 in the retired permission-lifecycle-audit project).

param(
    [Parameter(Mandatory)]
    [ValidateSet(
        'rule-log-tail', 'list-stale', 'analyze',
        'update-watermark', 'clear-audit-flag',
        'whitelist-log-tail', 'whitelist-log-groups', 'deny-log-tail',
        'remove-rule', 'add-rule', 'clean-project-rules',
        'accept-pattern', 'list-accepted'
    )]
    [string]$Action,

    [int]$Last = 20,
    [int]$Since = 20,
    [int]$TopN = 25,
    [int]$MinCount = 5,
    [string]$Rule,
    [string]$ProjectSettingsPath,
    [string]$Reason,
    [switch]$All,
    [switch]$DryRun
)

$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding          = [System.Text.Encoding]::UTF8

$SCRIPT_DIR    = $PSScriptRoot
$LIB_ANALYSIS  = Join-Path $SCRIPT_DIR 'lib-analysis.ps1'
. $LIB_ANALYSIS
$DATA_DIR      = Get-PLDataDir
$RULE_LOG      = Join-Path $DATA_DIR 'rule-log.jsonl'
$EXEC_LOG      = Join-Path $DATA_DIR 'execution-log.jsonl'
$DENY_LOG      = Join-Path $DATA_DIR 'deny-log.jsonl'
$WHITELIST_LOG = Join-Path $DATA_DIR 'whitelist-log.jsonl'
$WATERMARK     = Join-Path $DATA_DIR 'watermark.json'
$PENDING_AUDIT = Join-Path $DATA_DIR 'pending-audit.json'
$ANALYZE       = Join-Path $SCRIPT_DIR 'analyze-execution-log.ps1'
$USER_SETTINGS = Join-Path $env:USERPROFILE '.claude\settings.json'
$ACCEPTED      = Get-PLAcceptedFile

function Read-Jsonl {
    param([string]$Path)
    if (-not (Test-Path $Path)) { return @() }
    Get-Content -Path $Path -Encoding UTF8 | Where-Object { $_ -match '\S' } |
        ForEach-Object { try { $_ | ConvertFrom-Json } catch { $null } } |
        Where-Object { $_ }
}

function Read-UserSettings {
    if (-not (Test-Path $USER_SETTINGS)) { throw "User-wide settings.json not found: $USER_SETTINGS" }
    Get-Content -Raw -Path $USER_SETTINGS -Encoding UTF8 | ConvertFrom-Json
}

function Write-UserSettings {
    param([object]$Settings)
    $json = $Settings | ConvertTo-Json -Depth 20
    # Preserve existing encoding (no BOM) via UTF-8 write
    [System.IO.File]::WriteAllText($USER_SETTINGS, $json, [System.Text.UTF8Encoding]::new($false))
}

switch ($Action) {

    'rule-log-tail' {
        $entries = Read-Jsonl -Path $RULE_LOG
        if (-not $entries) { Write-Output "No rule-log entries."; return }
        $entries | Select-Object -Last $Last | ForEach-Object {
            "{0}  count={1}  rules[0..2]={2}" -f $_.date, $_.count, (($_.rules | Select-Object -First 3) -join ', ')
        }
    }

    'list-stale' {
        # Rules currently in settings.json but absent from every one of the last N snapshots.
        $entries = Read-Jsonl -Path $RULE_LOG
        if (-not $entries) { throw "rule-log is empty; cannot compute stale set." }
        $snapshots = $entries | Select-Object -Last $Since
        # Union of rules seen across snapshots
        $seenRules = [System.Collections.Generic.HashSet[string]]::new()
        foreach ($s in $snapshots) {
            foreach ($r in @($s.rules)) { [void]$seenRules.Add($r) }
        }
        $settings = Read-UserSettings
        $currentRules = @($settings.permissions.allow)
        $stale = $currentRules | Where-Object { -not $seenRules.Contains($_) }
        if (-not $stale) {
            Write-Output "No stale rules in last $Since snapshots (checked $($currentRules.Count) current rules against $($seenRules.Count) seen rules)."
            return
        }
        Write-Output "Stale rule candidates (not seen in last $Since rule-log snapshots):"
        foreach ($r in $stale) { Write-Output "  $r" }
        Write-Output ""
        Write-Output "Note: these are candidates for removal via -Action remove-rule. Judge whether they are truly unused before removing."
    }

    'analyze' {
        if (-not (Test-Path $ANALYZE)) { throw "analyze-execution-log.ps1 not found next to this script." }
        if ($All) { & powershell -NoProfile -ExecutionPolicy Bypass -File $ANALYZE -TopN $TopN -MinCount $MinCount -All }
        else      { & powershell -NoProfile -ExecutionPolicy Bypass -File $ANALYZE -TopN $TopN -MinCount $MinCount }
    }

    'update-watermark' {
        $settings = Read-UserSettings
        $count = Get-PLRuleCount -SettingsPath $USER_SETTINGS
        $now = Get-Date
        $date = $now.ToString('yyyy-MM-dd')
        # v1.21.0: ts (same local format as execution-log ts) starts the next audit window.
        $ts = $now.ToString('yyyy-MM-ddTHH:mm:ss')
        $payload = [PSCustomObject]@{ count = $count; date = $date; ts = $ts } | ConvertTo-Json -Compress
        if ($DryRun) {
            Write-Output "[dry-run] Would write watermark.json: $payload"
            return
        }
        if (-not (Test-Path $DATA_DIR)) { New-Item -ItemType Directory -Force $DATA_DIR | Out-Null }
        [System.IO.File]::WriteAllText($WATERMARK, $payload, [System.Text.UTF8Encoding]::new($false))
        Write-Output "Updated watermark: $payload"
    }

    'accept-pattern' {
        # v1.21.0: record an arbitrary-execution stem the user keeps confirming by hand.
        # analyze then classes matching segments [accepted] and never resurfaces them.
        # Written only to the data dir; never to any settings file.
        if (-not $Rule) { throw "-Rule is required for accept-pattern" }
        if ($Rule -notmatch '^[A-Za-z]+\(.+\)$') { throw "-Rule must look like Tool(pattern): $Rule" }
        $list = @()
        if (Test-Path $ACCEPTED) {
            # Assign before @(): PS 5.1 ConvertFrom-Json emits a JSON array as ONE
            # pipeline object, so @(... | ConvertFrom-Json) nests it one level per write.
            try { $parsed = Get-Content $ACCEPTED -Raw -Encoding UTF8 | ConvertFrom-Json } catch { throw "accepted-prompts.json is not valid JSON: $ACCEPTED" }
            $list = @(@($parsed) | Where-Object { $_ -and $_.rule -is [string] })
        }
        if (@($list | Where-Object { $_.rule -ceq $Rule }).Count -gt 0) {
            Write-Output "Already accepted (no-op): $Rule"
            return
        }
        $item = [PSCustomObject]@{ rule = $Rule; reason = [string]$Reason; date = (Get-Date -Format 'yyyy-MM-dd') }
        if ($DryRun) { Write-Output "[dry-run] Would accept: $Rule"; return }
        if (-not (Test-Path $DATA_DIR)) { New-Item -ItemType Directory -Force $DATA_DIR | Out-Null }
        $json = ConvertTo-Json -InputObject @($list + $item) -Depth 5
        [System.IO.File]::WriteAllText($ACCEPTED, $json, [System.Text.UTF8Encoding]::new($false))
        Write-Output "Accepted: $Rule (total $(@($list).Count + 1))"
    }

    'list-accepted' {
        if (-not (Test-Path $ACCEPTED)) { Write-Output "No accepted prompts."; return }
        $parsed = Get-Content $ACCEPTED -Raw -Encoding UTF8 | ConvertFrom-Json
        $list = @(@($parsed) | Where-Object { $_ -and $_.rule -is [string] })
        if ($list.Count -eq 0) { Write-Output "No accepted prompts."; return }
        foreach ($a in $list) { Write-Output ("  {0}  {1}  {2}" -f $a.date, $a.rule, $a.reason) }
    }

    'clear-audit-flag' {
        if (-not (Test-Path $PENDING_AUDIT)) {
            Write-Output "pending-audit.json not present; nothing to clear."
            return
        }
        if ($DryRun) {
            Write-Output "[dry-run] Would remove: $PENDING_AUDIT"
            return
        }
        Remove-Item -LiteralPath $PENDING_AUDIT -Force -ErrorAction SilentlyContinue
        Write-Output "Removed pending-audit.json."
    }

    'whitelist-log-tail' {
        $entries = Read-Jsonl -Path $WHITELIST_LOG
        if (-not $entries) { Write-Output "No whitelist-log entries."; return }
        $entries | Select-Object -Last $Last |
            Select-Object ts, tool, whitelistReason, subject |
            Format-Table -Wrap | Out-String | Write-Output
    }

    'whitelist-log-groups' {
        $entries = Read-Jsonl -Path $WHITELIST_LOG
        if (-not $entries) { Write-Output "No whitelist-log entries."; return }
        $entries | Group-Object whitelistReason |
            Select-Object Count, Name |
            Sort-Object Count -Descending |
            Format-Table -AutoSize | Out-String | Write-Output
    }

    'deny-log-tail' {
        $entries = Read-Jsonl -Path $DENY_LOG
        if (-not $entries) { Write-Output "No deny-log entries."; return }
        $entries | Select-Object -Last $Last |
            Select-Object ts, tool, reason, subject |
            Format-Table -Wrap | Out-String | Write-Output
    }

    'remove-rule' {
        if (-not $Rule) { throw "-Rule <string> required for remove-rule." }
        $settings = Read-UserSettings
        $before = @($settings.permissions.allow)
        $after = @($before | Where-Object { $_ -ne $Rule })
        if ($before.Count -eq $after.Count) {
            Write-Output "Rule not found in user-wide allow list: $Rule"
            return
        }
        $settings.permissions.allow = $after
        if ($DryRun) {
            Write-Output "[dry-run] Would remove: $Rule"
            Write-Output "[dry-run] Rule count: $($before.Count) -> $($after.Count)"
            return
        }
        Write-UserSettings -Settings $settings
        Write-Output "Removed: $Rule"
        Write-Output "Rule count: $($before.Count) -> $($after.Count)"
    }

    'add-rule' {
        if (-not $Rule) { throw "-Rule <string> required for add-rule." }
        $settings = Read-UserSettings
        # settings.json may have no permissions / allow yet (fresh machine): create them instead of failing.
        if (-not $settings.PSObject.Properties['permissions']) { $settings | Add-Member -NotePropertyName permissions -NotePropertyValue ([PSCustomObject]@{}) }
        if (-not $settings.permissions.PSObject.Properties['allow']) { $settings.permissions | Add-Member -NotePropertyName allow -NotePropertyValue @() }
        $before = @($settings.permissions.allow)
        if ($before -contains $Rule) {
            Write-Output "Rule already present in user-wide allow list: $Rule"
            return
        }
        $after = @($before) + $Rule
        $settings.permissions.allow = $after
        if ($DryRun) {
            Write-Output "[dry-run] Would add: $Rule"
            Write-Output "[dry-run] Rule count: $($before.Count) -> $($after.Count)"
            return
        }
        Write-UserSettings -Settings $settings
        Write-Output "Added: $Rule"
        Write-Output "Rule count: $($before.Count) -> $($after.Count)"
    }

    'clean-project-rules' {
        if (-not $ProjectSettingsPath) { throw "-ProjectSettingsPath <path> required for clean-project-rules." }
        if (-not (Test-Path $ProjectSettingsPath)) { throw "Project settings file not found: $ProjectSettingsPath" }

        $raw = Get-Content -Raw -Path $ProjectSettingsPath -Encoding UTF8

        # Text-surgery, NOT ConvertFrom-Json: PowerShell 5.1's ConvertFrom-Json is
        # known to throw an "invalid array" parse error on some real-world
        # project-level settings.local.json files that Node's JSON.parse accepts
        # without complaint (retired permission-lifecycle-audit project, 2026-09-08).
        # Locate the permissions.allow array literal (brackets included) and only
        # ever touch that substring; everything else in $raw is copied through
        # byte-for-byte.
        # Quote/escape-aware bracket matching (replaces the old single-shot
        # non-greedy regex, which mis-terminated at the first literal ']'
        # inside any rule string -- see the retired permission-lifecycle-audit project,
        # 2026-09-21 bug report; CONTRACT O1 disposition:fix, line 246).
        # Locate "allow": [ , then scan char-by-char tracking whether we are
        # inside a quoted string (and backslash-escape state within it) so a
        # literal '[' or ']' inside a rule string is never mistaken for the
        # array's own boundary.
        $prefixMatch = [regex]::Match($raw, '"allow"\s*:\s*\[')
        if (-not $prefixMatch.Success) { throw "Could not locate permissions.allow array in: $ProjectSettingsPath" }
        $arrStart = $prefixMatch.Index + $prefixMatch.Length - 1
        $depth = 0
        $inString = $false
        $escaped = $false
        $arrEnd = -1
        for ($i = $arrStart; $i -lt $raw.Length; $i++) {
            $ch = $raw[$i]
            if ($inString) {
                if ($escaped) { $escaped = $false }
                elseif ($ch -eq '\') { $escaped = $true }
                elseif ($ch -eq '"') { $inString = $false }
                continue
            }
            if ($ch -eq '"') { $inString = $true }
            elseif ($ch -eq '[') { $depth++ }
            elseif ($ch -eq ']') {
                $depth--
                if ($depth -eq 0) { $arrEnd = $i; break }
            }
        }
        if ($arrEnd -lt 0) { throw "Could not locate closing bracket for permissions.allow array in: $ProjectSettingsPath" }
        $arrGroup = [PSCustomObject]@{
            Index  = $arrStart
            Length = $arrEnd - $arrStart + 1
            Value  = $raw.Substring($arrStart, $arrEnd - $arrStart + 1)
        }
        $body = $arrGroup.Value.Substring(1, $arrGroup.Value.Length - 2)

        $ruleMatches  = [regex]::Matches($body, '"((?:[^"\\]|\\.)*)"')
        $originalRules = @(foreach ($m in $ruleMatches) {
            $m.Groups[1].Value -replace '\\"','"' -replace '\\n',"`n" -replace '\\t',"`t" -replace '\\\\','\'
        })

        $fffd         = [char]0xFFFD
        $corrupted    = @($originalRules | Where-Object { $_.IndexOf($fffd) -ge 0 })
        $survivingRaw = @($originalRules | Where-Object { $_.IndexOf($fffd) -lt 0 })

        $userWideRules = @()
        if (Test-Path $USER_SETTINGS) { $userWideRules = @(Get-AllowRules -SettingsFile $USER_SETTINGS) }

        $covered = New-Object System.Collections.Generic.List[string]
        $kept    = New-Object System.Collections.Generic.List[string]
        foreach ($r in $survivingRaw) {
            $isCovered = $false
            if ($r -match '^([A-Za-z]+)\((.*)\)$') {
                $tool = $Matches[1]; $pattern = $Matches[2]
                if ($userWideRules.Count -gt 0 -and (Test-CommandCovered -Cmd $pattern -Tool $tool -AllowRules $userWideRules)) {
                    $isCovered = $true
                }
            }
            if ($isCovered) { $covered.Add($r) } else { $kept.Add($r) }
        }
        $kept    = @($kept)
        $covered = @($covered)

        # Report-only: never auto-applied to project-level, per Sec.D.
        $suggestions = @(Get-RuleConsolidation -Rules $kept)

        $indentMatch = [regex]::Match($raw, '(?m)^(?<i>[ \t]*)"allow"\s*:\s*\[')
        $itemIndent  = if ($indentMatch.Success) { $indentMatch.Groups['i'].Value + '  ' } else { '    ' }
        $closeIndent = if ($indentMatch.Success) { $indentMatch.Groups['i'].Value } else { '  ' }

        if ($kept.Count -eq 0) {
            $newArrText = '[]'
        } else {
            $lines = @()
            for ($i = 0; $i -lt $kept.Count; $i++) {
                $esc = $kept[$i] -replace '\\','\\' -replace '"','\"' -replace "`r`n","\n" -replace "`n","\n" -replace "`t",'\t'
                $suffix = if ($i -lt $kept.Count - 1) { ',' } else { '' }
                $lines += "$itemIndent`"$esc`"$suffix"
            }
            $newArrText = "[`n" + ($lines -join "`n") + "`n$closeIndent]"
        }

        $newRaw = $raw.Substring(0, $arrGroup.Index) + $newArrText + $raw.Substring($arrGroup.Index + $arrGroup.Length)

        Write-Output "Project settings: $ProjectSettingsPath"
        Write-Output "Original allow rule count: $($originalRules.Count)"
        Write-Output ""
        Write-Output "Removed (corrupted, contains U+FFFD):"
        if ($corrupted.Count -eq 0) { Write-Output "  (none)" } else { foreach ($r in $corrupted) { Write-Output "  $r" } }
        Write-Output ""
        Write-Output "Removed (already covered by a user-wide rule):"
        if ($covered.Count -eq 0) { Write-Output "  (none)" } else { foreach ($r in $covered) { Write-Output "  $r" } }
        Write-Output ""
        Write-Output "Consolidation suggestions (report only, not written to project-level):"
        if ($suggestions.Count -eq 0) {
            Write-Output "  (none)"
        } else {
            foreach ($s in $suggestions) {
                Write-Output "  $($s.suggestedRule)  <=  $($s.existingRuleCount) rules: $($s.existingRules -join ', ')"
            }
        }
        Write-Output ""
        Write-Output "Remaining allow rule count: $($kept.Count)"
        Write-Output "Rule count: $($originalRules.Count) -> $($kept.Count)"

        if ($DryRun) {
            Write-Output ""
            Write-Output "[dry-run] No files written."
            return
        }

        $backupPath = "$ProjectSettingsPath.bak-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
        Copy-Item -LiteralPath $ProjectSettingsPath -Destination $backupPath -Force
        [System.IO.File]::WriteAllText($ProjectSettingsPath, $newRaw, [System.Text.UTF8Encoding]::new($false))
        Write-Output ""
        Write-Output "Backup written: $backupPath"
        Write-Output "Updated: $ProjectSettingsPath"
    }
}
