# hook-pretooluse-version-check.ps1
# =============================================================================
# PreToolUse hook: enforces baseline version-check on Edit / Write /
# MultiEdit / NotebookEdit against files governed by synology-git-backend
# (i.e., co-located with a `<file>.basehash` sidecar).
#
# Semantics:
#   - Tool not in {Edit, Write, MultiEdit, NotebookEdit}      -> allow (exit 0)
#   - No file_path or file path unresolvable                  -> allow (exit 0)
#   - No sidecar `<file>.basehash`                            -> allow (exit 0)
#   - Local sha256 != sidecar sha (edits in progress)         -> allow (exit 0)
#   - Local sha256 == sidecar sha AND remote HEAD moved since
#     last known head (from auto-sync-cache.json)             -> DENY (exit 2)
#   - Otherwise                                                -> allow (exit 0)
#
# Deny output uses the documented Claude Code contract:
#   {"hookSpecificOutput":{"hookEventName":"PreToolUse",
#     "permissionDecision":"deny","permissionDecisionReason":"..."}}
#
# STUB MODE (used by tests):
#   $env:SGB_VERSION_CHECK_STUB_HEAD   -> file whose content = "remote HEAD"
#   $env:SGB_VERSION_CHECK_STUB_CACHE  -> file whose JSON has {lastKnownHead}
# When set, real SSH rev-parse is skipped and cache is read from stub path.
#
# Never blocks on internal error; failure paths exit 0 to avoid breaking
# unrelated Edits.
# =============================================================================

$ErrorActionPreference = 'Stop'

function Emit-Allow { exit 0 }

function Emit-Deny([string]$reason) {
    $obj = @{
        hookSpecificOutput = @{
            hookEventName            = 'PreToolUse'
            permissionDecision       = 'deny'
            permissionDecisionReason = $reason
        }
    }
    ($obj | ConvertTo-Json -Compress -Depth 5)
    exit 2
}

try {
    $stdin = [Console]::In.ReadToEnd()
    if (-not $stdin) { Emit-Allow }

    $payload = $stdin | ConvertFrom-Json
    $toolName = $payload.tool_name
    if ($toolName -notin @('Edit','Write','MultiEdit','NotebookEdit')) { Emit-Allow }

    $filePath = $payload.tool_input.file_path
    if (-not $filePath) { Emit-Allow }
    if (-not (Test-Path -LiteralPath $filePath)) { Emit-Allow }

    $sidecar = "$filePath.basehash"
    if (-not (Test-Path -LiteralPath $sidecar)) { Emit-Allow }

    # Compute local sha256
    $localSha = (Get-FileHash -Algorithm SHA256 -LiteralPath $filePath).Hash.ToLowerInvariant()

    # Parse sidecar sha (supports either raw hex or "sha256=<hex>")
    $sidecarRaw = (Get-Content -LiteralPath $sidecar -Raw).Trim()
    if ($sidecarRaw -match 'sha256=([0-9a-fA-F]+)') {
        $sidecarSha = $Matches[1].ToLowerInvariant()
    } else {
        $sidecarSha = ($sidecarRaw -replace '[^0-9a-fA-F]','').ToLowerInvariant()
    }

    # Local edits in progress? Don't interrupt user.
    if ($localSha -ne $sidecarSha) { Emit-Allow }

    # Locate cache + resolve remote HEAD
    if ($env:SGB_VERSION_CHECK_STUB_CACHE) {
        $cachePath = $env:SGB_VERSION_CHECK_STUB_CACHE
    } else {
        $cachePath = Join-Path $PSScriptRoot '..\auto-sync-cache.json'
    }
    if (-not (Test-Path -LiteralPath $cachePath)) { Emit-Allow }

    $cacheObj = Get-Content -LiteralPath $cachePath -Raw | ConvertFrom-Json
    $lastKnownHead = $cacheObj.lastKnownHead
    if (-not $lastKnownHead) { Emit-Allow }

    if ($env:SGB_VERSION_CHECK_STUB_HEAD) {
        $remoteHead = (Get-Content -LiteralPath $env:SGB_VERSION_CHECK_STUB_HEAD -Raw).Trim()
    } else {
        # Real remote check: call backend rev-parse. Deferred: without identity
        # params inside this hook, we can't know which repo to hit. For now,
        # only trigger real check when a companion identity file exists.
        $identityFile = Join-Path $PSScriptRoot '..\identity.local.json'
        if (-not (Test-Path -LiteralPath $identityFile)) { Emit-Allow }
        $id = Get-Content -LiteralPath $identityFile -Raw | ConvertFrom-Json
        $backend = Join-Path $PSScriptRoot '..\synology-git-backend.ps1'
        $remoteHead = & $backend -Action rev-parse `
            -RemoteHost $id.RemoteHost -Port $id.Port -SshUser $id.SshUser `
            -SshKey $id.SshKey -RemoteRoot $id.RemoteRoot 2>$null
        $remoteHead = ($remoteHead -join '').Trim()
        if (-not $remoteHead) { Emit-Allow }
    }

    if ($remoteHead -eq $lastKnownHead) { Emit-Allow }

    # Remote ahead + no local edits => stale, deny.
    $reason = @(
        "[version-check] remote ahead of last-known baseline for $filePath",
        "  lastKnownHead=$lastKnownHead  remoteHead=$remoteHead",
        "  sync first: & synology-git-backend.ps1 -Action read -RemotePath <path> -LocalFile `"$filePath`" ...",
        "  then retry the Edit/Write."
    ) -join "`n"
    Emit-Deny $reason
}
catch {
    # Never block on internal error.
    Emit-Allow
}
