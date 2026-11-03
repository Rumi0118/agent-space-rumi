# branch-sync.tests.ps1
# Mode: Live
# SPEC-8.6  stale baseline / dirty main tree refusals
# Live scenarios (disposable /tmp bare+work repos on the NAS, never a real repo) for branch-heads and push-branch (v2.29.0).
#   B1  branch-heads                          -> NAS master+side, upstream master only, nas_current master
#   B2  push-branch side (NAS only)           -> PUSHED, upstream side == NAS side
#   B3  push-branch side again                -> ALREADY_SYNCED, exit 0
#   B4  peer advanced side upstream           -> FETCHED, NAS side == upstream side
#   B5  upstream-only branch up1              -> FETCHED, NAS gains up1
#   B6  side diverged on NAS and upstream     -> FAILED DIVERGED, exit 1, both tips unchanged
#   B7  push-branch master (checked out)      -> SKIPPED_CHECKED_OUT, exit 0
#   B8  branch that exists nowhere            -> FAILED MISSING, exit 1
#   B9  -DryRun                               -> BLOCKED DRYRUN_UNSUPPORTED, exit 2
# Usage: branch-sync.tests.ps1 [-Only <scenario-prefix>]
# Exit 0 = all GREEN. ASCII only on purpose.

param([string]$Only = 'all')

$ErrorActionPreference = 'Stop'
$sgbAuditLog = Join-Path ([IO.Path]::GetTempPath()) "sgb-live-audit-$PID.log"
$scriptPath = Join-Path (Split-Path -Parent $PSScriptRoot) 'synology-git-backend.ps1'

$RemoteHost = 'rumi725p.synology.me'
$Port       = 23231
$SshUser    = 'root'
$SshKey     = Join-Path $env:USERPROFILE '.ssh\id_ed25519'
$ts         = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
$testRoot   = "/tmp/sgb-bs-$ts"

$script:failures = @()
function Assert-True([bool]$Cond, [string]$Note) { if (-not $Cond) { $script:failures += $Note } }

function Invoke-NasSsh([string]$Cmd) {
    $prev = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    try { $out = & ssh -o LogLevel=ERROR -o StrictHostKeyChecking=accept-new -p $Port -i $SshKey "$SshUser@$RemoteHost" $Cmd 2>&1 } finally { $ErrorActionPreference = $prev }
    return @($out | ForEach-Object { "$_" })
}

function New-Repo([string]$Name) {
    $bare = "$testRoot/$Name/bare.git"; $work = "$testRoot/$Name/work"; $peer = "$testRoot/$Name/peer"
    $cmd = "mkdir -p '$bare' '$work' '$peer' && cd '$bare' && git init --bare -q && cd '$work' && git clone -q '$bare' . 2>/dev/null; " +
        "git config user.email t@t.co && git config user.name t && git checkout -q -B master && " +
        "echo base > c.txt && git add -A && git commit -q -m seed && git push -q -u origin master && " +
        "git checkout -q -b side && echo side > s.txt && git add -A && git commit -q -m side && git checkout -q master && " +
        "cd '$peer' && git clone -q '$bare' . 2>/dev/null; git config user.email t@t.co && git config user.name t"
    Invoke-NasSsh $cmd | Out-Null
    return $work
}

function Invoke-Backend([string]$Work, [string[]]$Extra) {
    $prev = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    try {
        $out = & powershell -NoProfile -ExecutionPolicy Bypass -File $scriptPath -RemoteHost $RemoteHost -Port $Port -SshUser $SshUser -SshKey $SshKey -RemoteRoot $Work -AuditLogPath $sgbAuditLog @Extra 2>&1
        $code = $LASTEXITCODE
    } finally { $ErrorActionPreference = $prev }
    return [pscustomobject]@{ Code = $code; Out = (($out | ForEach-Object { "$_" }) -join "`n") }
}
function Want([string]$Id) { return ($Only -eq 'all' -or $Id -like "$Only*") }
function Get-Tail([string]$Out) { return (($Out -split "`n") | Select-Object -Last 3) -join ' / ' }
function Get-Sha([string]$Dir, [string]$Ref) { return ((Invoke-NasSsh "cd '$Dir' && git rev-parse -q --verify $Ref") -join '').Trim() }
function Get-UpSha([string]$Work, [string]$B) { return ((Invoke-NasSsh "cd '$Work' && git ls-remote origin refs/heads/$B | cut -f1") -join '').Trim() }

try {
    $w = New-Repo 'A'
    $peer = "$testRoot/A/peer"
    if (Want 'B1') {
        Write-Host '--- B1 branch-heads'
        $r = Invoke-Backend $w @('-Action','branch-heads')
        Assert-True ($r.Code -eq 0) "B1 must succeed (exit $($r.Code)): $(Get-Tail $r.Out)"
        $j = ($r.Out -split "`n" | Where-Object { $_ -like '{*' } | Select-Object -Last 1) | ConvertFrom-Json
        Assert-True ($j.nas_current -eq 'master') "B1 nas_current must be master, got [$($j.nas_current)]"
        Assert-True ($j.nas.side -eq (Get-Sha $w 'side')) 'B1 nas.side must be the NAS side sha'
        Assert-True ($j.nas.master -and $j.upstream.master -eq $j.nas.master) 'B1 master must be listed on both hops'
        Assert-True (-not $j.upstream.side) 'B1 upstream must not list side yet'
    }
    if (Want 'B2') {
        Write-Host '--- B2 push NAS-only branch'
        $r = Invoke-Backend $w @('-Action','push-branch','-BranchName','side')
        Assert-True ($r.Code -eq 0) "B2 must succeed (exit $($r.Code)): $(Get-Tail $r.Out)"
        Assert-True ($r.Out -match 'BRANCH side PUSHED') "B2 must report PUSHED: $(Get-Tail $r.Out)"
        Assert-True ((Get-UpSha $w 'side') -eq (Get-Sha $w 'side')) 'B2 upstream side must equal NAS side'
    }
    if (Want 'B3') {
        Write-Host '--- B3 already synced'
        $r = Invoke-Backend $w @('-Action','push-branch','-BranchName','side')
        Assert-True ($r.Code -eq 0) "B3 must exit 0 (exit $($r.Code)): $(Get-Tail $r.Out)"
        Assert-True ($r.Out -match '"status":"ALREADY_SYNCED"') "B3 must be ALREADY_SYNCED: $(Get-Tail $r.Out)"
    }
    if (Want 'B4') {
        Write-Host '--- B4 upstream ahead'
        Invoke-NasSsh "cd '$peer' && git fetch -q origin && git checkout -q -B side origin/side && echo p > p.txt && git add -A && git commit -q -m peer && git push -q origin side" | Out-Null
        $r = Invoke-Backend $w @('-Action','push-branch','-BranchName','side')
        Assert-True ($r.Code -eq 0) "B4 must succeed (exit $($r.Code)): $(Get-Tail $r.Out)"
        Assert-True ($r.Out -match 'BRANCH side FETCHED') "B4 must report FETCHED: $(Get-Tail $r.Out)"
        Assert-True ((Get-Sha $w 'side') -eq (Get-UpSha $w 'side')) 'B4 NAS side must equal upstream side'
    }
    if (Want 'B5') {
        Write-Host '--- B5 upstream-only branch'
        Invoke-NasSsh "cd '$peer' && git checkout -q -b up1 && echo u > u.txt && git add -A && git commit -q -m up1 && git push -q origin up1" | Out-Null
        $r = Invoke-Backend $w @('-Action','push-branch','-BranchName','up1')
        Assert-True ($r.Code -eq 0) "B5 must succeed (exit $($r.Code)): $(Get-Tail $r.Out)"
        Assert-True ((Get-Sha $w 'refs/heads/up1') -eq (Get-UpSha $w 'up1')) 'B5 NAS must gain up1 at the upstream sha'
    }
    if (Want 'B6') {
        Write-Host '--- B6 diverged'
        Invoke-NasSsh "cd '$w' && git checkout -q side && echo n > n.txt && git add -A && git commit -q -m nasown && git checkout -q master" | Out-Null
        Invoke-NasSsh "cd '$peer' && git checkout -q side && echo q > q.txt && git add -A && git commit -q -m peerown && git push -q origin side" | Out-Null
        $nasBefore = Get-Sha $w 'side'; $upBefore = Get-UpSha $w 'side'
        $r = Invoke-Backend $w @('-Action','push-branch','-BranchName','side')
        Assert-True ($r.Code -eq 1) "B6 must fail with exit 1 (exit $($r.Code)): $(Get-Tail $r.Out)"
        Assert-True ($r.Out -match 'BRANCH side DIVERGED') "B6 must report DIVERGED: $(Get-Tail $r.Out)"
        Assert-True ((Get-Sha $w 'side') -eq $nasBefore -and (Get-UpSha $w 'side') -eq $upBefore) 'B6 both tips must be unchanged'
    }
    if (Want 'B7') {
        Write-Host '--- B7 checked-out branch'
        $r = Invoke-Backend $w @('-Action','push-branch','-BranchName','master')
        Assert-True ($r.Code -eq 0) "B7 must exit 0 (exit $($r.Code)): $(Get-Tail $r.Out)"
        Assert-True ($r.Out -match 'BRANCH master SKIPPED_CHECKED_OUT') "B7 must skip master: $(Get-Tail $r.Out)"
    }
    if (Want 'B8') {
        Write-Host '--- B8 missing branch'
        $r = Invoke-Backend $w @('-Action','push-branch','-BranchName','nope')
        Assert-True ($r.Code -eq 1) "B8 must fail with exit 1 (exit $($r.Code)): $(Get-Tail $r.Out)"
        Assert-True ($r.Out -match 'BRANCH nope MISSING') "B8 must report MISSING: $(Get-Tail $r.Out)"
    }
    if (Want 'B9') {
        Write-Host '--- B9 DryRun'
        $r = Invoke-Backend $w @('-Action','push-branch','-BranchName','side','-DryRun')
        Assert-True ($r.Code -eq 2) "B9 must exit 2 (exit $($r.Code)): $(Get-Tail $r.Out)"
        Assert-True ($r.Out -match 'DRYRUN_UNSUPPORTED') "B9 must be DRYRUN_UNSUPPORTED: $(Get-Tail $r.Out)"
    }
} finally {
    Invoke-NasSsh "rm -rf '$testRoot'" | Out-Null
}

if ($script:failures.Count -gt 0) {
    Write-Host ''
    Write-Host "FAIL: $($script:failures.Count) assertion(s)"
    $script:failures | ForEach-Object { Write-Host "  - $_" }
    exit 1
}
Write-Host 'GREEN: all scenarios passed'
exit 0
