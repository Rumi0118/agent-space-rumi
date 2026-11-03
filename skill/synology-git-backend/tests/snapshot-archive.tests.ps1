# snapshot-archive.tests.ps1
# Mode: Live
# SPEC-8.4  idempotent retry (A2 archive-branch again is ALREADY) and no-change (S1 clean tree)
# Live scenarios (disposable /tmp bare+work repos on the NAS, never a real repo) for snapshot-backup and archive-branch (v2.30.0).
#   S1  clean tree                             -> ALREADY_SYNCED, no backup branch
#   S2  tracked edit + untracked file           -> COMPLETED, backup/pre-sync-* on NAS == upstream, commit holds both files,
#                                                  parent is HEAD, tree untouched (still dirty), FILE lines listed
#   S3  -Align on a dirty tree                  -> COMPLETED, ALIGNED, tree clean, tar copy exists, ignored file kept
#   S4  merge in progress                       -> FAILED, nothing created
#   A1  archive-branch side (equal both hops)   -> ARCHIVED, archive/side on both == old sha, side gone on both
#   A2  archive-branch side again               -> ALREADY_SYNCED (BRANCH side ALREADY)
#   A3  NAS-only branch                         -> FAILED NOT_SYNCED, branch untouched, no archive created
#   A4  checked-out branch master               -> FAILED CHECKED_OUT
#   A5  archive/x as input                      -> refused (invalid -BranchName)
#   A6  -DryRun                                 -> BLOCKED DRYRUN_UNSUPPORTED, exit 2
# Usage: snapshot-archive.tests.ps1 [-Only <scenario-prefix>]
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
$testRoot   = "/tmp/sgb-sa-$ts"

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
        "echo base > c.txt && echo ign.log > .gitignore && git add -A && git commit -q -m seed && git push -q -u origin master && " +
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
function Get-Backups([string]$Work) { return @(Invoke-NasSsh "cd '$Work' && git for-each-ref --format='%(refname:short)' refs/heads/backup" | Where-Object { $_ }) }
function Get-Dirty([string]$Work) { return [int]((Invoke-NasSsh "cd '$Work' && git status --porcelain --untracked-files=all | wc -l") -join '').Trim() }

try {
    $w = New-Repo 'A'
    if (Want 'S1') {
        Write-Host '--- S1 clean tree'
        $r = Invoke-Backend $w @('-Action','snapshot-backup')
        Assert-True ($r.Code -eq 0) "S1 must exit 0 (exit $($r.Code)): $(Get-Tail $r.Out)"
        Assert-True ($r.Out -match '"status":"ALREADY_SYNCED"') "S1 must be ALREADY_SYNCED: $(Get-Tail $r.Out)"
        Assert-True ((Get-Backups $w).Count -eq 0) 'S1 must not create a backup branch'
    }
    if (Want 'S2') {
        Write-Host '--- S2 snapshot without align'
        Invoke-NasSsh "cd '$w' && echo changed > c.txt && echo new > n.txt && echo x > ign.log" | Out-Null
        $head = Get-Sha $w 'HEAD'
        $r = Invoke-Backend $w @('-Action','snapshot-backup')
        Assert-True ($r.Code -eq 0) "S2 must exit 0 (exit $($r.Code)): $(Get-Tail $r.Out)"
        Assert-True ($r.Out -match '"status":"COMPLETED"') "S2 must be COMPLETED: $(Get-Tail $r.Out)"
        $m = [regex]::Match($r.Out, 'SNAPSHOT branch=(\S+) sha=([0-9a-f]{40})')
        Assert-True $m.Success "S2 must print SNAPSHOT branch= sha=: $(Get-Tail $r.Out)"
        if ($m.Success) {
            $b = $m.Groups[1].Value; $c = $m.Groups[2].Value
            Assert-True ($b -like 'backup/pre-sync-*') "S2 branch name must be backup/pre-sync-*, got $b"
            Assert-True ((Get-Sha $w "refs/heads/$b") -eq $c -and (Get-UpSha $w $b) -eq $c) 'S2 backup branch must be equal on NAS and upstream'
            Assert-True ((Get-Sha $w "$c^") -eq $head) 'S2 snapshot parent must be HEAD'
            $files = @(Invoke-NasSsh "cd '$w' && git diff --name-only HEAD $c")
            Assert-True (($files -contains 'c.txt') -and ($files -contains 'n.txt') -and -not ($files -contains 'ign.log')) "S2 snapshot must hold c.txt and n.txt but not ign.log, got $($files -join ',')"
        }
        Assert-True ($r.Out -match 'FILE A n\.txt' -and $r.Out -match 'FILE M c\.txt') "S2 must list FILE lines: $($r.Out)"
        Assert-True ((Get-Dirty $w) -eq 2) 'S2 tree must be left untouched without -Align'
        Assert-True ((Get-Sha $w 'HEAD') -eq $head) 'S2 HEAD must be unchanged'
    }
    if (Want 'S3') {
        Write-Host '--- S3 snapshot -Align'
        Invoke-NasSsh "cd '$w' && echo changed > c.txt && echo new > n.txt && echo x > ign.log" | Out-Null
        $head = Get-Sha $w 'HEAD'
        $r = Invoke-Backend $w @('-Action','snapshot-backup','-Align')
        Assert-True ($r.Code -eq 0) "S3 must exit 0 (exit $($r.Code)): $(Get-Tail $r.Out)"
        Assert-True ($r.Out -match 'ALIGNED tree=clean') "S3 must report ALIGNED: $(Get-Tail $r.Out)"
        Assert-True ((Get-Dirty $w) -eq 0) 'S3 tree must be clean after -Align'
        Assert-True ((Get-Sha $w 'HEAD') -eq $head) 'S3 HEAD must be unchanged'
        $tar = [regex]::Match($r.Out, 'copy=(\S+\.tar)').Groups[1].Value
        Assert-True ($tar -and ((Invoke-NasSsh "tar -tf '$tar'") -contains 'n.txt')) "S3 tar copy must contain n.txt ($tar)"
        Assert-True (((Invoke-NasSsh "cd '$w' && cat ign.log") -join '') -eq 'x') 'S3 ignored file must be kept'
        if ($tar) { Invoke-NasSsh "rm -f '$tar'" | Out-Null }
    }
    if (Want 'S4') {
        Write-Host '--- S4 merge in progress'
        Invoke-NasSsh "cd '$w' && echo m > c.txt && git commit -qam m1 && git checkout -q -b mx HEAD~1 && echo o > c.txt && git commit -qam m2 && git merge master >/dev/null 2>&1; true" | Out-Null
        $before = (Get-Backups $w).Count
        $r = Invoke-Backend $w @('-Action','snapshot-backup')
        Assert-True ($r.Code -eq 1) "S4 must exit 1 (exit $($r.Code)): $(Get-Tail $r.Out)"
        Assert-True ((Get-Backups $w).Count -eq $before) 'S4 must not create a backup branch'
        Invoke-NasSsh "cd '$w' && git merge --abort && git checkout -q master" | Out-Null
    }
    if (Want 'A1') {
        Write-Host '--- A1 archive side'
        $sha = Get-Sha $w 'refs/heads/side'
        $r = Invoke-Backend $w @('-Action','archive-branch','-BranchName','side')
        Assert-True ($r.Code -eq 0) "A1 must exit 0 (exit $($r.Code)): $(Get-Tail $r.Out)"
        Assert-True ($r.Out -match 'BRANCH side ARCHIVED archive=archive/side') "A1 must report ARCHIVED: $(Get-Tail $r.Out)"
        Assert-True ((Get-Sha $w 'refs/heads/archive/side') -eq $sha -and (Get-UpSha $w 'archive/side') -eq $sha) 'A1 archive/side must equal the old sha on both hops'
        Assert-True (-not (Get-Sha $w 'refs/heads/side') -and -not (Get-UpSha $w 'side')) 'A1 side must be gone on both hops'
    }
    if (Want 'A2') {
        Write-Host '--- A2 archive side again'
        $r = Invoke-Backend $w @('-Action','archive-branch','-BranchName','side')
        Assert-True ($r.Code -eq 0) "A2 must exit 0 (exit $($r.Code)): $(Get-Tail $r.Out)"
        Assert-True ($r.Out -match 'BRANCH side ALREADY' -and $r.Out -match '"status":"ALREADY_SYNCED"') "A2 must be ALREADY: $(Get-Tail $r.Out)"
    }
    if (Want 'A3') {
        Write-Host '--- A3 NAS-only branch'
        Invoke-NasSsh "cd '$w' && git branch nasonly master" | Out-Null
        $r = Invoke-Backend $w @('-Action','archive-branch','-BranchName','nasonly')
        Assert-True ($r.Code -eq 1) "A3 must exit 1 (exit $($r.Code)): $(Get-Tail $r.Out)"
        Assert-True ($r.Out -match 'BRANCH nasonly NOT_SYNCED') "A3 must report NOT_SYNCED: $(Get-Tail $r.Out)"
        Assert-True ((Get-Sha $w 'refs/heads/nasonly') -and -not (Get-Sha $w 'refs/heads/archive/nasonly')) 'A3 branch must be untouched and no archive created'
    }
    if (Want 'A4') {
        Write-Host '--- A4 checked-out branch'
        $r = Invoke-Backend $w @('-Action','archive-branch','-BranchName','master')
        Assert-True ($r.Code -eq 1) "A4 must exit 1 (exit $($r.Code)): $(Get-Tail $r.Out)"
        Assert-True ($r.Out -match 'BRANCH master CHECKED_OUT') "A4 must report CHECKED_OUT: $(Get-Tail $r.Out)"
    }
    if (Want 'A5') {
        Write-Host '--- A5 archive/* input'
        $r = Invoke-Backend $w @('-Action','archive-branch','-BranchName','archive/side')
        Assert-True ($r.Code -ne 0) "A5 must be refused (exit $($r.Code)): $(Get-Tail $r.Out)"
    }
    if (Want 'A6') {
        Write-Host '--- A6 DryRun'
        foreach ($act in 'archive-branch', 'snapshot-backup') {
            $r = Invoke-Backend $w @('-Action',$act,'-BranchName','side','-DryRun')
            Assert-True ($r.Code -eq 2 -and $r.Out -match 'DRYRUN_UNSUPPORTED') "A6 $act -DryRun must be BLOCKED exit 2 (exit $($r.Code)): $(Get-Tail $r.Out)"
        }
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
