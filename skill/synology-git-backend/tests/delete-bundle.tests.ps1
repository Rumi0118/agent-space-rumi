# delete-bundle.tests.ps1
# Mode: Live
# SPEC-8.7  delete / non-ASCII-safe path handling (delete-bundle refuses anything but a plain bundle file name)
# SPEC-8.8  result format, error codes and exit codes (COMPLETED 0, FAILED 1, BLOCKED 2)
# Live scenarios (a disposable repo name; only its own /home/jenkins/git-bundles/<repo> directory is touched) for delete-bundle (v2.39.0).
#   D1  describe lists delete-bundle in actions and capabilities, version 2.39.0 (offline part, no ssh)
#   S1  bare file name            -> COMPLETED, exit 0, output names the file, file gone on the NAS
#   S2  <repo>/<file> form        -> COMPLETED, exit 0, file gone
#   S3  no -ConfirmDelete         -> BLOCKED CONFIRM_REQUIRED, exit 2, file stays
#   S4  x.txt, x.bundle.bak, directory d.bundle -> refused, non-zero exit, all stay
#   S5  (covered inside S4 loop)
#   S6  .., leading /, more than one level, bad repo character, blank -> refused, sentinel outside the directory stays
#   S7  missing file              -> FAILED NOT_FOUND, exit 1
#   S8  -DryRun                   -> BLOCKED DRYRUN_UNSUPPORTED, exit 2, file stays; SPEC row and docs list delete-bundle
# Usage: powershell -NoProfile -File tests\delete-bundle.tests.ps1
# Exit 0 = all GREEN. ASCII only on purpose.
param([string]$Only='all')
$ErrorActionPreference = 'Stop'

$sgbAuditLog = Join-Path ([IO.Path]::GetTempPath()) "sgb-live-audit-$PID.log"
$skillRoot  = Split-Path -Parent $PSScriptRoot
$scriptPath = Join-Path $skillRoot 'synology-git-backend.ps1'
$RemoteHost = 'rumi725p.synology.me'
$Port = 23231
$SshUser = 'root'
$SshKey = Join-Path $env:USERPROFILE '.ssh\id_ed25519'
$ts = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
$repoName = "sgb-db-$ts"
$testRoot = "/tmp/sgb-db-$ts"
$work = "$testRoot/$repoName"
$bundleDir = "/home/jenkins/git-bundles/$repoName"
$script:failures = New-Object System.Collections.Generic.List[string]

function Assert-True([bool]$Cond, [string]$Note) {
    if (-not $Cond) { $script:failures.Add($Note) | Out-Null }
}

function Invoke-NasSsh([string]$Cmd) {
    $prev = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        $o = & ssh -o LogLevel=ERROR -o StrictHostKeyChecking=accept-new -p $Port -i $SshKey "$SshUser@$RemoteHost" $Cmd 2>&1
        return @($o | ForEach-Object { "$_" })
    } finally { $ErrorActionPreference = $prev }
}

function Test-NasFile([string]$Path) {
    $o = Invoke-NasSsh "if [ -f '$Path' ]; then echo PRESENT; else echo ABSENT; fi"
    return (($o -join "`n") -match 'PRESENT')
}

function Test-NasAny([string]$Path) {
    $o = Invoke-NasSsh "if [ -e '$Path' ]; then echo PRESENT; else echo ABSENT; fi"
    return (($o -join "`n") -match 'PRESENT')
}

function Invoke-Backend([string[]]$Extra) {
    $prev = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        $o = & powershell -NoProfile -ExecutionPolicy Bypass -File $scriptPath -RemoteHost $RemoteHost -Port $Port -SshUser $SshUser -SshKey $SshKey -RemoteRoot $work -AuditLogPath $sgbAuditLog @Extra 2>&1
        $code = $LASTEXITCODE
    } finally { $ErrorActionPreference = $prev }
    return [pscustomobject]@{ Code = $code; Out = (@($o | ForEach-Object { "$_" }) -join "`n") }
}

function Invoke-Delete([string]$Name, [bool]$Confirm, [bool]$Dry) {
    $a = @('-Action', 'delete-bundle', '-BundleName', $Name)
    if ($Confirm) { $a += '-ConfirmDelete' }
    if ($Dry) { $a += '-DryRun' }
    return (Invoke-Backend $a)
}

function Get-Tail([string]$s) { if ($s.Length -gt 400) { return $s.Substring($s.Length - 400) } else { return $s } }

try {
    # ---- D1: describe (offline) -------------------------------------------------
    $d = & powershell -NoProfile -ExecutionPolicy Bypass -File $scriptPath -Action describe 2>&1
    $dtxt = (@($d | ForEach-Object { "$_" }) -join "`n")
    $meta = $null
    try { $meta = $dtxt | ConvertFrom-Json } catch { $meta = $null }
    Assert-True ($null -ne $meta) "D1 describe output is not JSON: $(Get-Tail $dtxt)"
    if ($null -ne $meta) {
        Assert-True (@($meta.actions) -contains 'delete-bundle') 'D1 describe actions lacks delete-bundle'
        Assert-True (@($meta.capabilities) -contains 'delete-bundle') 'D1 describe capabilities lacks delete-bundle'
        Assert-True ($meta.version -eq '2.43.0') "D1 describe version is '$($meta.version)', expected 2.39.0"
    }

    # ---- live setup: a disposable repo dir + its bundle dir -----------------------
    $setup = Invoke-NasSsh "set -e; mkdir -p '$work' && cd '$work' && git init -q . && mkdir -p '$bundleDir' && echo ok"
    if (-not (($setup -join "`n") -match 'ok')) { throw "setup failed: $($setup -join ' | ')" }
    $sentinel = "$testRoot/sentinel.bundle"
    [void](Invoke-NasSsh "echo keep > '$sentinel'")

    function New-Bundle([string]$Name) { [void](Invoke-NasSsh "echo x > '$bundleDir/$Name'") }

    # ---- S3: no confirmation ------------------------------------------------------
    New-Bundle 's3.bundle'
    $r = Invoke-Delete 's3.bundle' $false $false
    Assert-True ($r.Code -eq 2) "S3 exit $($r.Code), expected 2 :: $(Get-Tail $r.Out)"
    Assert-True ($r.Out -match 'BLOCKED') 'S3 output lacks BLOCKED'
    Assert-True ($r.Out -match 'CONFIRM_REQUIRED') 'S3 output lacks CONFIRM_REQUIRED'
    Assert-True (Test-NasFile "$bundleDir/s3.bundle") 'S3 file was deleted without confirmation'

    # ---- S1: bare name --------------------------------------------------------------
    New-Bundle 's1.bundle'
    $r = Invoke-Delete 's1.bundle' $true $false
    Assert-True ($r.Code -eq 0) "S1 exit $($r.Code), expected 0 :: $(Get-Tail $r.Out)"
    Assert-True ($r.Out -match 'COMPLETED') 'S1 output lacks COMPLETED'
    Assert-True ($r.Out -match 's1\.bundle') 'S1 output lacks the file name'
    Assert-True (-not (Test-NasFile "$bundleDir/s1.bundle")) 'S1 file still present'

    # ---- S2: <repo>/<file> ----------------------------------------------------------
    New-Bundle 's2.bundle'
    $r = Invoke-Delete "$repoName/s2.bundle" $true $false
    Assert-True ($r.Code -eq 0) "S2 exit $($r.Code), expected 0 :: $(Get-Tail $r.Out)"
    Assert-True ($r.Out -match 'COMPLETED') 'S2 output lacks COMPLETED'
    Assert-True ($r.Out -match 's2\.bundle') 'S2 output lacks the file name'
    Assert-True (-not (Test-NasFile "$bundleDir/s2.bundle")) 'S2 file still present'

    # ---- S4/S5: non-bundle names and a directory --------------------------------
    [void](Invoke-NasSsh "echo x > '$bundleDir/x.txt'; echo x > '$bundleDir/x.bundle.bak'; mkdir -p '$bundleDir/d.bundle'")
    foreach ($n in @('x.txt', 'x.bundle.bak', 'd.bundle')) {
        $r = Invoke-Delete $n $true $false
        Assert-True ($r.Code -ne 0) "S4 '$n' exit 0, expected non-zero :: $(Get-Tail $r.Out)"
        Assert-True (Test-NasAny "$bundleDir/$n") "S4 '$n' no longer exists"
    }

    # ---- S6: path escape and malformed names ---------------------------------------
    $bad = @('../sentinel.bundle', '..', '/etc/passwd.bundle', 'a/b/c.bundle', 'bad repo/x.bundle', "bad;repo/x.bundle", '', '   ')
    foreach ($n in $bad) {
        $r = Invoke-Delete $n $true $false
        Assert-True ($r.Code -ne 0) "S6 '$n' exit 0, expected non-zero :: $(Get-Tail $r.Out)"
    }
    Assert-True (Test-NasFile $sentinel) 'S6 sentinel file outside the bundle directory was deleted'
    Assert-True (Test-NasAny $bundleDir) 'S6 bundle directory is gone'

    # ---- S7: missing file -----------------------------------------------------------
    $r = Invoke-Delete 'no-such-file.bundle' $true $false
    Assert-True ($r.Code -eq 1) "S7 exit $($r.Code), expected 1 :: $(Get-Tail $r.Out)"
    Assert-True ($r.Out -match 'FAILED') 'S7 output lacks FAILED'
    Assert-True ($r.Out -match 'NOT_FOUND') 'S7 output lacks NOT_FOUND'

    # ---- S8: dry run + docs/SPEC rows -------------------------------------------------
    New-Bundle 's8.bundle'
    $r = Invoke-Delete 's8.bundle' $true $true
    Assert-True ($r.Code -eq 2) "S8 exit $($r.Code), expected 2 :: $(Get-Tail $r.Out)"
    Assert-True ($r.Out -match 'BLOCKED') 'S8 output lacks BLOCKED'
    Assert-True ($r.Out -match 'DRYRUN_UNSUPPORTED') 'S8 output lacks DRYRUN_UNSUPPORTED'
    Assert-True (Test-NasFile "$bundleDir/s8.bundle") 'S8 dry run deleted the file'

    $specCandidates = @(
        (Join-Path (Split-Path -Parent (Split-Path -Parent $skillRoot)) 'project\synology-agent-script-maintain\Synology-git-backend-SPEC.md')
    )
    $specText = $null
    foreach ($c in $specCandidates) { if (Test-Path -LiteralPath $c) { $specText = [IO.File]::ReadAllText($c) } }
    if ($null -ne $specText) {
        Assert-True ($specText -match '(?m)^\|[^\r\n]*delete-bundle') 'S8 SPEC section 4 has no delete-bundle row'
    }
    $skillText = [IO.File]::ReadAllText((Join-Path $skillRoot 'SKILL.md'))
    $readmeText = [IO.File]::ReadAllText((Join-Path $skillRoot 'README.md'))
    Assert-True ($skillText -match 'delete-bundle') 'S8 SKILL.md does not list delete-bundle'
    Assert-True ($readmeText -match 'delete-bundle') 'S8 README.md does not list delete-bundle'
}
finally {
    # only the disposable repo's own directories; never a shared bundle directory
    if ($repoName -match '^sgb-db-\d+$') {
        [void](Invoke-NasSsh "rm -rf '$testRoot' '$bundleDir'")
    }
}

if ($script:failures.Count -gt 0) {
    Write-Output "FAIL: $($script:failures.Count) assertion(s)"
    foreach ($f in $script:failures) { Write-Output "  - $f" }
    exit 1
}
Write-Output 'GREEN: all scenarios passed'
exit 0
