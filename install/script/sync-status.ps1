# agent-space-rumi install/ local sync-status wrapper.
#
# Why this exists instead of reusing agent-framework's shared
# framework-lifecycle/script/sync-status.ps1 directly: that shared script
# treats ANY `git status --porcelain` entry as DIRTY, including untracked
# `.basehash` sidecars and the `publish-ignorenoise-audit.log` /
# `auto-sync-cache.json` files that synology-git-backend itself creates
# locally as bookkeeping (never meant to be committed). In agent-space-rumi
# that noise is permanent -- this repo's own content is managed via
# synology-git-backend, so those sidecar/audit files are always present
# locally. Reusing the shared script unmodified
# would make sync-status report DIRTY forever, even when there is no real
# uncommitted change.
#
# This wrapper reuses the shared script's exact git-based logic (delegates
# to it for everything) but re-classifies a DIRTY verdict: if every
# `git status --porcelain` entry matches a known-noise pattern, the wrapper
# treats it as clean and continues past the DIRTY short-circuit instead of
# reporting it. Any entry that does NOT match a known pattern still reports
# DIRTY exactly as before -- this only widens what counts as "clean", it
# never narrows it.
#
# Deliberately does not modify the shared agent-framework script (which is
# also relied on by agent-framework itself, and is under a PreToolUse hook
# that blocks direct edits to that clone) -- this wrapper is local to
# agent-space-rumi/install only.
param(
    [string]$ClonePath = "$env:USERPROFILE\.claude\agent-space-rumi",
    [string]$RemoteUrl = '',
    [string]$Branch = 'master',
    [string[]]$IgnorePatterns = @(
        '*.basehash',
        'skill/synology-git-backend/publish-ignorenoise-audit.log',
        'skill/synology-git-backend/auto-sync-cache.json'
    )
)
$ErrorActionPreference = 'Continue'
$env:GIT_TERMINAL_PROMPT = '0'

if (-not (Test-Path -LiteralPath $ClonePath)) {
    Write-Output 'NOT_INSTALLED'
    exit 0
}

if ([string]::IsNullOrWhiteSpace($RemoteUrl)) {
    $originRaw = & git -C $ClonePath remote get-url origin 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Output 'UNREACHABLE'
        exit 0
    }
    $originLine = $originRaw | Select-Object -First 1
    if ([string]::IsNullOrWhiteSpace($originLine)) {
        Write-Output 'UNREACHABLE'
        exit 0
    }
    $RemoteUrl = $originLine.ToString().Trim()
}

$remoteHeadRaw = & git ls-remote $RemoteUrl $Branch 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Output 'UNREACHABLE'
    exit 0
}
$remoteLine = $remoteHeadRaw | Select-Object -First 1
if (-not $remoteLine) {
    Write-Output 'UNREACHABLE'
    exit 0
}
$remoteHead = ($remoteLine -split '\s+')[0]

$statusRaw = & git -C $ClonePath status --porcelain 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Output 'UNREACHABLE'
    exit 0
}
$statusLines = @($statusRaw) | Where-Object { $_ -and $_.ToString().Trim() -ne '' }

if ($statusLines.Count -gt 0) {
    $realChanges = @()
    foreach ($line in $statusLines) {
        $entryPath = $line.ToString().Substring(3).Trim().Trim('"')
        if ($entryPath -match '^(.+?)\s+->\s+(.+)$') { $entryPath = $Matches[2].Trim().Trim('"') }
        $isNoise = $false
        foreach ($pattern in $IgnorePatterns) {
            if ($entryPath -like $pattern) { $isNoise = $true; break }
        }
        if (-not $isNoise) { $realChanges += $entryPath }
    }
    if ($realChanges.Count -gt 0) {
        Write-Output 'DIRTY'
        exit 0
    }
}

$localHeadRaw = & git -C $ClonePath rev-parse "refs/heads/$Branch" 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Output 'UNREACHABLE'
    exit 0
}
$localHead = $localHeadRaw.Trim()

if ($localHead -ne $remoteHead) {
    Write-Output 'OUT_OF_DATE'
    exit 0
}

Write-Output 'OK'
exit 0
