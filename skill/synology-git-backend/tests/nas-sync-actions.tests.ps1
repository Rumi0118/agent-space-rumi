# nas-sync-actions.tests.ps1
# Mode: Live
# SPEC-8.8  action registration and result form (static checks) plus one live no-CRLF round trip
# SPEC-8.7  non-ASCII content through the upload path
# Branch 3 (nas-side-actions, 2026-10-02) -- verifies the two new NAS-side
# actions added to synology-git-backend.ps1: nas-commit-native and
# sync-upload-ahead. Static source-text regex checks against the raw .ps1
# (same convention as nas-rev-sync.tests.ps1) for everything except
# no-crlf-pollution, which does one real live SSH round-trip against a
# disposable NAS test repo path (never the real agent-space-rumi repo).
#
# Usage: nas-sync-actions.tests.ps1 [-Only <scenario>]
#   scenarios: nas-commit-native-idempotent-noop
#              nas-commit-native-commit-push-reuses-core
#              sync-upload-ahead-single-commit
#              sync-upload-ahead-scp-then-stage
#              mutating-registration
#              no-crlf-pollution
#              all (default)

param([string]$Only = 'all')

$ErrorActionPreference = 'Stop'
$sgbAuditLog = Join-Path ([IO.Path]::GetTempPath()) "sgb-live-audit-$PID.log"   # b12: audit logs never go into the asset directory
$scriptPath = Join-Path (Split-Path $PSScriptRoot -Parent) 'synology-git-backend.ps1'
$src = [System.IO.File]::ReadAllText($scriptPath, [System.Text.Encoding]::UTF8)

$script:totalFailures = @()

function Assert-Equal {
    param($Expected, $Actual, [string]$Note)
    if ($Expected -ne $Actual) {
        $script:totalFailures += "$Note -- expected [$Expected] actual [$Actual]"
    }
}

function Assert-True {
    param([bool]$Condition, [string]$Note)
    if (-not $Condition) {
        $script:totalFailures += $Note
    }
}

function Get-CaseBody {
    # Extracts a single top-level `switch ($Action)` case body out of the raw
    # source. Bounded by the first subsequent line that is exactly a 4-space-
    # indented closing brace -- safe because every case body in this script
    # uses >=8-space indentation internally (verified against write-commit /
    # remove-commit / push-files), so a bare 4-space `    }` only ever occurs
    # at the case's own close.
    param([string]$Src, [string]$CaseName)
    # A case name can occur twice since b2 (the -DryRun preview switch and the real action switch):
    # take the longest body, which is the real action.
    $best = $null
    foreach ($m in [regex]::Matches($Src, "(?s)    '" + [regex]::Escape($CaseName) + "' \{(.*?)\r?\n    \}\r?\n")) {
        if ($null -eq $best -or $m.Groups[1].Value.Length -gt $best.Length) { $best = $m.Groups[1].Value }
    }
    return $best
}

# =========================================================================
if ($Only -eq 'nas-commit-native-idempotent-noop' -or $Only -eq 'all') {
    Write-Host "--- nas-commit-native-idempotent-noop ---"
    $body = Get-CaseBody -Src $src -CaseName 'nas-commit-native'
    Assert-True ($null -ne $body) "nas-commit-native case body must exist"
    if ($body) {
        Assert-True ($body -match 'git status --porcelain') "nas-commit-native must probe git status --porcelain"
        Assert-True ($body -match '\.Count -eq 0') "nas-commit-native must branch on a zero-count status check"
        Assert-True ($body -match 'no pending changes to commit \(idempotent no-op, no commit created\)') "nas-commit-native must print the idempotent no-op message mirroring remove-commit's convention"
    }
}

# =========================================================================
if ($Only -eq 'nas-commit-native-commit-push-reuses-core' -or $Only -eq 'all') {
    Write-Host "--- nas-commit-native-commit-push-reuses-core ---"
    $body = Get-CaseBody -Src $src -CaseName 'nas-commit-native'
    Assert-True ($null -ne $body) "nas-commit-native case body must exist"
    if ($body) {
        Assert-True ($body -match [regex]::Escape('Invoke-PublishCore') + '.*-PathList \$ncPathList') "nas-commit-native dirty-path branch must call Invoke-PublishCore with the caller-supplied -Paths list (-PathList $ncPathList) (scoped, never the stage-everything fallback)"
        $invokeCount = ([regex]::Matches($body, [regex]::Escape('Invoke-PublishCore -MessageText'))).Count
        Assert-Equal 1 $invokeCount "nas-commit-native must call Invoke-PublishCore exactly once"
        Assert-True ($body -notmatch "git commit -F") "nas-commit-native must NOT reimplement commit/push itself -- must go through Invoke-PublishCore only"
    }
    # Invoke-PublishCore has no stage-everything fallback any more (b4 / AC6): an empty -Paths is refused up front.
    Assert-True ($src -notmatch [regex]::Escape('Invoke-SSH -RemoteCmd "cd $RemoteRoot && git add -A"')) "Invoke-PublishCore must not contain the unscoped git add -A fallback"
}

# =========================================================================
if ($Only -eq 'sync-upload-ahead-single-commit' -or $Only -eq 'all') {
    Write-Host "--- sync-upload-ahead-single-commit ---"
    $body = Get-CaseBody -Src $src -CaseName 'sync-upload-ahead'
    Assert-True ($null -ne $body) "sync-upload-ahead case body must exist"
    if ($body) {
        $invokeCount = ([regex]::Matches($body, [regex]::Escape('Invoke-PublishCore -MessageText'))).Count
        Assert-Equal 1 $invokeCount "sync-upload-ahead must call Invoke-PublishCore exactly ONCE (uploads and deletes land in the same commit, never two separate commits)"
        Assert-True ($body -match '\$DeletePaths') "sync-upload-ahead must reference -DeletePaths"
        Assert-True ($body -match '\$FileMapFile') "sync-upload-ahead must reference -FileMapFile"
        # The single PathList fed to that one call must be built from
        # contributions of BOTH the upload side and the delete side.
        Assert-True ($body -match '(?s)suaScopeTargets\s*=\s*@\(\$suaWritten\)\s*\+\s*@\(\$suaDeleteList\)') "sync-upload-ahead's combined PathList scope must combine both uploaded paths and delete paths before the single commit"
    }
    Assert-True ($src -match '\[string\]\$DeletePaths') "-DeletePaths must be declared as a param on the script"
}

# =========================================================================
if ($Only -eq 'sync-upload-ahead-scp-then-stage' -or $Only -eq 'all') {
    Write-Host "--- sync-upload-ahead-scp-then-stage ---"
    $body = Get-CaseBody -Src $src -CaseName 'sync-upload-ahead'
    Assert-True ($null -ne $body) "sync-upload-ahead case body must exist"
    if ($body) {
        $idxTaxonomy = $body.IndexOf('Assert-TaxonomyAllowsWrite')  # retired in v2.24.0: must stay absent
        $idxBaseline = $body.IndexOf('Assert-BaselineAllowsWrite')
        $idxScp      = $body.IndexOf('& scp ')
        $idxGitRm    = $body.IndexOf('git rm')
        $idxCommit   = $body.IndexOf('Invoke-PublishCore -MessageText')

        Assert-True ($idxTaxonomy -lt 0) "sync-upload-ahead must not call the retired taxonomy precheck (dead code removed in v2.24.0)"
        Assert-True ($idxBaseline -ge 0) "sync-upload-ahead must run a baseline precheck"
        Assert-True ($idxScp -ge 0) "sync-upload-ahead must scp upload entries"
        Assert-True ($idxGitRm -ge 0) "sync-upload-ahead must git rm each -DeletePaths entry"
        Assert-True ($idxCommit -ge 0) "sync-upload-ahead must call Invoke-PublishCore"

        if ($idxBaseline -ge 0 -and $idxScp -ge 0) {
            Assert-True ($idxBaseline -lt $idxScp) "ALL baseline prechecks must complete before any scp begins"
        }
        if ($idxScp -ge 0 -and $idxGitRm -ge 0) {
            Assert-True ($idxScp -lt $idxGitRm) "scp uploads must happen before the delete-path git rm phase (matches push-files' scp-then-stage ordering, deletes layered on after)"
        }
        if ($idxGitRm -ge 0 -and $idxCommit -ge 0) {
            Assert-True ($idxGitRm -lt $idxCommit) "git rm deletes must complete before the single commit runs"
        }
        Assert-True ($body -match '--ignore-unmatch') "sync-upload-ahead's git rm must use --ignore-unmatch (idempotent-safe without a separate existence check)"

        # Phase-completeness: the baseline precheck loop must iterate over every
        # file-map entry BEFORE the scp loop begins at all -- i.e. separate foreach
        # loops, not one interleaved loop.
        $foreachCount = ([regex]::Matches($body, 'foreach\s*\(\$it in \$suaItems\)')).Count
        Assert-True ($foreachCount -ge 3) "sync-upload-ahead must have separate foreach loops over file-map entries for local-path resolution, baseline-precheck, and scp (prechecks complete for every entry before any scp begins)"
    }
}

# =========================================================================
if ($Only -eq 'mutating-registration' -or $Only -eq 'all') {
    Write-Host "--- mutating-registration ---"
    $mutMatch = [regex]::Match($src, "(?s)\`$mutatingActions = @\((.*?)\)")
    Assert-True $mutMatch.Success "could not locate `$mutatingActions array"
    if ($mutMatch.Success) {
        $mutText = $mutMatch.Groups[1].Value
        Assert-True ($mutText -match "'nas-commit-native'") "`$mutatingActions must contain 'nas-commit-native'"
        Assert-True ($mutText -match "'sync-upload-ahead'") "`$mutatingActions must contain 'sync-upload-ahead'"
    }

    $vsMatch = [regex]::Match($src, '(?s)\[ValidateSet\((.*?)\)\]\s*\[string\]\$Action')
    Assert-True $vsMatch.Success "could not locate -Action's ValidateSet block"
    if ($vsMatch.Success) {
        $vsText = $vsMatch.Groups[1].Value
        Assert-True ($vsText -match "'nas-commit-native'") "-Action ValidateSet must contain 'nas-commit-native'"
        Assert-True ($vsText -match "'sync-upload-ahead'") "-Action ValidateSet must contain 'sync-upload-ahead'"
    }

    $capMatch = [regex]::Match($src, "(?s)capabilities\s*=\s*@\((.*?)\)")
    Assert-True $capMatch.Success "could not locate describe's capabilities array"
    if ($capMatch.Success) {
        $capText = $capMatch.Groups[1].Value
        Assert-True ($capText -match "'nas-commit-native'") "describe capabilities must contain 'nas-commit-native'"
        Assert-True ($capText -match "'sync-upload-ahead'") "describe capabilities must contain 'sync-upload-ahead'"
    }

    Assert-True ($src -match "'nas-commit-native' \{") "dispatch switch must have a case for 'nas-commit-native'"
    Assert-True ($src -match "'sync-upload-ahead' \{") "dispatch switch must have a case for 'sync-upload-ahead'"
}

# =========================================================================
if ($Only -eq 'no-crlf-pollution' -or $Only -eq 'all') {
    Write-Host "--- no-crlf-pollution (live SSH, disposable NAS repo) ---"
    $RemoteHost = 'rumi725p.synology.me'
    $Port       = 23231
    $SshUser    = 'root'
    $SshKey     = Join-Path $env:USERPROFILE '.ssh\id_ed25519'
    $ts         = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
    $testRoot   = "/tmp/sgb-test-$ts"
    $bareRoot   = "$testRoot/bare.git"
    $workRoot   = "$testRoot/work"

    function Invoke-NasSsh {
        param([string]$Cmd)
        $prevEAP = $ErrorActionPreference
        $ErrorActionPreference = 'Continue'
        try {
            $out = & ssh -o LogLevel=ERROR -o StrictHostKeyChecking=accept-new -p $Port -i $SshKey "$SshUser@$RemoteHost" $Cmd
        } finally { $ErrorActionPreference = $prevEAP }
        return $out
    }

    $localTmp    = Join-Path $env:TEMP "sgb-crlf-test-$ts.txt"
    $fileMapPath = Join-Path $env:TEMP "sgb-crlf-filemap-$ts.json"
    $msgPath     = Join-Path $env:TEMP "sgb-crlf-msg-$ts.txt"

    try {
        Invoke-NasSsh "mkdir -p '$bareRoot' '$workRoot' && cd '$bareRoot' && git init --bare -q && cd '$workRoot' && git clone -q '$bareRoot' . && git config user.email t@t.co && git config user.name t && echo init > seed.txt && git add -A && git commit -q -m seed && git push -q origin master" | Out-Null

        # CJK chars built from code points (never embed raw CJK literals in a
        # .ps1 source file on this machine -- ps1-cjk-anchor-mojibake: that is
        # a real parse-time corruption case, distinct from the display-only
        # Get-Content mojibake caveat).
        $cjk = [string]([char]0x6e2c) + ([char]0x8a66)
        $rawContent = "line one`r`nline two CJK $cjk`r`n"
        $lfContent  = ($rawContent -replace "`r`n", "`n") -replace "`r", "`n"
        [IO.File]::WriteAllText($localTmp, $lfContent, [Text.UTF8Encoding]::new($false))

        $fileMapObj = @(@{ local = $localTmp.Replace('\', '/'); remote = 'crlf-check.txt' })
        [IO.File]::WriteAllText($fileMapPath, ($fileMapObj | ConvertTo-Json), [Text.UTF8Encoding]::new($false))
        [IO.File]::WriteAllText($msgPath, "test: crlf pollution check`n`nCo-Authored-By: Claude Sonnet 5 <noreply@anthropic.com>", [Text.UTF8Encoding]::new($false))

        & powershell -NoProfile -ExecutionPolicy Bypass -File $scriptPath `
            -Action sync-upload-ahead -RemoteHost $RemoteHost -Port $Port -SshUser $SshUser -SshKey $SshKey `
            -RemoteRoot $workRoot -FileMapFile $fileMapPath -MessageFile $msgPath -Force -AuditLogPath $sgbAuditLog | Out-Null
        Assert-Equal 0 $LASTEXITCODE "sync-upload-ahead live invocation against disposable NAS repo must succeed"

        $hexDump = Invoke-NasSsh "cd '$workRoot' && git show HEAD:crlf-check.txt | od -An -tx1"
        $hexFlat = ($hexDump -join ' ')
        Write-Host "  hex dump of committed blob: $hexFlat"
        Assert-True ($hexFlat -notmatch '(?i)(^|\s)0d(\s|$)') "committed blob must contain NO 0d (CR) byte -- hex dump: $hexFlat"
    } finally {
        Invoke-NasSsh "rm -rf '$testRoot'" | Out-Null
        Remove-Item -Path $localTmp, $fileMapPath, $msgPath -Force -ErrorAction SilentlyContinue
    }
}

# =========================================================================
if ($script:totalFailures.Count -gt 0) {
    Write-Host ("[FAIL] " + $script:totalFailures.Count + " issue(s) (`$Only=$Only):")
    foreach ($f in $script:totalFailures) { Write-Host ("  - " + $f) }
    exit 1
}

Write-Host "[PASS] nas-sync-actions (`$Only=$Only)"
exit 0
