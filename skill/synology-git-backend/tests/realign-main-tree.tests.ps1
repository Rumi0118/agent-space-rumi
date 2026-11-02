# realign-main-tree.tests.ps1
# Mode: Live
# SPEC-8.4  retry first checks state: HEAD already at the upstream tip returns ALREADY_SYNCED, no write (RM6)
# SPEC-8.8  result format and exit codes: BLOCKED LOCAL_COMMITS_NOT_SUPERSEDED exits non-zero, COMPLETED exits 0
# Live scenarios (disposable /tmp bare+work repos on the NAS) for realign-main-tree (v2.27.0).
#   RM1  local-only commits whose content upstream already has -> aligned to upstream tip, old HEAD sha printed
#   RM2  a local-only commit upstream does not have            -> refused, lists commit/path/kind, nothing moved
#   RM3  detached HEAD                                         -> refused
#   RM4  dirty tracked file                                    -> refused, file untouched
#   RM5  untracked file present, otherwise like RM1            -> aligned, untracked file preserved
#   RM6  HEAD already at upstream tip                          -> ALREADY_SYNCED, nothing written
# Usage: realign-main-tree.tests.ps1 [-Only <scenario-prefix>]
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
$testRoot   = "/tmp/sgb-rm-$ts"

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

function New-Diverged([string]$Name, [bool]$Superseded) {
    $w = New-Repo $Name
    $peer = "$testRoot/$Name/peer"
    $localContent = if ($Superseded) { 'same' } else { 'local only' }
    Invoke-NasSsh "cd '$w' && echo '$localContent' > f.txt && git add -A && git commit -q -m local1" | Out-Null
    Invoke-NasSsh "cd '$peer' && echo same > f.txt && git add -A && git commit -q -m up1 && echo more > g.txt && git add -A && git commit -q -m up2 && git push -q origin master" | Out-Null
    return $w
}
function Get-UpTip([string]$Name) { return ((Invoke-NasSsh "cd '$testRoot/$Name/peer' && git rev-parse HEAD") -join '').Trim() }
function Want([string]$Id) { return ($Only -eq 'all' -or $Id -like "$Only*") }
function Get-Tail([string]$Out) { return (($Out -split "`n") | Select-Object -Last 3) -join ' / ' }
function Get-Head([string]$Work, [string]$Ref) { return ((Invoke-NasSsh "cd '$Work' && git rev-parse $Ref") -join '').Trim() }

try {
    if (Want 'RM1') {
        Write-Host '--- RM1 superseded local commits'
        $w = New-Diverged 'RM1' $true
        $old = Get-Head $w 'HEAD'
        $r = Invoke-Backend $w @('-Action','realign-main-tree')
        Assert-True ($r.Code -eq 0) "RM1 must succeed (exit $($r.Code)): $(Get-Tail $r.Out)"
        Assert-True ((Get-Head $w 'HEAD') -eq (Get-UpTip 'RM1')) 'RM1 HEAD must equal the upstream tip'
        Assert-True ($r.Out -match $old) 'RM1 must print the old HEAD sha'
    }
    if (Want 'RM2') {
        Write-Host '--- RM2 unsuperseded local commit'
        $w = New-Diverged 'RM2' $false
        $old = Get-Head $w 'HEAD'
        $r = Invoke-Backend $w @('-Action','realign-main-tree')
        Assert-True ($r.Code -ne 0) "RM2 must refuse (exit $($r.Code)): $(Get-Tail $r.Out)"
        Assert-True ($r.Out -match $old -and $r.Out -match 'f\.txt' -and $r.Out -match 'content-differs') "RM2 must list commit, path and kind: $(Get-Tail $r.Out)"
        Assert-True ((Get-Head $w 'HEAD') -eq $old) 'RM2 HEAD must not move'
        $f = ((Invoke-NasSsh "cd '$w' && cat f.txt") -join '').Trim()
        Assert-True ($f -eq 'local only') "RM2 working file must be unchanged, got [$f]"
    }
    if (Want 'RM3') {
        Write-Host '--- RM3 detached HEAD'
        $w = New-Repo 'RM3'
        Invoke-NasSsh "cd '$w' && git checkout -q --detach" | Out-Null
        $before = Get-Head $w 'HEAD'
        $r = Invoke-Backend $w @('-Action','realign-main-tree')
        Assert-True ($r.Code -ne 0) "RM3 must refuse (exit $($r.Code)): $(Get-Tail $r.Out)"
        Assert-True ($r.Out -match 'detached HEAD') "RM3 must name the detached HEAD: $(Get-Tail $r.Out)"
        Assert-True ((Get-Head $w 'HEAD') -eq $before) 'RM3 HEAD must not move'
    }
    if (Want 'RM4') {
        Write-Host '--- RM4 dirty tracked file'
        $w = New-Diverged 'RM4' $true
        Invoke-NasSsh "cd '$w' && echo dirty > c.txt" | Out-Null
        $before = Get-Head $w 'HEAD'
        $r = Invoke-Backend $w @('-Action','realign-main-tree')
        Assert-True ($r.Code -ne 0) "RM4 must refuse (exit $($r.Code)): $(Get-Tail $r.Out)"
        Assert-True ($r.Out -match 'uncommitted changes') "RM4 must name the dirty tree: $(Get-Tail $r.Out)"
        Assert-True ((Get-Head $w 'HEAD') -eq $before) 'RM4 HEAD must not move'
        $c = ((Invoke-NasSsh "cd '$w' && cat c.txt") -join '').Trim()
        Assert-True ($c -eq 'dirty') "RM4 dirty file must be untouched, got [$c]"
    }
    if (Want 'RM5') {
        Write-Host '--- RM5 untracked file preserved'
        $w = New-Diverged 'RM5' $true
        Invoke-NasSsh "cd '$w' && echo mine > untracked.txt" | Out-Null
        $r = Invoke-Backend $w @('-Action','realign-main-tree')
        Assert-True ($r.Code -eq 0) "RM5 must succeed (exit $($r.Code)): $(Get-Tail $r.Out)"
        Assert-True ((Get-Head $w 'HEAD') -eq (Get-UpTip 'RM5')) 'RM5 HEAD must equal the upstream tip'
        $u = ((Invoke-NasSsh "cd '$w' && cat untracked.txt") -join '').Trim()
        Assert-True ($u -eq 'mine') "RM5 untracked file must survive, got [$u]"
    }
    if (Want 'RM6') {
        Write-Host '--- RM6 already at upstream tip'
        $w = New-Repo 'RM6'
        $before = Get-Head $w 'HEAD'
        $r = Invoke-Backend $w @('-Action','realign-main-tree')
        Assert-True ($r.Code -eq 0) "RM6 must exit 0 (exit $($r.Code)): $(Get-Tail $r.Out)"
        Assert-True ($r.Out -match '"status":"ALREADY_SYNCED"') "RM6 must report ALREADY_SYNCED: $(Get-Tail $r.Out)"
        Assert-True ((Get-Head $w 'HEAD') -eq $before) 'RM6 HEAD must not move'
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
