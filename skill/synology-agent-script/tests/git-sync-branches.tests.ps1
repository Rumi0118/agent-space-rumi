# git-sync-branches.tests.ps1
# Mode: Live
# Live scenarios for synology-agent-script -Action git-sync-branches (v1.5.0) against a disposable NAS repo
# (/tmp/sas-gsb-<ts>: bare upstream.git, NAS tree work cloned from it, peer clone for upstream-side commits)
# and a local clone of the NAS tree over ssh. Never touches a real repo.
#   G1  clone-only c1, NAS-only n1, upstream-only u1, clone/NAS diverged dv
#       -> exit 1, c1/n1/u1/master SYNCED on all three layers, dv reported diverged-clone-nas, dv tips unchanged
#   G2  -Branches c1,n1,u1,master   -> ok true, exit 0, missing_count 0, mismatch_count 0
#   G3  second full run after dv is removed from the clone -> dv fetched from NAS, pushed upstream, ok true
# Usage: git-sync-branches.tests.ps1 [-Only <scenario-prefix>]
# Exit 0 = all GREEN. ASCII only on purpose.

param([string]$Only = 'all')

$ErrorActionPreference = 'Stop'
$scriptPath = Join-Path (Split-Path -Parent $PSScriptRoot) 'script\synology-agent-script.ps1'

$RemoteHost = 'rumi725p.synology.me'
$Port       = 23231
$SshUser    = 'root'
$SshKey     = Join-Path $env:USERPROFILE '.ssh\id_ed25519'
$ts         = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
$testRoot   = "/tmp/sas-gsb-$ts"
$work       = "$testRoot/work"
$peer       = "$testRoot/peer"
$clone      = Join-Path ([IO.Path]::GetTempPath()) "sas-gsb-$ts"

$script:failures = @()
function Assert-True([bool]$Cond, [string]$Note) { if (-not $Cond) { $script:failures += $Note } }
function Want([string]$Id) { return ($Only -eq 'all' -or $Id -like "$Only*") }

function Invoke-NasSsh([string]$Cmd) {
    $prev = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    try { $out = & ssh -o LogLevel=ERROR -o StrictHostKeyChecking=accept-new -p $Port -i $SshKey "$SshUser@$RemoteHost" $Cmd 2>&1 } finally { $ErrorActionPreference = $prev }
    return @($out | ForEach-Object { "$_" })
}
function Invoke-Git([string[]]$GitArgs) {
    $prev = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    try { $out = @(& git -C $clone @GitArgs 2>&1) } finally { $ErrorActionPreference = $prev }
    return (($out | ForEach-Object { "$_" }) -join "`n").Trim()
}
function Invoke-Sync([string[]]$Extra) {
    $prev = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    try {
        $out = & powershell -NoProfile -ExecutionPolicy Bypass -File $scriptPath -Action git-sync-branches -RepoName gsb-test -ClonePath $clone -RemoteRoot $work @Extra 2>&1
        $code = $LASTEXITCODE
    } finally { $ErrorActionPreference = $prev }
    $text = (($out | ForEach-Object { "$_" }) -join "`n")
    $line = @($text -split "`n" | Where-Object { $_ -like '{*' }) | Select-Object -Last 1
    $j = if ($line) { $line | ConvertFrom-Json } else { $null }
    return [pscustomobject]@{ Code = $code; Out = $text; J = $j }
}
function Get-Row($J, [string]$Name) { return @($J.branches | Where-Object { $_.name -eq $Name }) | Select-Object -First 1 }
function Test-Synced($Row) { return ($Row -and $Row.state -eq 'SYNCED' -and $Row.clone -and $Row.clone -eq $Row.nas -and $Row.nas -eq $Row.upstream) }
function Get-NasSha([string]$Ref) { return ((Invoke-NasSsh "cd '$work' && git rev-parse -q --verify refs/heads/$Ref") -join '').Trim() }

try {
    $setup = "mkdir -p '$testRoot' && cd '$testRoot' && git init -q --bare upstream.git && git clone -q '$testRoot/upstream.git' work 2>/dev/null; " +
        "cd '$work' && git config user.email t@t.co && git config user.name t && git checkout -q -B master && echo base > a.txt && git add -A && git commit -q -m seed && git push -q -u origin master && " +
        "git checkout -q -b n1 && echo n > n.txt && git add -A && git commit -q -m n1 && " +
        "git checkout -q -b dv master && echo s > d.txt && git add -A && git commit -q -m dv-nas && git checkout -q master && " +
        "git clone -q '$testRoot/upstream.git' '$peer' 2>/dev/null; cd '$peer' && git config user.email t@t.co && git config user.name t && git checkout -q -b u1 && echo u > u.txt && git add -A && git commit -q -m u1 && git push -q origin u1"
    Invoke-NasSsh $setup | Out-Null
    $prev = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    try { & git clone -q -b master "ssh://$SshUser@${RemoteHost}:$Port$work" $clone 2>&1 | Out-Null } finally { $ErrorActionPreference = $prev }
    Invoke-Git @('config', 'user.email', 't@t.co') | Out-Null
    Invoke-Git @('config', 'user.name', 't') | Out-Null
    Invoke-Git @('checkout', '-q', '-b', 'c1') | Out-Null
    Set-Content -LiteralPath (Join-Path $clone 'c.txt') -Value 'c'
    Invoke-Git @('add', '-A') | Out-Null; Invoke-Git @('commit', '-q', '-m', 'c1') | Out-Null
    Invoke-Git @('checkout', '-q', '-b', 'dv', 'master') | Out-Null
    Set-Content -LiteralPath (Join-Path $clone 'd.txt') -Value 'local'
    Invoke-Git @('add', '-A') | Out-Null; Invoke-Git @('commit', '-q', '-m', 'dv-clone') | Out-Null
    Invoke-Git @('checkout', '-q', 'master') | Out-Null
    $dvClone = Invoke-Git @('rev-parse', 'refs/heads/dv'); $dvNas = Get-NasSha 'dv'

    if (Want 'G1') {
        Write-Host '--- G1 full run with a diverged branch'
        $r = Invoke-Sync @()
        Assert-True ($r.Code -eq 1) "G1 must exit 1 (exit $($r.Code)): $($r.Out)"
        Assert-True ($null -ne $r.J -and $r.J.ok -eq $false) "G1 must print ok:false JSON: $($r.Out)"
        foreach ($b in 'master', 'c1', 'n1', 'u1') { Assert-True (Test-Synced (Get-Row $r.J $b)) "G1 $b must be SYNCED on three layers: $($r.Out)" }
        $dv = Get-Row $r.J 'dv'
        Assert-True ($dv -and $dv.state -eq 'diverged-clone-nas') "G1 dv must be diverged-clone-nas: $($r.Out)"
        Assert-True ((Invoke-Git @('rev-parse', 'refs/heads/dv')) -eq $dvClone -and (Get-NasSha 'dv') -eq $dvNas) 'G1 dv tips must be unchanged'
        Assert-True ($r.J.mismatch_count -ge 1) 'G1 mismatch_count must count dv'
    }
    if (Want 'G2') {
        Write-Host '--- G2 -Branches without the diverged one'
        $r = Invoke-Sync @('-Branches', 'c1,n1,u1,master')
        Assert-True ($r.Code -eq 0) "G2 must exit 0 (exit $($r.Code)): $($r.Out)"
        Assert-True ($null -ne $r.J -and $r.J.ok -and $r.J.missing_count -eq 0 -and $r.J.mismatch_count -eq 0 -and $r.J.branch_count -eq 4) "G2 must be ok with 0/0 over 4 branches: $($r.Out)"
    }
    if (Want 'G3') {
        Write-Host '--- G3 diverged branch resolved by dropping the clone copy'
        Invoke-Git @('branch', '-q', '-D', 'dv') | Out-Null
        $r = Invoke-Sync @()
        Assert-True ($r.Code -eq 0) "G3 must exit 0 (exit $($r.Code)): $($r.Out)"
        Assert-True ($null -ne $r.J -and $r.J.ok) "G3 must be ok: $($r.Out)"
        Assert-True ((Test-Synced (Get-Row $r.J 'dv')) -and (Get-Row $r.J 'dv').clone -eq $dvNas) "G3 dv must be SYNCED at the NAS sha: $($r.Out)"
    }
} finally {
    Invoke-NasSsh "rm -rf '$testRoot'" | Out-Null
    if (Test-Path $clone) { Remove-Item -LiteralPath $clone -Recurse -Force -ErrorAction SilentlyContinue }
}

if ($script:failures.Count -gt 0) {
    Write-Host ''
    Write-Host "FAIL: $($script:failures.Count) assertion(s)"
    $script:failures | ForEach-Object { Write-Host "  - $_" }
    exit 1
}
Write-Host 'GREEN: all scenarios passed'
exit 0
