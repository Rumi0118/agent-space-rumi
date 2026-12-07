# agent-space-rumi install/ bootstrap-install: single-call orchestrator for
# the framework-lifecycle Install flow, scoped to agent-space-rumi.
#
# Why this exists: framework-lifecycle's own SKILL.md deliberately leaves the
# Install flow as prose (sync-status.ps1 + deploy-item.ps1 called by hand,
# item by item) so an executing agent stays in the loop at each branch. That
# is fine when the agent already has this repo cloned and the slash commands
# deployed. It is not fine for bootstrapping a brand-new machine: there
# `/space-install` does not exist yet (nothing has been deployed to
# ~/.claude/commands), so the whole flow has to be spelled out by hand,
# item by item, in every prompt asking for it.
#
# This script does not duplicate sync-status.ps1's or deploy-item.ps1's
# actual state-detection/junction logic -- it only orchestrates calls to
# both (exact same shared scripts, same params), so there is exactly one
# concrete command to hand to a fresh machine:
#   git clone -b master <RemoteUrl> <ClonePath>   (only if ClonePath is empty)
#   powershell -NoProfile -File <ClonePath>\install\script\bootstrap-install.ps1
#
# Deliberately does not modify or wrap agent-framework's shared
# deploy-item.ps1 or sync-status.ps1 -- this script only calls both with
# explicit params, the same way install/space-install.md already did by
# hand. agent-space-rumi used to carry its own byte-for-byte copy of
# sync-status.ps1 just to add the -IgnorePatterns filter below (this repo's
# own synology-git-backend bookkeeping files -- .basehash sidecars, the
# publish-ignorenoise-audit.log, auto-sync-cache.json -- are permanent local
# noise that would otherwise report DIRTY forever); the shared script now
# supports that filter natively via -IgnorePatterns, so the copy was deleted.
param(
    [string]$ClonePath = "$env:USERPROFILE\.claude\agent-space-rumi",
    [string]$RemoteUrl = 'ssh://root@rumi725p.synology.me:23231/home/jenkins/agent-space-rumi',
    [string]$Branch = 'master',
    [string]$ManifestPath = '',
    [string]$HomeRoot = "$env:USERPROFILE\.claude",
    [string]$DeployItemScript = '',
    [string]$SyncStatusScript = '',
    [string]$RestorePublishedScript = '',
    [string[]]$IgnorePatterns = @(
        '*.basehash',
        'skill/synology-git-backend/publish-ignorenoise-audit.log',
        'skill/synology-git-backend/auto-sync-cache.json'
    )
)
$ErrorActionPreference = 'Stop'
$env:GIT_TERMINAL_PROMPT = '0'

if ([string]::IsNullOrWhiteSpace($ManifestPath)) {
    $ManifestPath = Join-Path $ClonePath 'install\manifest\install-items.json'
}
if ([string]::IsNullOrWhiteSpace($DeployItemScript)) {
    $DeployItemScript = Join-Path $HomeRoot 'agent-framework\skills\framework-lifecycle\script\deploy-item.ps1'
}
if ([string]::IsNullOrWhiteSpace($SyncStatusScript)) {
    $SyncStatusScript = Join-Path $HomeRoot 'agent-framework\skills\framework-lifecycle\script\sync-status.ps1'
}
if ([string]::IsNullOrWhiteSpace($RestorePublishedScript)) {
    $RestorePublishedScript = Join-Path $HomeRoot 'agent-framework\skills\framework-lifecycle\script\restore-published.ps1'
}

function Write-Step([string]$Message) {
    Write-Output "== $Message =="
}

# Native git writes routine progress (e.g. "Cloning into '...'...") to stderr.
# Under PowerShell 5.1, merging that into the success stream with 2>&1 wraps
# each stderr line as a NativeCommandError -- and with the script-wide
# $ErrorActionPreference = 'Stop', that non-terminating error becomes
# terminating, aborting the git process mid-clone/mid-pull and leaving a
# broken partial .git directory behind. Reproduced on this machine (empty
# .git/ shell, no worktree, no HEAD) before this fix.
#
# Fix: do not redirect/merge stderr at all. The ErrorRecord-wrapping only
# happens when PowerShell captures a native command's stderr stream (2>&1,
# or capturing the call's output into a variable); a plain unredirected
# `& git @args` call lets both streams pass straight through to the console
# and leaves $LASTEXITCODE as a normal integer, regardless of
# $ErrorActionPreference. Confirmed: capturing the call's own output (even
# via 2>&1 | Out-Host) also corrupted $LASTEXITCODE handling -- the caller
# ended up capturing git's progress lines bundled with the exit code, so a
# clone that fully succeeded was still reported as CLONE_FAILED. Not
# redirecting at all avoids both problems at once.
#
# A second, separate case surfaced later: `git pull --ff-only` writes its
# "Already up to date." line to *stdout*, not stderr. Stdout from a native
# command is PowerShell's success stream, so when the caller assigns this
# function's result to a variable (`$pullExit = Invoke-GitNative @(...)`),
# that stdout line gets collected into the same stream as the trailing
# `return $LASTEXITCODE`, producing a 2-element result (e.g. "Already up to
# date." and 0) instead of a plain integer -- `-ne 0` against that
# collection is truthy, so a successful no-op pull was misreported as
# PULL_FAILED. Piping only stdout through `Out-Host` (not `2>&1 | Out-Host`,
# which re-triggers the stderr NativeCommandError problem above) sends that
# line straight to the console instead of the function's output stream,
# without touching $LASTEXITCODE.
function Invoke-GitNative([string[]]$GitArgs) {
    & git @GitArgs | Out-Host
    return $LASTEXITCODE
}

if (-not (Test-Path -LiteralPath $ClonePath)) {
    Write-Step "clone: $ClonePath not present, cloning $RemoteUrl (branch $Branch)"
    $cloneExit = Invoke-GitNative @('clone', '-b', $Branch, $RemoteUrl, $ClonePath)
    if ($cloneExit -ne 0) {
        Write-Output 'RESULT: CLONE_FAILED'
        exit 1
    }
} else {
    if (-not (Test-Path -LiteralPath $SyncStatusScript)) {
        Write-Output "RESULT: SYNC_SCRIPT_MISSING ($SyncStatusScript not found -- clone exists but looks unexpected, refusing to guess)"
        exit 1
    }
    $state = (& $SyncStatusScript -ClonePath $ClonePath -RemoteUrl $RemoteUrl -Branch $Branch -IgnorePatterns $IgnorePatterns | Select-Object -Last 1).ToString().Trim()
    Write-Step "sync-status: $state"
    # framework-lifecycle Install flow step 3: a DIRTY clone whose every change
    # is already on the remote (e.g. a publish wrote the remote and the same
    # local files without moving HEAD) is restored and then pulled below; any
    # unpublished change keeps the refusal, with the helper's per-path list.
    if ($state -eq 'DIRTY' -and (Test-Path -LiteralPath $RestorePublishedScript)) {
        $restoreOut = @(& $RestorePublishedScript -ClonePath $ClonePath -RemoteUrl $RemoteUrl -Branch $Branch -IgnorePatterns $IgnorePatterns)
        $restoreExit = $LASTEXITCODE
        $restoreOut | ForEach-Object { Write-Output "$_" }
        if ($restoreExit -eq 0) {
            $state = (& $SyncStatusScript -ClonePath $ClonePath -RemoteUrl $RemoteUrl -Branch $Branch -IgnorePatterns $IgnorePatterns | Select-Object -Last 1).ToString().Trim()
            Write-Step "sync-status after restore-published: $state"
        }
    }
    switch ($state) {
        'OUT_OF_DATE' {
            $pullExit = Invoke-GitNative @('-C', $ClonePath, 'pull', '--ff-only')
            if ($pullExit -ne 0) {
                Write-Output 'RESULT: PULL_FAILED'
                exit 1
            }
        }
        'OK' { }
        'LOCAL_AHEAD' { }
        'UNREACHABLE' {
            # Upstream unreachable is the normal state of a physically isolated machine: the clone exists, so
            # deploy from it without syncing, and say so (framework-lifecycle Install flow, UNREACHABLE).
            $notSynced = -join ([char[]](0x672A, 0x8207, 0x4E0A, 0x6E38, 0x540C, 0x6B65))
            Write-Output "NOTICE: sync-status=UNREACHABLE -- $notSynced (deploy-only from the local clone, no sync with upstream)"
        }
        'DIVERGED' {
            Write-Output 'RESULT: REFUSED (sync-status=DIVERGED) -- local clone and remote each have commits the other lacks; this needs a human decision (merge/rebase/reset), not an automatic pull, so nothing was touched'
            exit 1
        }
        default {
            Write-Output "RESULT: REFUSED (sync-status=$state) -- clone/remote not in a trustworthy state, not touching any deploy target"
            exit 1
        }
    }
}

$manifestRaw = [IO.File]::ReadAllText($ManifestPath, [Text.UTF8Encoding]::new($false))
$manifest = $manifestRaw | ConvertFrom-Json

$finalLines = @()
$blocked = @()

foreach ($item in $manifest.items) {
    $checkOut = (& $DeployItemScript -Op check -ItemId $item.id -ManifestPath $ManifestPath -ClonePath $ClonePath -HomeRoot $HomeRoot | Select-Object -Last 1).ToString().Trim()

    if ($checkOut -eq 'OK') {
        $finalLines += "$($item.id): OK"
        continue
    }
    if ($checkOut -eq 'CONFLICT' -or $checkOut -eq 'SOURCE_MISSING') {
        $finalLines += "$($item.id): $checkOut (not auto-resolved)"
        $blocked += "$($item.id): $checkOut"
        continue
    }

    & $DeployItemScript -Op create -ItemId $item.id -ManifestPath $ManifestPath -ClonePath $ClonePath -HomeRoot $HomeRoot | Out-Null
    $recheck = (& $DeployItemScript -Op check -ItemId $item.id -ManifestPath $ManifestPath -ClonePath $ClonePath -HomeRoot $HomeRoot | Select-Object -Last 1).ToString().Trim()
    $finalLines += "$($item.id): $checkOut -> $recheck"
    if ($recheck -ne 'OK') {
        $blocked += "$($item.id): still $recheck after create"
    }
}

Write-Step 'final per-item status'
$finalLines | ForEach-Object { Write-Output $_ }

if ($blocked.Count -gt 0) {
    Write-Output 'RESULT: PARTIAL -- some items need manual attention:'
    $blocked | ForEach-Object { Write-Output "  - $_" }
    exit 1
}

# Hook registration: deployed hook scripts do nothing until they are listed in
# settings.json, so the install flow registers them (idempotent, per-machine
# absolute paths computed inside ensure-hooks.ps1).
Write-Step 'ensure-hooks: register hooks listed in hooks-to-ensure.json'
$ensureScript = Join-Path $PSScriptRoot 'ensure-hooks.ps1'
$hooksManifest = Join-Path (Split-Path -Parent $ManifestPath) 'hooks-to-ensure.json'
& powershell -NoProfile -ExecutionPolicy Bypass -File $ensureScript -ManifestPath $hooksManifest -HomeRoot $HomeRoot | Out-Host
if ($LASTEXITCODE -ne 0) {
    Write-Output 'RESULT: PARTIAL -- hook registration incomplete (see ensure-hooks lines above)'
    exit 1
}

$resultTail = ''
if ($state -eq 'UNREACHABLE') { $resultTail = ' -- ' + (-join ([char[]](0x672A, 0x8207, 0x4E0A, 0x6E38, 0x540C, 0x6B65))) }
Write-Output ('RESULT: OK -- all manifest items deployed and verified, hooks registered' + $resultTail)
exit 0
