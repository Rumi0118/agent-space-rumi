# rebase-continue.tests.ps1
# Mode: Live
# SPEC-8.6  concurrent peer push, conflicting rebase
# Live scenarios (disposable /tmp bare+work repos on the NAS, never a real repo) for the rebase-continue action (v2.18.0).
# Each repo is left mid-rebase on c.txt: work commits c.txt, a peer pushes a conflicting c.txt, work runs pull --rebase.
#   R1  no rebase in progress                  -> refused (exit != 0), nothing pushed
#   R2  -Paths not equal to the unmerged set   -> refused, rebase still in progress
#   R3  conflict markers still in the file     -> refused, rebase still in progress
#   R4  resolved file + exact -Paths           -> rebase finished, HEAD pushed, resolved content on origin
#   R5  upstream moved while stuck (push rejected) -> integrates once (pull --rebase), pushes (v2.18.1)
#   R6  no rebase, unpushed commit, no -Paths  -> push step only, HEAD pushed (v2.18.1)
# Usage: rebase-continue.tests.ps1 [-Only <scenario-prefix>]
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
$testRoot   = "/tmp/sgb-rc-$ts"

$script:failures = @()
function Assert-True([bool]$Cond, [string]$Note) { if (-not $Cond) { $script:failures += $Note } }

function Invoke-NasSsh([string]$Cmd) {
    $prev = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    try { $out = & ssh -o LogLevel=ERROR -o StrictHostKeyChecking=accept-new -p $Port -i $SshKey "$SshUser@$RemoteHost" $Cmd 2>&1 } finally { $ErrorActionPreference = $prev }
    return @($out | ForEach-Object { "$_" })
}

function New-Repo([string]$Name, [bool]$Conflict) {
    $bare = "$testRoot/$Name/bare.git"; $work = "$testRoot/$Name/work"; $peer = "$testRoot/$Name/peer"
    $cmd = "mkdir -p '$bare' '$work' '$peer' && cd '$bare' && git init --bare -q && cd '$work' && git clone -q '$bare' . 2>/dev/null; " +
        "git config user.email t@t.co && git config user.name t && git checkout -q -B master && " +
        "echo base > c.txt && git add -A && git commit -q -m seed && git push -q -u origin master && " +
        "cd '$peer' && git clone -q '$bare' . 2>/dev/null; git config user.email t@t.co && git config user.name t && " +
        "echo peer > c.txt && git add -A && git commit -q -m peer && git push -q origin master"
    if ($Conflict) {
        $cmd += " && cd '$work' && echo mine > c.txt && git commit -q -am mine && (git pull -q --rebase origin master >/dev/null 2>&1; true)"
    }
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

function Test-InRebase([string]$Work) {
    $r = (Invoke-NasSsh ("cd '$Work' && for d in rebase-merge rebase-apply; do test -d " + '"$(git rev-parse --git-path $d)"' + " && echo yes; done; true")) -join ''
    return ($r -match 'yes')
}
function Want([string]$Id) { return ($Only -eq 'all' -or $Id -like "$Only*") }
function Get-Tail([string]$Out) { return (($Out -split "`n") | Select-Object -Last 3) -join ' / ' }

try {
    if (Want 'R1') {
        Write-Host '--- R1 no rebase in progress'
        $w = New-Repo 'R1' $false
        $r = Invoke-Backend $w @('-Action','rebase-continue','-BranchName','master','-Paths','c.txt')
        Assert-True ($r.Code -ne 0) "R1 must refuse (exit $($r.Code)): $(Get-Tail $r.Out)"
        Assert-True ($r.Out -match 'no rebase in progress') "R1 must say no rebase in progress: $(Get-Tail $r.Out)"
    }
    if (Want 'R2') {
        Write-Host '--- R2 -Paths mismatch'
        $w = New-Repo 'R2' $true
        Assert-True (Test-InRebase $w) 'R2 setup must leave a rebase in progress'
        Invoke-NasSsh "cd '$w' && echo resolved > c.txt" | Out-Null
        $r = Invoke-Backend $w @('-Action','rebase-continue','-BranchName','master','-Paths','other.txt')
        Assert-True ($r.Code -ne 0) "R2 must refuse (exit $($r.Code)): $(Get-Tail $r.Out)"
        Assert-True ($r.Out -match 'must equal the unmerged set') "R2 must name the unmerged set: $(Get-Tail $r.Out)"
        Assert-True (Test-InRebase $w) 'R2 rebase must still be in progress'
    }
    if (Want 'R3') {
        Write-Host '--- R3 conflict markers remain'
        $w = New-Repo 'R3' $true
        $r = Invoke-Backend $w @('-Action','rebase-continue','-BranchName','master','-Paths','c.txt')
        Assert-True ($r.Code -ne 0) "R3 must refuse (exit $($r.Code)): $(Get-Tail $r.Out)"
        Assert-True ($r.Out -match 'conflict markers remain') "R3 must report markers: $(Get-Tail $r.Out)"
        Assert-True (Test-InRebase $w) 'R3 rebase must still be in progress'
    }
    if (Want 'R4') {
        Write-Host '--- R4 resolved + exact -Paths'
        $w = New-Repo 'R4' $true
        Invoke-NasSsh "cd '$w' && printf 'peer\nmine\n' > c.txt" | Out-Null
        $r = Invoke-Backend $w @('-Action','rebase-continue','-BranchName','master','-Paths','c.txt')
        Assert-True ($r.Code -eq 0) "R4 must succeed (exit $($r.Code)): $(Get-Tail $r.Out)"
        Assert-True (-not (Test-InRebase $w)) 'R4 rebase must be finished'
        $h = ((Invoke-NasSsh "cd '$w' && git rev-parse HEAD") -join '').Trim()
        $o = ((Invoke-NasSsh "cd '$w' && git ls-remote origin refs/heads/master | cut -f1") -join '').Trim()
        Assert-True ($h -eq $o) "R4 HEAD must be pushed (HEAD $h, origin $o)"
        $c = ((Invoke-NasSsh "cd '$w' && git show origin/master:c.txt 2>/dev/null || git --git-dir='$testRoot/R4/bare.git' show master:c.txt") -join '|').Trim()
        Assert-True ($c -eq 'peer|mine') "R4 origin c.txt must hold the resolved content, got [$c]"
    }
    if (Want 'R5') {
        Write-Host '--- R5 upstream moved while stuck'
        $w = New-Repo 'R5' $true
        Invoke-NasSsh "cd '$w' && printf 'peer\nmine\n' > c.txt && cd '$testRoot/R5/peer' && echo other > d.txt && git add -A && git commit -q -m other && git push -q origin master" | Out-Null
        $r = Invoke-Backend $w @('-Action','rebase-continue','-BranchName','master','-Paths','c.txt')
        Assert-True ($r.Code -eq 0) "R5 must succeed (exit $($r.Code)): $(Get-Tail $r.Out)"
        Assert-True ($r.Out -match 'Push rejected; integrating') "R5 must report the integrate step: $(Get-Tail $r.Out)"
        $h = ((Invoke-NasSsh "cd '$w' && git rev-parse HEAD") -join '').Trim()
        $o = ((Invoke-NasSsh "cd '$w' && git ls-remote origin refs/heads/master | cut -f1") -join '').Trim()
        Assert-True ($h -eq $o) "R5 HEAD must be pushed (HEAD $h, origin $o)"
        $d = ((Invoke-NasSsh "cd '$w' && cat d.txt") -join '').Trim()
        Assert-True ($d -eq 'other') "R5 upstream commit must be integrated, d.txt=[$d]"
    }
    if (Want 'R6') {
        Write-Host '--- R6 no rebase, unpushed commit'
        $w = New-Repo 'R6' $false
        Invoke-NasSsh "cd '$w' && git pull -q --rebase origin master && echo extra > e.txt && git add -A && git commit -q -m extra" | Out-Null
        $r = Invoke-Backend $w @('-Action','rebase-continue','-BranchName','master')
        Assert-True ($r.Code -eq 0) "R6 must succeed (exit $($r.Code)): $(Get-Tail $r.Out)"
        Assert-True ($r.Out -match 'unpushed commit') "R6 must report the push-only path: $(Get-Tail $r.Out)"
        $h = ((Invoke-NasSsh "cd '$w' && git rev-parse HEAD") -join '').Trim()
        $o = ((Invoke-NasSsh "cd '$w' && git ls-remote origin refs/heads/master | cut -f1") -join '').Trim()
        Assert-True ($h -eq $o) "R6 HEAD must be pushed (HEAD $h, origin $o)"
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
