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

# Stale legacy registrations: older installs registered the hook scripts from the data
# dir (hooks\permission-lifecycle\hook-*.ps1, or hooks\permission-lifecycle\hooks\
# hook-*.ps1 from the v1.10 layout). Once the current (skills\...) entry is
# registered, a legacy entry runs the same hook a second time (duplicate log lines,
# stale code without newer jobs). Remove it (default) or report it (-Check). Only
# hooks whose current registration exists are touched; other hooks are never altered.
$staleCount = 0
foreach ($h in $manifest.hooks) {
    $name = [IO.Path]::GetFileName($h.script_subpath)
    $cur = Join-Path $HomeRoot ($h.script_subpath -replace '/', '\')
    if (-not (Test-Path -LiteralPath $cur -PathType Leaf)) { continue }
    if (-not (Test-Registered $settings $h.event ($h.script_subpath -replace '/', '\'))) { continue }
    if (-not $settings.PSObject.Properties['hooks'] -or -not $settings.hooks.PSObject.Properties[$h.event]) { continue }
    $legacyTails = @((Normalize-Cmd ("\hooks\permission-lifecycle\$name")), (Normalize-Cmd ("\hooks\permission-lifecycle\hooks\$name")))
    $newGroups = @()
    foreach ($group in @($settings.hooks.($h.event))) {
        $keep = @()
        foreach ($x in @($group.hooks)) {
            $xc = if ($x.command) { Normalize-Cmd ([string]$x.command) } else { '' }
            if ($xc -and @($legacyTails | Where-Object { $xc.Contains($_) }).Count -gt 0) {
                $staleCount++
                Write-Output "$($h.id): STALE_REGISTRATION ($($x.command))"
                if (-not $Check) { $changed = $true; continue }
            }
            $keep += $x
        }
        if ($Check -or $keep.Count -gt 0 -or -not $group.PSObject.Properties['hooks']) {
            if (-not $Check -and $group.PSObject.Properties['hooks']) { $group.hooks = $keep }
            $newGroups += $group
        }
    }
    if (-not $Check) { $settings.hooks.($h.event) = $newGroups }
}
if ($staleCount -gt 0 -and $Check) { $bad++ }

# Stale code copies in the permission-lifecycle data dir (data files stay). Code lives
# only under skills\permission-lifecycle; a *.ps1 left in the data dir, or in its hooks\
# and script\ subfolders (v1.10 layout, with their *.ps1.basehash), is an old copy.
# Default: moved to archive\stale-code-<timestamp>\ (not deleted, subfolder kept);
# -Check: reported.
$dataDir = Join-Path $HomeRoot 'hooks\permission-lifecycle'
$skillDir = Join-Path $HomeRoot 'skills\permission-lifecycle'
if ((Test-Path -LiteralPath $dataDir -PathType Container) -and (Test-Path -LiteralPath $skillDir -PathType Container)) {
    $stale = @(Get-ChildItem -LiteralPath $dataDir -File -Filter '*.ps1')
    foreach ($sub in 'hooks', 'script') {
        $sd = Join-Path $dataDir $sub
        if (Test-Path -LiteralPath $sd -PathType Container) {
            $stale += @(Get-ChildItem -LiteralPath $sd -File | Where-Object { $_.Name -like '*.ps1' -or $_.Name -like '*.ps1.basehash' })
        }
    }
    if ($stale.Count -gt 0) {
        if ($Check) {
            Write-Output "permission-lifecycle-data-dir: STALE_CODE_COPIES ($($stale.Count) file(s) under $dataDir)"
            $bad++
        } else {
            $dest = Join-Path $dataDir ("archive\stale-code-" + (Get-Date -Format 'yyyyMMddHHmmss'))
            foreach ($f in $stale) {
                $rel = $f.DirectoryName.Substring($dataDir.Length).TrimStart('\')
                $to = if ($rel) { Join-Path $dest $rel } else { $dest }
                New-Item -ItemType Directory -Force -Path $to | Out-Null
                Move-Item -LiteralPath $f.FullName -Destination $to
            }
            Write-Output "permission-lifecycle-data-dir: STALE_CODE_COPIES moved $($stale.Count) file(s) -> $dest"
        }
    }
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
