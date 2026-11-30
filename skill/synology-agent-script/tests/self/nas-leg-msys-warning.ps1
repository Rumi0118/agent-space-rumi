#requires -Version 5.1
# Regression check: Get-NasLeg warns on stderr (ASCII, mentions 'not a POSIX path', MSYS_NO_PATHCONV
# and the '//' form) when RemoteRoot carries a known Git Bash (MSYS) rewrite prefix, and stays
# silent for every other non-POSIX value (Windows fixture paths, empty, relative, UNC) and for POSIX
# paths. reachable stays false for all non-POSIX values. Portable: resolves paths via $PSScriptRoot.
$ErrorActionPreference = 'Stop'

$scriptPath = Join-Path $PSScriptRoot '..\..\script\synology-agent-script.ps1'
. $scriptPath -Action describe | Out-Null

$failures = @()
$script:backendCalls = 0
function Invoke-Backend {
    param($Params)
    $script:backendCalls++
    return '{"dirty":false,"dirty_files":[],"head_sha":"abc","ahead":0,"behind":0}'
}

function Invoke-LegCapture {
    param([string]$Root)
    $tmp = [IO.Path]::GetTempFileName()
    $oldErr = [Console]::Error
    $sw = New-Object IO.StreamWriter($tmp, $false, [Text.Encoding]::ASCII)
    [Console]::SetError($sw)
    try { $leg = Get-NasLeg -RemoteRoot $Root -Branch 'master' }
    finally { [Console]::SetError($oldErr); $sw.Flush(); $sw.Close() }
    $err = [IO.File]::ReadAllText($tmp); Remove-Item -LiteralPath $tmp -Force
    return @{ leg = $leg; err = $err }
}

# v1.12.0: a rewrite prefix followed by /home/ is restored, so the NAS leg takes the backend branch (NOTE on stderr)
$restoreCases = @('C:/Program Files/Git/home/x', 'C:\Program Files\Git\home\x', 'D:/msys64/home/x',
                  'C:/Program Files (x86)/Git/home/x', 'c:/CYGWIN64/home/x')
foreach ($c in $restoreCases) {
    $script:backendCalls = 0
    $r = Invoke-LegCapture $c
    if ($r.leg.reachable -ne $true -or $script:backendCalls -ne 1) { $failures += "restore '$c': backend branch not taken" }
    if ($r.err -notlike '*NOTE*') { $failures += "restore '$c': stderr has no NOTE -- got: $($r.err)" }
    if ($r.err -match '[^\x00-\x7F]') { $failures += "restore '$c': non-ASCII in NOTE" }
}

# a rewrite prefix that is not followed by /home/ keeps the old warning and stays unreachable
$warnCases = @('C:/Program Files/Git/usr/x', 'C:\Program Files\Git\usr\x', 'D:/msys64/tmp/x',
               'C:/Program Files (x86)/Git/opt/x', 'c:/CYGWIN64/var/x')
foreach ($c in $warnCases) {
    $r = Invoke-LegCapture $c
    if ($r.leg.reachable -ne $false) { $failures += "warn '$c': reachable not false" }
    foreach ($needle in @('not a POSIX path', 'MSYS_NO_PATHCONV', '//')) {
        if ($r.err -notlike "*$needle*") { $failures += "warn '$c': stderr missing '$needle' -- got: $($r.err)" }
    }
    if ($r.err -match '[^\x00-\x7F]') { $failures += "warn '$c': non-ASCII in warning" }
}

$silentCases = @('C:\Users\Synology\AppData\Local\Temp\fx\nas', 'D:/work/fixture', '', 'home/x',
                 '\\server\share\x')
foreach ($c in $silentCases) {
    $r = Invoke-LegCapture $c
    if ($r.leg.reachable -ne $false) { $failures += "silent '$c': reachable not false" }
    if ($r.err) { $failures += "silent '$c': unexpected stderr -- $($r.err)" }
}
$r = Invoke-LegCapture $null
if ($r.err -or $r.leg.reachable -ne $false) { $failures += "silent null: unexpected result" }

$script:backendCalls = 0
$r = Invoke-LegCapture '/home/jenkins/x'
if ($r.err) { $failures += "posix: unexpected stderr -- $($r.err)" }
if ($script:backendCalls -ne 1 -or $r.leg.reachable -ne $true) { $failures += "posix: did not take the backend branch" }

if ($failures.Count -gt 0) {
    Write-Host "[FAIL] $($failures.Count) issue(s):"; $failures | ForEach-Object { Write-Host "  - $_" }; exit 1
}
Write-Host '[PASS] nas-leg-msys-warning'
exit 0
