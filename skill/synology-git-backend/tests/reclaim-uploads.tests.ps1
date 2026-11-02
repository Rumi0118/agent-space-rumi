# reclaim-uploads.tests.ps1
# Mode: Live
# SPEC-8.4  retry first checks state: a clean batch returns ALREADY_SYNCED, no write (RC3)
# SPEC-8.8  result format and exit codes: BLOCKED RECLAIM_FOREIGN_CHANGES exits non-zero, COMPLETED exits 0
# Live scenarios (disposable /tmp bare+work repos on the NAS) for reclaim-uploads (v2.28.0).
#   RC1  own modified tracked file (push-files residue)      -> restored to HEAD
#   RC2  a path whose NAS copy differs from the upload       -> BLOCKED, whole batch untouched
#   RC3  everything already clean                            -> ALREADY_SYNCED, nothing written
#   RC4  mixed clean + residue                               -> only the residue is reclaimed
#   RC5  own untracked and own staged new file               -> removed, index clean
#   RC6  diverged main tree + a peer's dirty file            -> own residue reclaimed, peer file, HEAD and refs unchanged
# Usage: reclaim-uploads.tests.ps1 [-Only <scenario-prefix>]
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
$testRoot   = "/tmp/sgb-ru-$ts"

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
        "printf '%s' base > c.txt && git add -A && git commit -q -m seed && git push -q -u origin master && " +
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
function Get-Status([string]$Work) { return ((Invoke-NasSsh "cd '$Work' && git status --porcelain --untracked-files=all") -join "`n").Trim() }
$u8 = New-Object System.Text.UTF8Encoding($false)
$localDir = Join-Path ([IO.Path]::GetTempPath()) "sgb-ru-local-$PID"
New-Item -ItemType Directory -Path $localDir -Force | Out-Null

# Writes the caller's local files and a FileMap for them (content has no trailing newline, like the NAS copy written by Put-Nas).
function New-FileMap($Files) {
    $arr = @()
    foreach ($k in $Files.Keys) {
        $lp = Join-Path $localDir ($k -replace '/', '_')
        [IO.File]::WriteAllText($lp, $Files[$k], $u8)
        $arr += [pscustomobject]@{ local = ($lp -replace '\\', '/'); remote = $k }
    }
    $mp = Join-Path $localDir ('map-' + [guid]::NewGuid().ToString('N').Substring(0, 6) + '.json')
    [IO.File]::WriteAllText($mp, (ConvertTo-Json -InputObject @($arr) -Compress), $u8)
    return $mp
}
function Put-Nas([string]$Work, [string]$Rel, [string]$Content) {
    Invoke-NasSsh "cd '$Work' && mkdir -p `$(dirname '$Rel') && printf '%s' '$Content' > '$Rel'" | Out-Null
}
function Get-Nas([string]$Work, [string]$Rel) { return ((Invoke-NasSsh "cd '$Work' && cat '$Rel' 2>/dev/null || echo __MISSING__") -join "`n") }

try {
    if (Want 'RC1') {
        Write-Host '--- RC1 own tracked residue'
        $w = New-Repo 'RC1'
        Put-Nas $w 'c.txt' 'MINE'
        $head = Get-Head $w 'HEAD'
        $r = Invoke-Backend $w @('-Action','reclaim-uploads','-FileMapFile',(New-FileMap ([ordered]@{ 'c.txt' = 'MINE' })))
        Assert-True ($r.Code -eq 0) "RC1 must succeed (exit $($r.Code)): $(Get-Tail $r.Out)"
        Assert-True ((Get-Nas $w 'c.txt').Trim() -eq 'base') 'RC1 c.txt must be back at HEAD content'
        Assert-True ((Get-Status $w) -eq '') "RC1 tree must be clean: $(Get-Status $w)"
        Assert-True ((Get-Head $w 'HEAD') -eq $head) 'RC1 HEAD must not move'
    }
    if (Want 'RC2') {
        Write-Host '--- RC2 foreign content refused'
        $w = New-Repo 'RC2'
        Put-Nas $w 'c.txt' 'MINE'
        Put-Nas $w 's2.txt' 'SOMEONE ELSE'
        Invoke-NasSsh "cd '$w' && git add s2.txt && git commit -q -m s2 && printf '%s' 'THEIR EDIT' > s2.txt" | Out-Null
        $before = Get-Status $w
        $r = Invoke-Backend $w @('-Action','reclaim-uploads','-FileMapFile',(New-FileMap ([ordered]@{ 'c.txt' = 'MINE'; 's2.txt' = 'MY UPLOAD OF S2' })))
        Assert-True ($r.Code -ne 0) "RC2 must refuse (exit $($r.Code)): $(Get-Tail $r.Out)"
        Assert-True ($r.Out -match 'RECLAIM_FOREIGN_CHANGES' -and $r.Out -match 's2\.txt') "RC2 must name the code and the path: $(Get-Tail $r.Out)"
        Assert-True ((Get-Status $w) -eq $before) 'RC2 the whole batch must stay untouched'
        Assert-True ((Get-Nas $w 'c.txt').Trim() -eq 'MINE') 'RC2 the matching path must not be touched either'
    }
    if (Want 'RC3') {
        Write-Host '--- RC3 already clean'
        $w = New-Repo 'RC3'
        $r = Invoke-Backend $w @('-Action','reclaim-uploads','-FileMapFile',(New-FileMap ([ordered]@{ 'c.txt' = 'anything' })))
        Assert-True ($r.Code -eq 0) "RC3 must exit 0 (exit $($r.Code)): $(Get-Tail $r.Out)"
        Assert-True ($r.Out -match '"status":"ALREADY_SYNCED"') "RC3 must report ALREADY_SYNCED: $(Get-Tail $r.Out)"
        Assert-True ((Get-Status $w) -eq '') 'RC3 tree must stay clean'
    }
    if (Want 'RC4') {
        Write-Host '--- RC4 mixed batch'
        $w = New-Repo 'RC4'
        Put-Nas $w 'c.txt' 'MINE'
        $r = Invoke-Backend $w @('-Action','reclaim-uploads','-FileMapFile',(New-FileMap ([ordered]@{ 'c.txt' = 'MINE'; 'never-there.txt' = 'x' })))
        Assert-True ($r.Code -eq 0) "RC4 must succeed (exit $($r.Code)): $(Get-Tail $r.Out)"
        Assert-True ($r.Out -notmatch '"status":"ALREADY_SYNCED"') 'RC4 must not report ALREADY_SYNCED'
        Assert-True ((Get-Status $w) -eq '') "RC4 tree must be clean: $(Get-Status $w)"
    }
    if (Want 'RC5') {
        Write-Host '--- RC5 own untracked and staged new files'
        $w = New-Repo 'RC5'
        Put-Nas $w 'sub/new.txt' 'N1'
        Put-Nas $w 'added.txt' 'N2'
        Invoke-NasSsh "cd '$w' && git add added.txt" | Out-Null
        $r = Invoke-Backend $w @('-Action','reclaim-uploads','-FileMapFile',(New-FileMap ([ordered]@{ 'sub/new.txt' = 'N1'; 'added.txt' = 'N2' })))
        Assert-True ($r.Code -eq 0) "RC5 must succeed (exit $($r.Code)): $(Get-Tail $r.Out)"
        Assert-True ((Get-Nas $w 'sub/new.txt').Trim() -eq '__MISSING__' -and (Get-Nas $w 'added.txt').Trim() -eq '__MISSING__') 'RC5 both new files must be gone'
        Assert-True ((Get-Status $w) -eq '') "RC5 tree and index must be clean: $(Get-Status $w)"
    }
    if (Want 'RC6') {
        Write-Host '--- RC6 diverged main tree, peer dirty file preserved'
        $w = New-Repo 'RC6'
        $peer = "$testRoot/RC6/peer"
        Invoke-NasSsh "cd '$w' && echo l > l.txt && git add -A && git commit -q -m local1" | Out-Null
        Invoke-NasSsh "cd '$peer' && echo u > u.txt && git add -A && git commit -q -m up1 && git push -q origin master" | Out-Null
        Invoke-NasSsh "cd '$w' && git fetch -q origin" | Out-Null
        Put-Nas $w 'c.txt' 'MINE'
        Put-Nas $w 'peer-dirty.txt' 'PEER WORK'
        $head = Get-Head $w 'HEAD'
        $refs = ((Invoke-NasSsh "cd '$w' && git for-each-ref --format='%(refname) %(objectname)'") -join "`n")
        $r = Invoke-Backend $w @('-Action','reclaim-uploads','-FileMapFile',(New-FileMap ([ordered]@{ 'c.txt' = 'MINE' })))
        Assert-True ($r.Code -eq 0) "RC6 must succeed (exit $($r.Code)): $(Get-Tail $r.Out)"
        Assert-True ((Get-Head $w 'HEAD') -eq $head) 'RC6 HEAD must not move'
        Assert-True ((((Invoke-NasSsh "cd '$w' && git for-each-ref --format='%(refname) %(objectname)'") -join "`n")) -eq $refs) 'RC6 refs must not change'
        Assert-True ((Get-Nas $w 'peer-dirty.txt').Trim() -eq 'PEER WORK') 'RC6 the peer dirty file must survive'
        Assert-True ((Get-Status $w) -eq '?? peer-dirty.txt') "RC6 only the peer file may remain dirty: $(Get-Status $w)"
    }
} finally {
    Invoke-NasSsh "rm -rf '$testRoot'" | Out-Null
    Remove-Item -LiteralPath $localDir -Recurse -ErrorAction SilentlyContinue
}

if ($script:failures.Count -gt 0) {
    Write-Host ''
    Write-Host "FAIL: $($script:failures.Count) assertion(s)"
    $script:failures | ForEach-Object { Write-Host "  - $_" }
    exit 1
}
Write-Host 'GREEN: all scenarios passed'
exit 0
