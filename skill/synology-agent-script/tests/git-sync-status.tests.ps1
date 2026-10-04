# git-sync-status.tests.ps1
# Exercises synology-agent-script.ps1 -Action git-sync-status against pure local
# bare-repo fixtures -- no SSH/NAS dependency for the local-leg section (Branch 1
# Verification guidance: local-only bare-repo fixtures, no real agent-space-rumi repo).
#
# Usage: -Only local-leg | six-way | jsonout | all   (default: all)
# Exit: 0 pass, 1 fail

param([string]$Only = 'all')

$ErrorActionPreference = 'Stop'
$failures = @()
$root = Join-Path $PSScriptRoot '..'
$scriptPath = Join-Path $root 'script\synology-agent-script.ps1'

if (-not (Test-Path -LiteralPath $scriptPath)) {
    Write-Host "[FAIL] 1 issue(s):"
    Write-Host "  - synology-agent-script.ps1 missing: $scriptPath"
    exit 1
}

function New-TempDir {
    $p = Join-Path ([IO.Path]::GetTempPath()) ("gss-test-" + [Guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $p | Out-Null
    return $p
}

function Invoke-GitQuiet {
    # Native git calls emit routine chatter on stderr (e.g. "cloned an empty
    # repository"); under $ErrorActionPreference='Stop' that becomes a
    # terminating error once redirected. Flip EAP to 'Continue' around the
    # call (same pattern as synology-git-backend.ps1's Invoke-SSH).
    param([string[]]$GitArgs)
    $prevEAP = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try { & git @GitArgs 2>&1 | Out-Null } finally { $ErrorActionPreference = $prevEAP }
}

function New-BareFixture {
    # <tmp>/nas.git = bare repo standing in for the NAS working tree's origin;
    # <tmp>/clone   = local clone with origin -> nas.git (plain local-path remote, no SSH).
    $tmp = New-TempDir
    $nas = Join-Path $tmp 'nas.git'
    $clone = Join-Path $tmp 'clone'
    $seed = Join-Path $tmp 'seed'

    Invoke-GitQuiet @('init', '-q', '--bare', $nas)
    Invoke-GitQuiet @('init', '-q', '-b', 'master', $seed)

    Push-Location $seed
    try {
        git config user.email test@example.com
        git config user.name test
        Set-Content -Path (Join-Path $seed 'f.txt') -Value 'v1' -NoNewline -Encoding ASCII
        git add -A
        git commit -q -m init
        git remote add origin $nas
        Invoke-GitQuiet @('push', '-q', 'origin', 'HEAD:master')
    } finally { Pop-Location }

    Invoke-GitQuiet @('clone', '-q', $nas, $clone)
    Push-Location $clone
    try {
        git config user.email test@example.com
        git config user.name test
        Invoke-GitQuiet @('checkout', '-q', '-B', 'master')
    } finally { Pop-Location }

    return [ordered]@{ tmp = $tmp; nas = $nas; clone = $clone; seed = $seed }
}

function Remove-Fixture($f) {
    if ($f -and (Test-Path $f.tmp)) { Remove-Item $f.tmp -Recurse -Force -ErrorAction SilentlyContinue }
}

function Invoke-GitSyncStatus {
    param([string]$ClonePath, [string]$RemoteRoot, [switch]$JsonOut)
    $cmdArgs = @('-NoProfile','-ExecutionPolicy','Bypass','-File',$scriptPath,
                 '-Action','git-sync-status','-RepoName','fixture-repo',
                 '-ClonePath',$ClonePath,'-RemoteRoot',$RemoteRoot,'-Branch','master')
    if ($JsonOut) { $cmdArgs += @('-JsonOut','1') }
    $prevEAP = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try { $out = & powershell.exe @cmdArgs 2>&1 } finally { $ErrorActionPreference = $prevEAP }
    return ($out -join "`n")
}

if ($Only -eq 'local-leg' -or $Only -eq 'all') {
    $f = New-BareFixture
    try {
        $out = Invoke-GitSyncStatus -ClonePath $f.clone -RemoteRoot $f.nas -JsonOut
        $parsed = $null
        try { $parsed = $out | ConvertFrom-Json } catch { }
        if (-not $parsed) {
            $failures += "local-leg clean-clone: output not valid JSON -- $out"
        } else {
            if (-not $parsed.local) { $failures += "local-leg clean-clone: missing .local in output -- $out" }
            else {
                if ($parsed.local.has_clone -ne $true) { $failures += "local-leg clean-clone: expected has_clone true, got $($parsed.local.has_clone)" }
                if ($parsed.local.dirty -ne $false)    { $failures += "local-leg clean-clone: expected dirty=false, got $($parsed.local.dirty)" }
                if (-not $parsed.local.head_sha)       { $failures += "local-leg clean-clone: expected non-empty head_sha" }
            }
        }

        $missingClonePath = Join-Path $f.tmp 'does-not-exist'
        $out2 = Invoke-GitSyncStatus -ClonePath $missingClonePath -RemoteRoot $f.nas -JsonOut
        $parsed2 = $null
        try { $parsed2 = $out2 | ConvertFrom-Json } catch { }
        if (-not $parsed2 -or -not $parsed2.local -or $parsed2.local.has_clone -ne $false) {
            $failures += "local-leg missing-clone: expected local.has_clone=false, got -- $out2"
        }

        Set-Content -Path (Join-Path $f.clone 'f.txt') -Value 'dirty-change' -NoNewline -Encoding ASCII
        $out3 = Invoke-GitSyncStatus -ClonePath $f.clone -RemoteRoot $f.nas -JsonOut
        $parsed3 = $null
        try { $parsed3 = $out3 | ConvertFrom-Json } catch { }
        if (-not $parsed3 -or -not $parsed3.local -or $parsed3.local.dirty -ne $true) {
            $failures += "local-leg dirty-clone: expected local.dirty=true after edit, got -- $out3"
        }
    } finally { Remove-Fixture $f }
}

if ($Only -eq 'six-way' -or $Only -eq 'all') {
    # Pure-logic test: dot-source the script with a safe no-op action (describe,
    # no SSH/config dependency) so Get-SyncClassification lands in this scope,
    # then feed it synthetic local/nas leg hashtables directly -- no git fixture,
    # no SSH, no NAS dependency (NAS-vs-upstream ahead/behind can't be faked via
    # a local bare repo anyway; see production Get-NasLeg for the real wiring).
    . $scriptPath -Action describe | Out-Null

    function New-LocalLeg {
        param([bool]$HasClone = $true, [bool]$Dirty = $false, [int]$Ahead = 0, [int]$Behind = 0)
        @{ has_clone = $HasClone; dirty = $Dirty; ahead = $Ahead; behind = $Behind }
    }
    function New-NasLeg {
        param([bool]$Dirty = $false, [bool]$Reachable = $true)
        @{ dirty = $Dirty; reachable = $Reachable }
    }
    function Assert-Classification {
        param($Local, $Nas, [string]$Expected, [string]$Label)
        $got = Get-SyncClassification -Local $Local -Nas $Nas
        if ($got -ne $Expected) {
            $script:failures += "six-way ${Label}: expected $Expected, got $got"
        }
    }

    Assert-Classification (New-LocalLeg -HasClone $false) (New-NasLeg) 'NO_LOCAL_CLONE' 'no-clone'
    Assert-Classification (New-LocalLeg -Dirty $true)      (New-NasLeg) 'DIRTY' 'local-dirty'
    Assert-Classification (New-LocalLeg)                   (New-NasLeg -Dirty $true) 'DIRTY' 'nas-dirty'
    Assert-Classification (New-LocalLeg)                   (New-NasLeg) 'OK' 'clean-synced'
    Assert-Classification (New-LocalLeg -Ahead 2)           (New-NasLeg) 'LOCAL_AHEAD' 'local-ahead'
    Assert-Classification (New-LocalLeg -Behind 3)          (New-NasLeg) 'LOCAL_BEHIND' 'local-behind'
    Assert-Classification (New-LocalLeg -Ahead 1 -Behind 1) (New-NasLeg) 'DIVERGED' 'diverged'
    Assert-Classification (New-LocalLeg)                    (New-NasLeg -Reachable $false) 'NAS_UNREACHABLE' 'nas-unreachable'
    Assert-Classification (New-LocalLeg -Dirty $true)       (New-NasLeg -Reachable $false) 'DIRTY' 'dirty-wins-over-unreachable'
}

if ($Only -eq 'jsonout' -or $Only -eq 'all') {
    # RemoteRoot here is a Windows fixture path (not POSIX), so the NAS leg
    # short-circuits to reachable=false -- this section only asserts the JSON
    # *shape* (required fields present), not live NAS values; six-way already
    # covers classification logic and local-leg already covers local-leg values.
    $f = New-BareFixture
    try {
        $out = Invoke-GitSyncStatus -ClonePath $f.clone -RemoteRoot $f.nas -JsonOut
        $parsed = $null
        try { $parsed = $out | ConvertFrom-Json } catch { }
        if (-not $parsed) {
            $failures += "jsonout: output not valid JSON -- $out"
        } else {
            if (-not $parsed.classification) { $failures += "jsonout: missing .classification -- $out" }
            if (-not $parsed.repo_name)       { $failures += "jsonout: missing .repo_name -- $out" }
            if (-not $parsed.branch)          { $failures += "jsonout: missing .branch -- $out" }
            if (-not $parsed.local)           { $failures += "jsonout: missing .local -- $out" }
            else {
                foreach ($field in @('ahead','behind','dirty_files')) {
                    if ($null -eq $parsed.local.$field) { $failures += "jsonout: missing .local.$field -- $out" }
                }
            }
            if (-not $parsed.nas)             { $failures += "jsonout: missing .nas -- $out" }
            else {
                foreach ($field in @('ahead','behind','dirty_files')) {
                    if ($null -eq $parsed.nas.$field) { $failures += "jsonout: missing .nas.$field -- $out" }
                }
            }
        }

        $textOut = Invoke-GitSyncStatus -ClonePath $f.clone -RemoteRoot $f.nas
        $textParsed = $null
        try { $textParsed = $textOut | ConvertFrom-Json } catch { }
        if ($textParsed) { $failures += "jsonout: text-mode (no -JsonOut) output was valid JSON, expected human-readable text -- $textOut" }
        if ($textOut -notmatch '=== git-sync-status:') { $failures += "jsonout: text-mode output missing header line -- $textOut" }
        if ($textOut -notmatch 'classification:')      { $failures += "jsonout: text-mode output missing classification line -- $textOut" }
    } finally { Remove-Fixture $f }
}

if ($failures.Count -gt 0) {
    Write-Host ("[FAIL] " + $failures.Count + " issue(s):")
    foreach ($f2 in $failures) { Write-Host ("  - " + $f2) }
    exit 1
}
Write-Host "[PASS] git-sync-status ($Only)"
exit 0
