# merge-ff.tests.ps1
# Mode: Live
# SPEC-8.6  stale baseline / dirty main tree refusals
# Live scenarios (disposable /tmp bare+work repos on the NAS, never a real repo) for merge-ff (v2.19.0) and the
# NAS-only branch case of delete-branch.
#   M1  clean tree, side branch ahead        -> fast-forwarded, HEAD == side branch, nothing pushed
#   M2  dirty tracked file                   -> refused, HEAD unchanged
#   M3  side branch diverged from master     -> refused (not a descendant), HEAD unchanged
#   M4  -BranchName origin/master, peer pushed -> fetched and fast-forwarded to upstream
#   M5  branch that does not exist           -> refused
#   M6  delete-branch of a merged NAS-only side branch -> OK, branch gone
# Usage: merge-ff.tests.ps1 [-Only <scenario-prefix>]
# Exit 0 = all GREEN. ASCII only on purpose.

param([string]$Only = 'all')

$ErrorActionPreference = 'Stop'
$sgbAuditLog = Join-Path ([IO.Path]::GetTempPath()) "sgb-live-audit-$PID.log"   # b12: audit logs never go into the asset directory
$scriptPath = Join-Path (Split-Path -Parent $PSScriptRoot) 'synology-git-backend.ps1'

$RemoteHost = 'rumi725p.synology.me'
$Port       = 23231
$SshUser    = 'root'
$SshKey     = Join-Path $env:USERPROFILE '.ssh\id_ed25519'
$ts         = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
$testRoot   = "/tmp/sgb-mf-$ts"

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
function Get-Head([string]$Work, [string]$Ref) { return ((Invoke-NasSsh "cd '$Work' && git rev-parse $Ref") -join '').Trim() }

try {
    if (Want 'M1') {
        Write-Host '--- M1 clean tree, side ahead'
        $w = New-Repo 'M1'
        $r = Invoke-Backend $w @('-Action','merge-ff','-BranchName','side')
        Assert-True ($r.Code -eq 0) "M1 must succeed (exit $($r.Code)): $(Get-Tail $r.Out)"
        Assert-True ((Get-Head $w 'HEAD') -eq (Get-Head $w 'side')) 'M1 HEAD must equal side'
        $o = ((Invoke-NasSsh "cd '$w' && git ls-remote origin refs/heads/master | cut -f1") -join '').Trim()
        Assert-True ($o -ne (Get-Head $w 'HEAD')) 'M1 must not push'
    }
    if (Want 'M2') {
        Write-Host '--- M2 dirty tree'
        $w = New-Repo 'M2'
        Invoke-NasSsh "cd '$w' && echo dirty > c.txt" | Out-Null
        $before = Get-Head $w 'HEAD'
        $r = Invoke-Backend $w @('-Action','merge-ff','-BranchName','side')
        Assert-True ($r.Code -ne 0) "M2 must refuse (exit $($r.Code)): $(Get-Tail $r.Out)"
        Assert-True ($r.Out -match 'uncommitted changes') "M2 must name the dirty tree: $(Get-Tail $r.Out)"
        Assert-True ((Get-Head $w 'HEAD') -eq $before) 'M2 HEAD must not move'
    }
    if (Want 'M3') {
        Write-Host '--- M3 diverged'
        $w = New-Repo 'M3'
        Invoke-NasSsh "cd '$w' && echo m > m.txt && git add -A && git commit -q -m masterown" | Out-Null
        $before = Get-Head $w 'HEAD'
        $r = Invoke-Backend $w @('-Action','merge-ff','-BranchName','side')
        Assert-True ($r.Code -ne 0) "M3 must refuse (exit $($r.Code)): $(Get-Tail $r.Out)"
        Assert-True ((Get-Head $w 'HEAD') -eq $before) 'M3 HEAD must not move'
    }
    if (Want 'M4') {
        Write-Host '--- M4 fast-forward to upstream'
        $w = New-Repo 'M4'
        Invoke-NasSsh "cd '$testRoot/M4/peer' && echo up > u.txt && git add -A && git commit -q -m up && git push -q origin master" | Out-Null
        $r = Invoke-Backend $w @('-Action','merge-ff','-BranchName','origin/master')
        Assert-True ($r.Code -eq 0) "M4 must succeed (exit $($r.Code)): $(Get-Tail $r.Out)"
        $o = ((Invoke-NasSsh "cd '$w' && git ls-remote origin refs/heads/master | cut -f1") -join '').Trim()
        Assert-True ((Get-Head $w 'HEAD') -eq $o) 'M4 HEAD must equal upstream master'
    }
    if (Want 'M5') {
        Write-Host '--- M5 missing branch'
        $w = New-Repo 'M5'
        $r = Invoke-Backend $w @('-Action','merge-ff','-BranchName','nope')
        Assert-True ($r.Code -ne 0) "M5 must refuse (exit $($r.Code)): $(Get-Tail $r.Out)"
        Assert-True ($r.Out -match 'does not exist') "M5 must say the branch does not exist: $(Get-Tail $r.Out)"
    }
    if (Want 'M6') {
        Write-Host '--- M6 delete-branch NAS-only branch'
        $w = New-Repo 'M6'
        Invoke-NasSsh "cd '$w' && git merge -q --ff-only side" | Out-Null
        $r = Invoke-Backend $w @('-Action','delete-branch','-BranchName','side')
        Assert-True ($r.Code -eq 0) "M6 must succeed (exit $($r.Code)): $(Get-Tail $r.Out)"
        Assert-True ($r.Out -match 'second hop skipped') "M6 must skip the second hop: $(Get-Tail $r.Out)"
        $b = ((Invoke-NasSsh "cd '$w' && git branch --list side") -join '').Trim()
        Assert-True ($b -eq '') "M6 branch side must be gone, got [$b]"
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
