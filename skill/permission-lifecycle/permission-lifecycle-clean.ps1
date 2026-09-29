# permission-lifecycle-clean.ps1
# =============================================================================
# COMPLETE USAGE DOCS: <permission-lifecycle-hook-script>\..\..\skills\permission-lifecycle\SKILL.md §C-3
# =============================================================================
# Unified CLI entry for permission-lifecycle rule-audit operations.
# Introduced in v1.8.0 to consolidate the ad-hoc Get-Content / Set-Content /
# Remove-Item snippets that used to live inline in SKILL.md §C-3 into a single
# testable script with a -Action verb interface (asset-* family convention).
#
# This script does NOT run as a hook — it is invoked manually by Claude (or a
# user) during rule-audit workflow. Failure exits non-zero (unlike hooks which
# silently exit 0). All mutating actions support -DryRun.
#
# Actions:
#   permission-lifecycle-clean.ps1 -Action rule-log-tail [-Last N]
#   permission-lifecycle-clean.ps1 -Action list-stale [-Since N]
#   permission-lifecycle-clean.ps1 -Action analyze [-TopN N] [-MinCount N]
#   permission-lifecycle-clean.ps1 -Action update-watermark [-DryRun]
#   permission-lifecycle-clean.ps1 -Action clear-audit-flag [-DryRun]
#   permission-lifecycle-clean.ps1 -Action whitelist-log-tail [-Last N]
#   permission-lifecycle-clean.ps1 -Action whitelist-log-groups
#   permission-lifecycle-clean.ps1 -Action deny-log-tail [-Last N]
#   permission-lifecycle-clean.ps1 -Action remove-rule -Rule "<rule>" [-DryRun]
#   permission-lifecycle-clean.ps1 -Action add-rule    -Rule "<rule>" [-DryRun]
#
# Design decisions:
# - Auto-locates working dir via $PSScriptRoot (same as hooks). Log/state files
#   are all under this dir.
# - Only touches user-wide ~/.claude/settings.json (permission-lifecycle §D
#   direction: never write project-level rules from audit flow).
# - remove-rule / add-rule ONLY act on `permissions.allow`. `permissions.deny`
#   and other keys are untouched.
# - Uses ConvertTo-Json -Depth 20 to preserve nested structures in settings.json.

param(
    [Parameter(Mandatory)]
    [ValidateSet(
        'rule-log-tail', 'list-stale', 'analyze',
        'update-watermark', 'clear-audit-flag',
        'whitelist-log-tail', 'whitelist-log-groups', 'deny-log-tail',
        'remove-rule', 'add-rule'
    )]
    [string]$Action,

    [int]$Last = 20,
    [int]$Since = 20,
    [int]$TopN = 25,
    [int]$MinCount = 5,
    [string]$Rule,
    [switch]$DryRun
)

$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding          = [System.Text.Encoding]::UTF8

$SCRIPT_DIR    = $PSScriptRoot
$RULE_LOG      = Join-Path $SCRIPT_DIR 'rule-log.jsonl'
$EXEC_LOG      = Join-Path $SCRIPT_DIR 'execution-log.jsonl'
$DENY_LOG      = Join-Path $SCRIPT_DIR 'deny-log.jsonl'
$WHITELIST_LOG = Join-Path $SCRIPT_DIR 'whitelist-log.jsonl'
$WATERMARK     = Join-Path $SCRIPT_DIR 'watermark.json'
$PENDING_AUDIT = Join-Path $SCRIPT_DIR 'pending-audit.json'
$ANALYZE       = Join-Path $SCRIPT_DIR 'analyze-execution-log.ps1'
$USER_SETTINGS = Join-Path $env:USERPROFILE '.claude\settings.json'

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
        & powershell -NoProfile -ExecutionPolicy Bypass -File $ANALYZE -TopN $TopN -MinCount $MinCount
    }

    'update-watermark' {
        $settings = Read-UserSettings
        $count = @($settings.permissions.allow).Count
        $date = (Get-Date -Format 'yyyy-MM-dd')
        $payload = [PSCustomObject]@{ count = $count; date = $date } | ConvertTo-Json -Compress
        if ($DryRun) {
            Write-Output "[dry-run] Would write watermark.json: $payload"
            return
        }
        [System.IO.File]::WriteAllText($WATERMARK, $payload, [System.Text.UTF8Encoding]::new($false))
        Write-Output "Updated watermark: $payload"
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
}
