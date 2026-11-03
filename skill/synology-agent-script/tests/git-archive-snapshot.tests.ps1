# git-archive-snapshot.tests.ps1
# Mode: Live
# Live scenarios for synology-agent-script v1.7.0 git-delete-branches, git-archive-branches, git-snapshot-backup and git-sync-branches -PruneStale
# against a disposable NAS repo (/tmp/sas-gas-<ts>: bare upstream.git, NAS tree work cloned from it) and a local clone of
# the NAS tree over ssh. Never touches a real repo.
#   R1  archive side (equal on all layers)        -> ok, archive/side same sha on clone/NAS/upstream, side and origin/side gone
#   R2  clone copy of d2 has an extra commit      -> exit 1, clone-differs-from-nas, d2 untouched on the NAS
#   P1  snapshot on a clean clone                 -> ok, snapshot null
#   P2  snapshot -Align on a dirty clone          -> ok, branch equal on NAS and upstream, aligned, copy holds n.txt,
#                                                    ignored file kept, HEAD unchanged
#   D1-D3 git-delete-branches: plain delete, -Bundle (bundle verifies, gone on three layers), tips-differ / master refused
#   Q1  -PruneStale: st2 merged, st1 unmerged     -> st2 pruned, st1 restored and SYNCED on three layers
# Usage: git-archive-snapshot.tests.ps1 [-Only <scenario-prefix>]
# Exit 0 = all GREEN. ASCII only on purpose.

param([string]$Only = 'all')

$ErrorActionPreference = 'Stop'
$scriptPath = Join-Path (Split-Path -Parent $PSScriptRoot) 'script\synology-agent-script.ps1'

$RemoteHost = 'rumi725p.synology.me'
$Port       = 23231
$SshUser    = 'root'
$SshKey     = Join-Path $env:USERPROFILE '.ssh\id_ed25519'
$ts         = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
$testRoot   = "/tmp/sas-gas-$ts"
$work       = "$testRoot/work"
$clone      = Join-Path ([IO.Path]::GetTempPath()) "sas-gas-$ts"
$repoName   = "gas-test-$ts"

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
function Invoke-Sas([string]$Action, [string[]]$Extra) {
    $prev = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    try {
        $out = & powershell -NoProfile -ExecutionPolicy Bypass -File $scriptPath -Action $Action -RepoName $repoName -ClonePath $clone -RemoteRoot $work @Extra 2>&1
        $code = $LASTEXITCODE
    } finally { $ErrorActionPreference = $prev }
    $text = (($out | ForEach-Object { "$_" }) -join "`n")
    $line = @($text -split "`n" | Where-Object { $_ -like '{*' }) | Select-Object -Last 1
    $j = if ($line) { $line | ConvertFrom-Json } else { $null }
    return [pscustomobject]@{ Code = $code; Out = $text; J = $j }
}
function Get-NasSha([string]$Ref) { return ((Invoke-NasSsh "cd '$work' && git rev-parse -q --verify refs/heads/$Ref") -join '').Trim() }
function Get-UpSha([string]$Ref) { return ((Invoke-NasSsh "cd '$work' && git ls-remote origin refs/heads/$Ref | cut -f1") -join '').Trim() }
function Get-CloneSha([string]$Ref) { return (Invoke-Git @('rev-parse', '-q', '--verify', $Ref)) }

try {
    $setup = "mkdir -p '$testRoot' && cd '$testRoot' && git init -q --bare upstream.git && git clone -q '$testRoot/upstream.git' work 2>/dev/null; " +
        "cd '$work' && git config user.email t@t.co && git config user.name t && git checkout -q -B master && echo base > a.txt && echo ign.log > .gitignore && git add -A && git commit -q -m seed && git push -q -u origin master && " +
        "git checkout -q -b side && echo s > s.txt && git add -A && git commit -q -m side && git push -q origin side && " +
        "git checkout -q -b d2 master && echo d > d.txt && git add -A && git commit -q -m d2 && git push -q origin d2 && " +
        "git checkout -q -b st1 master && echo t > t.txt && git add -A && git commit -q -m st1 && git branch st2 master && git checkout -q master"
    Invoke-NasSsh $setup | Out-Null
    $prev = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    try { & git clone -q -b master "ssh://$SshUser@${RemoteHost}:$Port$work" $clone 2>&1 | Out-Null } finally { $ErrorActionPreference = $prev }
    Invoke-Git @('config', 'user.email', 't@t.co') | Out-Null
    Invoke-Git @('config', 'user.name', 't') | Out-Null
    Invoke-Git @('branch', '-q', 'side', 'origin/side') | Out-Null
    Invoke-Git @('branch', '-q', 'd2', 'origin/d2') | Out-Null

    if (Want 'R1') {
        Write-Host '--- R1 archive side'
        $sha = Get-NasSha 'side'
        $r = Invoke-Sas 'git-archive-branches' @('-Branches', 'side')
        Assert-True ($r.Code -eq 0 -and $r.J -and $r.J.ok) "R1 must be ok exit 0 (exit $($r.Code)): $($r.Out)"
        Assert-True ((Get-CloneSha 'refs/heads/archive/side') -eq $sha -and (Get-NasSha 'archive/side') -eq $sha -and (Get-UpSha 'archive/side') -eq $sha) "R1 archive/side must equal $sha on three layers"
        Assert-True (-not (Get-CloneSha 'refs/heads/side') -and -not (Get-CloneSha 'refs/remotes/origin/side') -and -not (Get-NasSha 'side') -and -not (Get-UpSha 'side')) 'R1 side and origin/side must be gone'
    }
    if (Want 'R2') {
        Write-Host '--- R2 clone differs'
        Invoke-Git @('checkout', '-q', 'd2') | Out-Null
        Set-Content -LiteralPath (Join-Path $clone 'd.txt') -Value 'local'
        Invoke-Git @('commit', '-qam', 'd2-local') | Out-Null
        Invoke-Git @('checkout', '-q', 'master') | Out-Null
        $nas = Get-NasSha 'd2'
        $r = Invoke-Sas 'git-archive-branches' @('-Branches', 'd2')
        Assert-True ($r.Code -eq 1) "R2 must exit 1 (exit $($r.Code)): $($r.Out)"
        Assert-True ($r.J -and ($r.J.branches | Where-Object { $_.name -eq 'd2' }).state -eq 'clone-differs-from-nas') "R2 must report clone-differs-from-nas: $($r.Out)"
        Assert-True ((Get-NasSha 'd2') -eq $nas -and -not (Get-NasSha 'archive/d2')) 'R2 d2 must be untouched on the NAS'
    }
    if (Want 'P1') {
        Write-Host '--- P1 snapshot clean'
        $r = Invoke-Sas 'git-snapshot-backup' @()
        Assert-True ($r.Code -eq 0 -and $r.J -and $r.J.ok -and $null -eq $r.J.snapshot) "P1 must be ok with no snapshot: $($r.Out)"
    }
    if (Want 'P2') {
        Write-Host '--- P2 snapshot -Align'
        $head = Get-CloneSha 'HEAD'
        Set-Content -LiteralPath (Join-Path $clone 'a.txt') -Value 'changed'
        Set-Content -LiteralPath (Join-Path $clone 'n.txt') -Value 'new'
        Set-Content -LiteralPath (Join-Path $clone 'ign.log') -Value 'x'
        $r = Invoke-Sas 'git-snapshot-backup' @('-Align')
        Assert-True ($r.Code -eq 0 -and $r.J -and $r.J.ok -and $r.J.aligned) "P2 must be ok and aligned: $($r.Out)"
        if ($r.J -and $r.J.snapshot) {
            $b = $r.J.snapshot; $c = $r.J.sha
            Assert-True ($b -like 'backup/pre-sync-*-clone') "P2 branch name must be backup/pre-sync-*-clone, got $b"
            Assert-True ((Get-NasSha $b) -eq $c -and (Get-UpSha $b) -eq $c) 'P2 snapshot branch must be equal on NAS and upstream'
            $files = @(Invoke-NasSsh "cd '$work' && git diff --name-only HEAD $c")
            Assert-True (($files -contains 'a.txt') -and ($files -contains 'n.txt') -and -not ($files -contains 'ign.log')) "P2 snapshot must hold a.txt and n.txt only, got $($files -join ',')"
            Assert-True ($r.J.copy -and (Test-Path (Join-Path $r.J.copy 'n.txt'))) "P2 copy must hold n.txt ($($r.J.copy))"
            if ($r.J.copy -and (Test-Path $r.J.copy)) { Remove-Item -LiteralPath $r.J.copy -Recurse -Force }
        }
        Assert-True ((Invoke-Git @('status', '--porcelain', '--untracked-files=all')) -eq '') 'P2 clone must be clean'
        Assert-True ((Get-Content -LiteralPath (Join-Path $clone 'ign.log')) -eq 'x') 'P2 ignored file must be kept'
        Assert-True ((Get-CloneSha 'HEAD') -eq $head) 'P2 HEAD must be unchanged'
    }
    if (Want 'Q1') {
        Write-Host '--- Q1 -PruneStale'
        $st1 = Get-NasSha 'st1'
        Invoke-Git @('fetch', '-q', 'origin') | Out-Null
        Invoke-NasSsh "cd '$work' && git branch -q -D st1 st2" | Out-Null
        $r = Invoke-Sas 'git-sync-branches' @('-PruneStale', '-Branches', 'st1,master')
        Assert-True ($r.J -and @($r.J.pruned) -contains 'st2' -and @($r.J.restored) -contains 'st1') "Q1 must prune st2 and restore st1: $($r.Out)"
        $row = $r.J.branches | Where-Object { $_.name -eq 'st1' }
        Assert-True ($row -and $row.state -eq 'SYNCED' -and $row.upstream -eq $st1) "Q1 st1 must be SYNCED at $st1 : $($r.Out)"
        Assert-True (-not (Get-CloneSha 'refs/remotes/origin/st2')) 'Q1 origin/st2 must be gone'
        Assert-True ($r.Code -eq 0) "Q1 must exit 0 (exit $($r.Code))"
    }
    if (Want 'D') {
        Write-Host '--- D git-delete-branches'
        Invoke-NasSsh ("cd '$work' && for b in dl1 dl2 dl3; do git checkout -q -b `$b master && echo `$b > `$b.txt && git add -A && git commit -q -m `$b && git push -q origin `$b; done; git checkout -q master") | Out-Null
        Invoke-Git @('fetch', '-q', 'origin') | Out-Null
        foreach ($b in 'dl1', 'dl2', 'dl3') { Invoke-Git @('branch', '-q', $b, "origin/$b") | Out-Null }
        $sha3 = Get-NasSha 'dl3'

        $r = Invoke-Sas 'git-delete-branches' @('-Branches', 'dl1')
        Assert-True ($r.Code -eq 0 -and $r.J -and $r.J.ok) "D1 must be ok exit 0 (exit $($r.Code)): $($r.Out)"
        Assert-True (-not (Get-CloneSha 'refs/heads/dl1') -and -not (Get-CloneSha 'refs/remotes/origin/dl1') -and -not (Get-NasSha 'dl1') -and -not (Get-UpSha 'dl1')) 'D1 dl1 must be gone on three layers'

        $r = Invoke-Sas 'git-delete-branches' @('-Branches', 'dl2', '-Bundle')
        Assert-True ($r.Code -eq 0 -and $r.J -and $r.J.ok) "D2 must be ok exit 0 (exit $($r.Code)): $($r.Out)"
        $row = if ($r.J) { $r.J.branches | Where-Object { $_.name -eq 'dl2' } } else { $null }
        Assert-True ($row -and $row.bundle -like '/home/jenkins/git-bundles/work/dl2-*.bundle') "D2 must report a bundle path: $($r.Out)"
        if ($row -and $row.bundle) {
            $v = Invoke-NasSsh "cd '$work' && git bundle verify '$($row.bundle)' >/dev/null 2>&1; echo rc=`$?"
            Assert-True ($v -contains 'rc=0') "D2 bundle must verify: $($v -join ' ')"
        }
        Assert-True (-not (Get-CloneSha 'refs/heads/dl2') -and -not (Get-NasSha 'dl2') -and -not (Get-UpSha 'dl2')) 'D2 dl2 must be gone on three layers'

        Invoke-Git @('checkout', '-q', 'dl3') | Out-Null
        Set-Content -LiteralPath (Join-Path $clone 'x.txt') -Value 'local'
        Invoke-Git @('add', 'x.txt') | Out-Null
        Invoke-Git @('commit', '-qm', 'dl3-local') | Out-Null
        Invoke-Git @('checkout', '-q', 'master') | Out-Null
        $r = Invoke-Sas 'git-delete-branches' @('-Branches', 'dl3,master')
        Assert-True ($r.Code -eq 1 -and $r.J) "D3 must exit 1 (exit $($r.Code)): $($r.Out)"
        Assert-True ($r.J -and ($r.J.branches | Where-Object { $_.name -eq 'dl3' }).state -eq 'tips-differ') "D3 must report tips-differ: $($r.Out)"
        Assert-True ($r.J -and ($r.J.branches | Where-Object { $_.name -eq 'master' }).state -eq 'refused-main') "D3 must refuse master: $($r.Out)"
        Assert-True ((Get-NasSha 'dl3') -eq $sha3 -and (Get-UpSha 'dl3') -eq $sha3 -and [bool](Get-NasSha 'master')) 'D3 dl3 and master must be untouched'
    }
} finally {
    Invoke-NasSsh "rm -rf '$testRoot' /home/jenkins/git-bundles/work" | Out-Null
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
