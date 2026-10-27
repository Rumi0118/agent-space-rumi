# publish-pull-autostash.tests.ps1
# Mode: Live
# SPEC-8.6  concurrent peer changes during publish (pull --rebase --autostash)
# Live scenarios (disposable /tmp bare+work repos on the NAS, never the real
# agent-space repo) for the publish pull step: `git pull --rebase --autostash
# origin <branch>` (v2.17.0).
#   P1  peer unstaged M on a tracked file + upstream moved -> publish scoped path succeeds, pushed, peer file intact
#   P2  peer staged D + upstream moved                     -> publish succeeds, pushed, peer deletion still pending (autostash restores it UNSTAGED, ' D')
#   P3  branch.master.merge has two values (multi-merge)   -> no "multiple branches" failure
#   P4  autostash pop conflicts with upstream change       -> WARNING mentioning autostash, commit still pushed
#   P5  local branch absent on origin                      -> falls back to bare pull with a WARNING
#   P6  -SkipRebase                                        -> no pull step at all
#   P7  -SkipRebase + multi-merge config                   -> push still goes by branch name and succeeds
# Usage: publish-pull-autostash.tests.ps1 [-Only <scenario-prefix>]
# Exit 0 = all GREEN. ASCII only on purpose.

param([string]$Only = 'all')

$ErrorActionPreference = 'Stop'
$scriptPath = Join-Path (Split-Path -Parent $PSScriptRoot) 'synology-git-backend.ps1'

$RemoteHost = 'rumi725p.synology.me'
$Port       = 23231
$SshUser    = 'root'
$SshKey     = Join-Path $env:USERPROFILE '.ssh\id_ed25519'
$ts         = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
$testRoot   = "/tmp/sgb-pas-$ts"
$localDir   = Join-Path $env:TEMP "sgb-pas-$ts"
New-Item -ItemType Directory -Force -Path $localDir | Out-Null
$msgPath    = Join-Path $localDir 'msg.txt'
[IO.File]::WriteAllText($msgPath, "test: pull autostash`n`nCo-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>", [Text.UTF8Encoding]::new($false))

$script:failures = @()
function Assert-True([bool]$Cond, [string]$Note) { if (-not $Cond) { $script:failures += $Note } }

function Invoke-NasSsh([string]$Cmd) {
    $prev = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    try { $out = & ssh -o LogLevel=ERROR -o StrictHostKeyChecking=accept-new -p $Port -i $SshKey "$SshUser@$RemoteHost" $Cmd 2>&1 } finally { $ErrorActionPreference = $prev }
    return @($out | ForEach-Object { "$_" })
}

# Seed bare origin + work clone; then a second clone pushes one upstream commit so the pull has real work.
function New-Repo([string]$Name, [string]$UpstreamTouch) {
    $bare = "$testRoot/$Name/bare.git"; $work = "$testRoot/$Name/work"; $peer = "$testRoot/$Name/peer"
    $cmd = "mkdir -p '$bare' '$work' '$peer' && cd '$bare' && git init --bare -q && cd '$work' && git clone -q '$bare' . 2>/dev/null; " +
        "git config user.email t@t.co && git config user.name t && git checkout -q -B master && " +
        "echo a > a.txt && echo b > b.txt && git add -A && git commit -q -m seed && git push -q -u origin master && " +
        "git push -q origin master:other && " +
        "cd '$peer' && git clone -q '$bare' . 2>/dev/null; git config user.email t@t.co && git config user.name t && " +
        "echo upstream > '$UpstreamTouch' && git add -A && git commit -q -m upstream && git push -q origin master"
    Invoke-NasSsh $cmd | Out-Null
    return $work
}

function Invoke-Backend([string]$Work, [string[]]$Extra) {
    $prev = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    try {
        $out = & powershell -NoProfile -ExecutionPolicy Bypass -File $scriptPath -RemoteHost $RemoteHost -Port $Port -SshUser $SshUser -SshKey $SshKey -RemoteRoot $Work @Extra 2>&1
        $code = $LASTEXITCODE
    } finally { $ErrorActionPreference = $prev }
    return [pscustomobject]@{ Code = $code; Out = (($out | ForEach-Object { "$_" }) -join "`n") }
}

function Test-Pushed([string]$Work) {
    $h = (Invoke-NasSsh "cd '$Work' && git rev-parse HEAD") -join ''
    $r = (Invoke-NasSsh "cd '$Work' && git fetch -q origin && git rev-parse origin/master") -join ''
    return ($h.Trim() -eq $r.Trim())
}
function Get-Content-Remote([string]$Work, [string]$File) { return ((Invoke-NasSsh "cd '$Work' && cat '$File' 2>&1") -join '').Trim() }
function Want([string]$Id) { return ($Only -eq 'all' -or $Id -like "$Only*") }
function Get-Tail([string]$Out) { return (($Out -split "`n") | Select-Object -Last 3) -join ' / ' }

function Add-NewFile([string]$Work) { Invoke-NasSsh "cd '$Work' && echo new > n.txt" | Out-Null }

try {
    if (Want 'P1') {
        Write-Host '--- P1 peer unstaged M'
        $w = New-Repo 'P1' 'u.txt'
        Invoke-NasSsh "cd '$w' && echo dirty > b.txt" | Out-Null
        Add-NewFile $w
        $r = Invoke-Backend $w @('-Action','publish','-MessageFile',$msgPath,'-Paths','n.txt','-IgnoreNoise')
        Assert-True ($r.Code -eq 0) "P1 publish must succeed (exit $($r.Code)): $(Get-Tail $r.Out)"
        Assert-True (Test-Pushed $w) 'P1 HEAD must be pushed'
        Assert-True ((Get-Content-Remote $w 'b.txt') -eq 'dirty') 'P1 peer unstaged change in b.txt must survive'
    }
    if (Want 'P2') {
        Write-Host '--- P2 peer staged D'
        $w = New-Repo 'P2' 'u.txt'
        Invoke-NasSsh "cd '$w' && git rm -q a.txt" | Out-Null
        Add-NewFile $w
        $r = Invoke-Backend $w @('-Action','publish','-MessageFile',$msgPath,'-Paths','n.txt','-IgnoreNoise')
        Assert-True ($r.Code -eq 0) "P2 publish must succeed (exit $($r.Code)): $(Get-Tail $r.Out)"
        Assert-True (Test-Pushed $w) 'P2 HEAD must be pushed'
        $st = (Invoke-NasSsh "cd '$w' && git status --porcelain -- a.txt") -join ''
        Assert-True ($st -match '^\s?D\s?\s*a\.txt') "P2 peer deletion of a.txt must still be pending (git autostash re-applies it unstaged: ' D'), got [$st]"
        Assert-True ((((Invoke-NasSsh "cd '$w' && test -e a.txt && echo exists || echo gone") -join '')) -eq 'gone') 'P2 a.txt must still be absent from the working tree'
    }
    if (Want 'P3') {
        Write-Host '--- P3 multi-merge config'
        $w = New-Repo 'P3' 'u.txt'
        Invoke-NasSsh "cd '$w' && git config --add branch.master.merge refs/heads/other" | Out-Null
        Add-NewFile $w
        $r = Invoke-Backend $w @('-Action','publish','-MessageFile',$msgPath,'-Paths','n.txt')
        Assert-True ($r.Out -notmatch 'multiple branches') "P3 must not fail with 'multiple branches': $(Get-Tail $r.Out)"
        Assert-True ($r.Code -eq 0) "P3 publish must succeed (exit $($r.Code)): $(Get-Tail $r.Out)"
        Assert-True (Test-Pushed $w) 'P3 HEAD must be pushed'
    }
    if (Want 'P4') {
        Write-Host '--- P4 autostash pop conflict'
        $w = New-Repo 'P4' 'a.txt'
        Invoke-NasSsh "cd '$w' && echo local-dirty > a.txt" | Out-Null
        Add-NewFile $w
        $r = Invoke-Backend $w @('-Action','publish','-MessageFile',$msgPath,'-Paths','n.txt','-IgnoreNoise')
        Assert-True ($r.Out -match '(?i)WARNING.*autostash') "P4 must warn about the autostash leftover: $(Get-Tail $r.Out)"
        Assert-True (Test-Pushed $w) 'P4 HEAD must still be pushed'
    }
    if (Want 'P5') {
        Write-Host '--- P5 branch absent on origin'
        $w = New-Repo 'P5' 'u.txt'
        Invoke-NasSsh "cd '$w' && git checkout -q -b feat" | Out-Null
        Add-NewFile $w
        $r = Invoke-Backend $w @('-Action','publish','-MessageFile',$msgPath,'-Paths','n.txt')
        Assert-True ($r.Out -match '(?i)WARNING.*falling back') "P5 must warn and fall back to the bare pull: $(Get-Tail $r.Out)"
        Assert-True ($r.Out -notmatch "couldn't find remote ref") 'P5 must not ask origin for a ref it does not have'
    }
    if (Want 'P6') {
        Write-Host '--- P6 -SkipRebase'
        $w = New-Repo 'P6' 'u.txt'
        Add-NewFile $w
        $r = Invoke-Backend $w @('-Action','publish','-MessageFile',$msgPath,'-Paths','n.txt','-SkipRebase')
        Assert-True ($r.Out -notmatch '=== git pull') 'P6 -SkipRebase must not run the pull step'
    }
    if (Want 'P7') {
        Write-Host '--- P7 -SkipRebase + multi-merge'
        $w = New-Repo 'P7' 'u.txt'
        Invoke-NasSsh "cd '$w' && git config --add branch.master.merge refs/heads/other && git pull -q --rebase origin master" | Out-Null
        Add-NewFile $w
        $r = Invoke-Backend $w @('-Action','publish','-MessageFile',$msgPath,'-Paths','n.txt','-SkipRebase')
        Assert-True ($r.Code -eq 0) "P7 publish must succeed (exit $($r.Code)): $(Get-Tail $r.Out)"
        Assert-True (Test-Pushed $w) 'P7 HEAD must be pushed'
    }
} finally {
    Invoke-NasSsh "rm -rf '$testRoot'" | Out-Null
    Remove-Item -Recurse -Force $localDir -ErrorAction SilentlyContinue
}

if ($script:failures.Count -gt 0) {
    Write-Host ''
    Write-Host "FAIL: $($script:failures.Count) assertion(s)"
    $script:failures | ForEach-Object { Write-Host "  - $_" }
    exit 1
}
Write-Host 'GREEN: all scenarios passed'
exit 0
