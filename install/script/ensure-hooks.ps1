# agent-space-rumi install/ ensure-hooks: idempotently register the hooks listed
# in install/manifest/hooks-to-ensure.json into the user-wide settings.json.
#
# Why: bootstrap-install.ps1 only deploys files (junctions / command files); a
# deployed hook script that is not registered in settings.json never runs
# (PreToolUse hook-pretooluse-block.ps1 was missing on a machine for weeks, so
# execution-log.jsonl stopped growing). Registration has to be part of the
# install flow so every machine, current or future, converges the same way.
#
# Per-machine absolute paths are computed here from -HomeRoot, never stored in
# the manifest. Existing hooks (any event, any command) are left untouched; an
# entry is considered registered when any command under the event contains the
# resolved script path. settings.json is backed up before the first change.
#
# -Check : read-only, prints one line per hook (REGISTERED / UNREGISTERED /
#          SCRIPT_MISSING) and exits 1 if any hook is not REGISTERED.
# default: registers UNREGISTERED hooks whose script exists; SCRIPT_MISSING is
#          reported and not registered (exit 1).
param(
    [string]$ManifestPath = "$env:USERPROFILE\.claude\agent-space-rumi\install\manifest\hooks-to-ensure.json",
    [string]$HomeRoot = "$env:USERPROFILE\.claude",
    [string]$SettingsPath = '',
    [switch]$Check
)
$ErrorActionPreference = 'Stop'
if ([string]::IsNullOrWhiteSpace($SettingsPath)) { $SettingsPath = Join-Path $HomeRoot 'settings.json' }
$enc = [Text.UTF8Encoding]::new($false)

function Normalize-Cmd([string]$Text) {
    return ($Text -replace '/', '\').ToLowerInvariant()
}

# Match on the machine-independent tail (e.g. skills\permission-lifecycle\hooks\x.ps1),
# case-insensitive and slash-insensitive, so entries written with another drive
# letter case, forward slashes or $env:USERPROFILE are still seen as registered.
function Test-Registered($settings, [string]$HookEvent, [string]$ScriptTail) {
    if (-not $settings.PSObject.Properties['hooks']) { return $false }
    if (-not $settings.hooks.PSObject.Properties[$HookEvent]) { return $false }
    $tail = Normalize-Cmd $ScriptTail
    foreach ($group in @($settings.hooks.$HookEvent)) {
        if ($group.command -and (Normalize-Cmd ([string]$group.command)).Contains($tail)) { return $true }
        foreach ($h in @($group.hooks)) {
            if ($h.command -and (Normalize-Cmd ([string]$h.command)).Contains($tail)) { return $true }
        }
    }
    return $false
}

$manifest = [IO.File]::ReadAllText($ManifestPath, $enc) | ConvertFrom-Json
if (Test-Path -LiteralPath $SettingsPath -PathType Leaf) {
    $raw = [IO.File]::ReadAllText($SettingsPath, $enc)
} else { $raw = '' }
$settings = if ([string]::IsNullOrWhiteSpace($raw)) { [PSCustomObject]@{} } else { $raw | ConvertFrom-Json }

$bad = 0
$changed = $false
foreach ($h in $manifest.hooks) {
    $scriptPath = Join-Path $HomeRoot ($h.script_subpath -replace '/', '\')
    if (-not (Test-Path -LiteralPath $scriptPath -PathType Leaf)) {
        Write-Output "$($h.id): SCRIPT_MISSING ($scriptPath)"
        $bad++
        continue
    }
    if (Test-Registered $settings $h.event ($h.script_subpath -replace '/', '\')) {
        Write-Output "$($h.id): REGISTERED"
        continue
    }
    if ($Check) {
        Write-Output "$($h.id): UNREGISTERED"
        $bad++
        continue
    }
    if (-not $settings.PSObject.Properties['hooks']) {
        $settings | Add-Member -NotePropertyName hooks -NotePropertyValue ([PSCustomObject]@{}) -Force
    }
    if (-not $settings.hooks.PSObject.Properties[$h.event]) {
        $settings.hooks | Add-Member -NotePropertyName $h.event -NotePropertyValue @() -Force
    }
    $command = "powershell -NoProfile -ExecutionPolicy Bypass -File `"$scriptPath`""
    $group = [PSCustomObject]@{}
    if ($null -ne $h.matcher) { $group | Add-Member -NotePropertyName matcher -NotePropertyValue ([string]$h.matcher) }
    $group | Add-Member -NotePropertyName hooks -NotePropertyValue @([PSCustomObject]@{ type = 'command'; command = $command })
    $settings.hooks.($h.event) = @($settings.hooks.($h.event)) + @($group)
    $changed = $true
    Write-Output "$($h.id): UNREGISTERED -> REGISTERED"
}

if ($changed) {
    if ($raw -ne '') {
        $bak = "$SettingsPath.bak-ensure-hooks-$(Get-Date -Format 'yyyyMMddHHmmss')"
        [IO.File]::WriteAllText($bak, $raw, $enc)
        Write-Output "backup: $bak"
    }
    [IO.File]::WriteAllText($SettingsPath, ($settings | ConvertTo-Json -Depth 20), $enc)
    Write-Output 'note: restart the Claude Code session for new hooks to take effect'
}
if ($bad -gt 0) { exit 1 }
exit 0
