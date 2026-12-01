# git-fix-final-check.tests.ps1
# Mode: Live (O* scenarios are offline and never open ssh)
# Scenarios for synology-agent-script -Action git-fix-final-check (v1.15.0).
#   D1  describe lists the action and the version is v1.15.0
#   O1  non-POSIX -RemoteBase -> exit 1, repo listed with reason nas-unreachable, no ssh
#   O2  default -Repos are the four repos; a missing clone is listed with reason no-clone, others still print
#   O3  MSYS_NO_PATHCONV=1 in the environment and a C:/ style -CloneRoot: local porcelain and HEAD are real values
#   L1  three layers synced and clean -> exit 0, full fields, JSON ok true
#   L2  local clone with an untracked file -> exit 1, only that repo listed, porcelain > 0
#   L3  local clone one commit ahead of the NAS -> exit 1, repo listed, three different HEAD values printed
# Usage: git-fix-final-check.tests.ps1 [-Only <scenario-prefix>]
# Exit 0 = all GREEN. ASCII only on purpose.

param([string]$Only = 'all')

$ErrorActionPreference = 'Stop'
$scriptPath = Join-Path (Split-Path -Parent $PSScriptRoot) 'script\synology-agent-script.ps1'

$RemoteHost = 'rumi725p.synology.me'
$Port       = 23231
$SshUser    = 'root'
$SshKey     = Join-Path $env:USERPROFILE '.ssh\id_ed25519'
$ts         = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
$testRoot   = "/tmp/sas-gffc-$ts"
$cloneRoot  = Join-Path ([IO.Path]::GetTempPath()) "sas-gffc-$ts"

$script:failures = @()
function Assert-True([bool]$Cond, [string]$Note) { if (-not $Cond) { $script:failures += $Note } }
function Want([string]$Id) { return ($Only -eq 'all' -or $Id -like "$Only*") }

function Invoke-NasSsh([string]$Cmd) {
    $prev = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    try { $out = & ssh -o LogLevel=ERROR -o StrictHostKeyChecking=accept-new -p $Port -i $SshKey "$SshUser@$RemoteHost" $Cmd 2>&1 } finally { $ErrorActionPreference = $prev }
    return @($out | ForEach-Object { "$_" })
}
function Invoke-GitAt([string]$Repo, [string[]]$GitArgs) {
    $prev = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    try { $out = @(& git -C $Repo @GitArgs 2>&1) } finally { $ErrorActionPreference = $prev }
    return (($out | ForEach-Object { "$_" }) -join "`n").Trim()
}
function Invoke-Check([string[]]$Extra) {
    $prev = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    try {
        $out = & powershell -NoProfile -ExecutionPolicy Bypass -File $scriptPath -Action git-fix-final-check @Extra 2>&1
        $code = $LASTEXITCODE
    } finally { $ErrorActionPreference = $prev }
    $text = (($out | ForEach-Object { "$_" }) -join "`n")
    $line = @($text -split "`n" | Where-Object { $_ -like '{*' }) | Select-Object -Last 1
    $j = if ($line) { $line | ConvertFrom-Json } else { $null }
    return [pscustomobject]@{ Code = $code; Out = $text; J = $j }
}
function Get-RepoLine($R, [string]$Name) { return @($R.Out -split "`n" | Where-Object { $_ -like "REPO $Name *" }) | Select-Object -First 1 }
function Get-Field([string]$Line, [string]$Key) { if ($Line -match "(?:^| )$Key=(\S*)") { return $Matches[1] } return $null }

try {
    if (Want 'D1') {
        Write-Host '--- D1 describe'
        $d = (& powershell -NoProfile -ExecutionPolicy Bypass -File $scriptPath -Action describe) -join "`n" | ConvertFrom-Json
        Assert-True ($d.version -eq 'v1.15.0') "D1 version must be v1.15.0 (got $($d.version))"
        Assert-True (@($d.actions) -contains 'git-fix-final-check') 'D1 actions must list git-fix-final-check'
    }

    if (Want 'O') {
        # offline fixtures: two local repos with one commit each, no remote
        $offRoot = Join-Path ([IO.Path]::GetTempPath()) "sas-gffc-off-$ts"
        New-Item -ItemType Directory -Force -Path $offRoot | Out-Null
        foreach ($n in @('offA', 'offB')) {
            $p = Join-Path $offRoot $n
            New-Item -ItemType Directory -Force -Path $p | Out-Null
            Invoke-GitAt $p @('init', '-q', '-b', 'master') | Out-Null
            Invoke-GitAt $p @('config', 'user.email', 't@t.co') | Out-Null
            Invoke-GitAt $p @('config', 'user.name', 't') | Out-Null
            Set-Content -LiteralPath (Join-Path $p 'a.txt') -Value 'a'
            Invoke-GitAt $p @('add', '-A') | Out-Null
            Invoke-GitAt $p @('commit', '-q', '-m', 'seed') | Out-Null
        }
        $offA = Invoke-GitAt (Join-Path $offRoot 'offA') @('rev-parse', 'HEAD')

        if (Want 'O1') {
            Write-Host '--- O1 non-POSIX RemoteBase'
            $r = Invoke-Check @('-Repos', 'offA', '-CloneRoot', $offRoot, '-RemoteBase', 'C:\not\posix')
            Assert-True ($r.Code -eq 1) "O1 must exit 1 (exit $($r.Code)): $($r.Out)"
            $l = Get-RepoLine $r 'offA'
            Assert-True ($l -and $l -match 'nas-unreachable') "O1 line must carry reason nas-unreachable: $l"
            Assert-True ($r.J -and $r.J.ok -eq $false -and @($r.J.mismatched) -contains 'offA') "O1 JSON must list offA: $($r.Out)"
        }
        if (Want 'O2') {
            Write-Host '--- O2 default repos and missing clone'
            $r = Invoke-Check @('-CloneRoot', $offRoot, '-RemoteBase', 'C:\not\posix')
            Assert-True ($r.Code -eq 1) "O2 must exit 1 (exit $($r.Code))"
            foreach ($n in @('agent-framework', 'agent-knowledge', 'agent-workspace', 'agent-space-rumi')) {
                $l = Get-RepoLine $r $n
                Assert-True ($l -and $l -match 'no-clone') "O2 $n line must carry reason no-clone: $l"
            }
            Assert-True ($r.J -and @($r.J.mismatched).Count -eq 4) "O2 JSON must list four repos: $($r.Out)"
        }
        if (Want 'O3') {
            Write-Host '--- O3 MSYS_NO_PATHCONV=1 with C:/ CloneRoot'
            $prevM = $env:MSYS_NO_PATHCONV; $env:MSYS_NO_PATHCONV = '1'
            try { $r = Invoke-Check @('-Repos', 'offA', '-CloneRoot', ($offRoot -replace '\\', '/'), '-RemoteBase', 'C:\not\posix') } finally { $env:MSYS_NO_PATHCONV = $prevM }
            $l = Get-RepoLine $r 'offA'
            Assert-True ($l -and (Get-Field $l 'local') -eq $offA) "O3 local HEAD must be $offA : $l"
            Assert-True ($l -and (Get-Field $l 'porcelain') -eq '0') "O3 porcelain must be 0: $l"
        }
        Remove-Item -LiteralPath $offRoot -Recurse -ErrorAction SilentlyContinue
    }

    if ((Want 'L')) {
        $names = @('lgA', 'lgB')
        $setup = "mkdir -p '$testRoot' && cd '$testRoot'"
        foreach ($n in $names) {
            $setup += " && git init -q --bare $n.git && git clone -q '$testRoot/$n.git' $n 2>/dev/null; cd '$testRoot/$n' && git config user.email t@t.co && git config user.name t && git checkout -q -B master && echo base > a.txt && git add -A && git commit -q -m seed && git push -q -u origin master; cd '$testRoot'"
        }
        Invoke-NasSsh $setup | Out-Null
        New-Item -ItemType Directory -Force -Path $cloneRoot | Out-Null
        foreach ($n in $names) {
            $p = Join-Path $cloneRoot $n
            $prev = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
            try { & git clone -q -b master "ssh://$SshUser@${RemoteHost}:$Port$testRoot/$n" $p 2>&1 | Out-Null } finally { $ErrorActionPreference = $prev }
            Invoke-GitAt $p @('config', 'user.email', 't@t.co') | Out-Null
            Invoke-GitAt $p @('config', 'user.name', 't') | Out-Null
        }
        $common = @('-Repos', 'lgA,lgB', '-CloneRoot', $cloneRoot, '-RemoteBase', $testRoot)

        if (Want 'L1') {
            Write-Host '--- L1 all synced'
            $r = Invoke-Check $common
            Assert-True ($r.Code -eq 0) "L1 must exit 0 (exit $($r.Code)): $($r.Out)"
            $l = Get-RepoLine $r 'lgA'
            Assert-True ($l -and (Get-Field $l 'porcelain') -eq '0') "L1 porcelain 0: $l"
            $h = @((Get-Field $l 'local'), (Get-Field $l 'nas'), (Get-Field $l 'upstream'))
            Assert-True (($h | Where-Object { $_ }).Count -eq 3 -and (@($h | Sort-Object -Unique)).Count -eq 1) "L1 three equal HEADs: $l"
            Assert-True ((Get-Field $l 'nas_dirty') -eq '0' -and (Get-Field $l 'missing_count') -eq '0' -and (Get-Field $l 'mismatch_count') -eq '0') "L1 counts: $l"
            Assert-True ($null -ne (Get-Field $l 'branch_count')) "L1 branch_count present: $l"
            Assert-True ($r.J -and $r.J.ok -eq $true -and @($r.J.mismatched).Count -eq 0) "L1 JSON ok: $($r.Out)"
        }
        if (Want 'L2') {
            Write-Host '--- L2 local dirty'
            Set-Content -LiteralPath (Join-Path $cloneRoot 'lgA\u.txt') -Value 'x'
            $r = Invoke-Check $common
            Assert-True ($r.Code -eq 1) "L2 must exit 1 (exit $($r.Code))"
            $l = Get-RepoLine $r 'lgA'
            Assert-True ($l -and [int](Get-Field $l 'porcelain') -gt 0) "L2 porcelain > 0: $l"
            Assert-True ($r.J -and @($r.J.mismatched) -contains 'lgA' -and @($r.J.mismatched) -notcontains 'lgB') "L2 only lgA listed: $($r.Out)"
            Remove-Item -LiteralPath (Join-Path $cloneRoot 'lgA\u.txt')
        }
        if (Want 'L3') {
            Write-Host '--- L3 local ahead of NAS'
            $p = Join-Path $cloneRoot 'lgB'
            Set-Content -LiteralPath (Join-Path $p 'c.txt') -Value 'c'
            Invoke-GitAt $p @('add', '-A') | Out-Null
            Invoke-GitAt $p @('commit', '-q', '-m', 'local-only') | Out-Null
            $r = Invoke-Check $common
            Assert-True ($r.Code -eq 1) "L3 must exit 1 (exit $($r.Code))"
            $l = Get-RepoLine $r 'lgB'
            Assert-True ($l -and (Get-Field $l 'local') -and (Get-Field $l 'nas') -and (Get-Field $l 'upstream') -and (Get-Field $l 'local') -ne (Get-Field $l 'nas')) "L3 local and nas HEAD differ: $l"
            Assert-True ($r.J -and @($r.J.mismatched) -contains 'lgB') "L3 JSON lists lgB: $($r.Out)"
        }
    }
}
finally {
    if (Want 'L') {
        Invoke-NasSsh "rm -r '$testRoot'" | Out-Null
        if (Test-Path -LiteralPath $cloneRoot) { Remove-Item -LiteralPath $cloneRoot -Recurse -ErrorAction SilentlyContinue }
    }
}

if ($script:failures.Count -gt 0) {
    $script:failures | ForEach-Object { Write-Host "FAIL: $_" }
    Write-Host 'git-fix-final-check tests: RED'
    exit 1
}
Write-Host 'git-fix-final-check tests: GREEN'
exit 0
