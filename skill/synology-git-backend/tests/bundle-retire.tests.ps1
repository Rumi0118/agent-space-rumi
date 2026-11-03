# bundle-retire.tests.ps1
# Mode: Live
# SPEC-8.4  idempotent retry (R3 retire-branch again is ALREADY_SYNCED)
# Live scenarios (disposable /tmp bare+work repos on the NAS, never a real repo) for bundle-branch and retire-branch (v2.31.0).
#   B1  bundle side@sha            -> COMPLETED, bundle file exists, git bundle verify ok, restores to the same sha
#   B2  bundle with a wrong sha    -> FAILED BUNDLE_NOT_CREATED, TIP_MISMATCH, no bundle file
#   B3  bundle a missing branch    -> FAILED BUNDLE_NOT_CREATED, MISSING
#   R1  retire side with wrong sha -> FAILED BRANCH_NOT_RETIRED, TIP_MISMATCH, branch untouched on both hops
#   R2  retire side@sha            -> COMPLETED, RETIRED, gone on NAS and upstream
#   R3  retire side again          -> ALREADY_SYNCED (BRANCH side ALREADY)
#   R4  retire checked-out master  -> refused (master/main)
#   R5  retire a branch not checked out but upstream tip differs -> TIP_MISMATCH, nothing deleted
#   R6  -DryRun                    -> BLOCKED DRYRUN_UNSUPPORTED, exit 2
# Usage: bundle-retire.tests.ps1 [-Only <scenario-prefix>]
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
$testRoot   = "/tmp/sgb-br-$ts"
$bundleDir  = "/home/jenkins/git-bundles/work"

$script:failures = @()
function Assert-True([bool]$Cond, [string]$Note) { if (-not $Cond) { $script:failures += $Note } }

function Invoke-NasSsh([string]$Cmd) {
    $prev = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    try { $out = & ssh -o LogLevel=ERROR -o StrictHostKeyChecking=accept-new -p $Port -i $SshKey "$SshUser@$RemoteHost" $Cmd 2>&1 } finally { $ErrorActionPreference = $prev }
    return @($out | ForEach-Object { "$_" })
}

function New-Repo([string]$Name) {
    $bare = "$testRoot/$Name/bare.git"; $work = "$testRoot/$Name/work"
    $cmd = "mkdir -p '$bare' '$work' && cd '$bare' && git init --bare -q && cd '$work' && git clone -q '$bare' . 2>/dev/null; " +
        "git config user.email t@t.co && git config user.name t && git checkout -q -B master && " +
        "echo base > c.txt && git add -A && git commit -q -m seed && git push -q -u origin master && " +
        "git checkout -q -b side && echo side > s.txt && git add -A && git commit -q -m side && git push -q origin side && git checkout -q master"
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

$bundleFile = $null
try {
    $w = New-Repo 'work'
    $sideSha = Get-Sha $w 'refs/heads/side'
    $bad = '0' * 40
    if (Want 'B') {
        Write-Host '--- B1 bundle side'
        $r = Invoke-Backend $w @('-Action','bundle-branch','-BranchName',"side@$sideSha")
        Assert-True ($r.Code -eq 0) "B1 must exit 0 (exit $($r.Code)): $(Get-Tail $r.Out)"
        $m = [regex]::Match($r.Out, 'BRANCH side BUNDLED path=(\S+) sha=([0-9a-f]{40})')
        Assert-True $m.Success "B1 must report BUNDLED: $(Get-Tail $r.Out)"
        if ($m.Success) {
            $bundleFile = $m.Groups[1].Value
            Assert-True ($bundleFile -like "$bundleDir/side-*.bundle") "B1 bundle path under $bundleDir, got $bundleFile"
            $v = Invoke-NasSsh "cd '$w' && git bundle verify '$bundleFile' >/dev/null 2>&1; echo rc=`$?"
            Assert-True ($v -contains 'rc=0') "B1 bundle must verify: $($v -join ' ')"
            $rest = Invoke-NasSsh "t=`$(mktemp -d) && git init -q --bare `$t && git -C `$t fetch -q '$bundleFile' refs/heads/side:refs/heads/side && git -C `$t rev-parse refs/heads/side; rm -rf `$t"
            Assert-True (($rest -join '').Trim() -eq $sideSha) "B1 bundle must restore to $sideSha, got $($rest -join ' ')"
        }
        Assert-True ((Get-Sha $w 'refs/heads/side') -eq $sideSha) 'B1 branch must be unchanged'

        Write-Host '--- B2 wrong sha'
        $r = Invoke-Backend $w @('-Action','bundle-branch','-BranchName',"side@$bad")
        Assert-True ($r.Code -eq 1 -and $r.Out -match 'TIP_MISMATCH' -and $r.Out -match 'BUNDLE_NOT_CREATED') "B2 must fail with TIP_MISMATCH (exit $($r.Code)): $(Get-Tail $r.Out)"

        Write-Host '--- B3 missing branch'
        $r = Invoke-Backend $w @('-Action','bundle-branch','-BranchName',"nosuch@$sideSha")
        Assert-True ($r.Code -eq 1 -and $r.Out -match 'MISSING') "B3 must fail with MISSING (exit $($r.Code)): $(Get-Tail $r.Out)"
    }
    if (Want 'R') {
        Write-Host '--- R1 retire with wrong sha'
        $r = Invoke-Backend $w @('-Action','retire-branch','-BranchName',"side@$bad")
        Assert-True ($r.Code -eq 1 -and $r.Out -match 'TIP_MISMATCH' -and $r.Out -match 'BRANCH_NOT_RETIRED') "R1 must fail with TIP_MISMATCH (exit $($r.Code)): $(Get-Tail $r.Out)"
        Assert-True ((Get-Sha $w 'refs/heads/side') -eq $sideSha -and (Get-UpSha $w 'side') -eq $sideSha) 'R1 must leave both hops untouched'

        Write-Host '--- R5 upstream tip differs'
        Invoke-NasSsh "cd '$w' && git checkout -q side && echo more >> s.txt && git commit -qam more && git push -q origin side && git reset -q --hard HEAD~1 && git checkout -q master" | Out-Null
        $r = Invoke-Backend $w @('-Action','retire-branch','-BranchName',"side@$sideSha")
        Assert-True ($r.Code -eq 1 -and $r.Out -match 'TIP_MISMATCH') "R5 must fail with TIP_MISMATCH (exit $($r.Code)): $(Get-Tail $r.Out)"
        Assert-True ((Get-Sha $w 'refs/heads/side') -eq $sideSha) 'R5 NAS branch must survive'
        Invoke-NasSsh "cd '$w' && git push -q -f origin side" | Out-Null

        Write-Host '--- R2 retire side'
        $r = Invoke-Backend $w @('-Action','retire-branch','-BranchName',"side@$sideSha")
        Assert-True ($r.Code -eq 0) "R2 must exit 0 (exit $($r.Code)): $(Get-Tail $r.Out)"
        Assert-True ($r.Out -match 'BRANCH side RETIRED') "R2 must report RETIRED: $(Get-Tail $r.Out)"
        Assert-True (-not (Get-Sha $w 'refs/heads/side') -and -not (Get-UpSha $w 'side')) 'R2 side must be gone on both hops'

        Write-Host '--- R3 retire again'
        $r = Invoke-Backend $w @('-Action','retire-branch','-BranchName',"side@$sideSha")
        Assert-True ($r.Code -eq 0 -and $r.Out -match 'BRANCH side ALREADY' -and $r.Out -match '"status":"ALREADY_SYNCED"') "R3 must be ALREADY: $(Get-Tail $r.Out)"

        Write-Host '--- R4 master refused'
        $r = Invoke-Backend $w @('-Action','retire-branch','-BranchName',"master@$sideSha")
        Assert-True ($r.Code -ne 0 -and $r.Out -match 'refuses master') "R4 must refuse master (exit $($r.Code)): $(Get-Tail $r.Out)"
        Assert-True ([bool](Get-Sha $w 'refs/heads/master')) 'R4 master must survive'
    }
    if (Want 'R6') {
        Write-Host '--- R6 DryRun'
        foreach ($act in 'bundle-branch', 'retire-branch') {
            $r = Invoke-Backend $w @('-Action',$act,'-BranchName',"side@$sideSha",'-DryRun')
            Assert-True ($r.Code -eq 2 -and $r.Out -match 'DRYRUN_UNSUPPORTED') "R6 $act -DryRun must be BLOCKED exit 2 (exit $($r.Code)): $(Get-Tail $r.Out)"
        }
    }
} finally {
    Invoke-NasSsh "rm -rf '$testRoot' '$bundleDir'" | Out-Null
}

if ($script:failures.Count -gt 0) {
    Write-Host ''
    Write-Host "FAIL: $($script:failures.Count) assertion(s)"
    $script:failures | ForEach-Object { Write-Host "  - $_" }
    exit 1
}
Write-Host 'GREEN: all scenarios passed'
exit 0
