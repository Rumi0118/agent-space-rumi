#requires -Version 5.1
# Publish leaves no uncommitted copy behind (v2.23.0). After sync-upload-ahead publishes, a FileMap 'local' that is the
# local clone's own working copy of the published path (same path under the work tree top level as 'remote') is an
# uncommitted copy of what is now published; it kept the clone DIRTY and peers could not tell whose it was.
# Restore-PublishedLocalCopies (upstream-baseline.ps1) reverts such a copy only when its blob equals the published
# blob, and only prints a copy that differs. This test runs the function against temp git repos (a local bare upstream,
# a 'publisher' clone that makes the published commit, a 'local' clone that holds the copies) and checks the main script
# text for the call. Local only: the remote is never contacted; the published blob comes from a scriptblock.
$ErrorActionPreference = 'Stop'
$assetRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$helper = Join-Path $assetRoot 'upstream-baseline.ps1'
if (-not (Test-Path -LiteralPath $helper)) { Write-Host 'FAIL: upstream-baseline.ps1 missing'; exit 1 }
. $helper
if (-not (Get-Command Restore-PublishedLocalCopies -ErrorAction SilentlyContinue)) { Write-Host 'FAIL: Restore-PublishedLocalCopies is not defined in upstream-baseline.ps1'; exit 1 }
$tool = 'synology-git-' + 'backend'
$mainText = [IO.File]::ReadAllText((Join-Path $assetRoot ($tool + '.ps1')))
$fail = @()
function Pass([string]$m) { Write-Host "PASS: $m" }
function Fail([string]$m) { Write-Host "FAIL: $m"; $script:fail += $m }
$tmp = Join-Path ([IO.Path]::GetTempPath()) ('rpl-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Force -Path $tmp | Out-Null
$utf8 = [Text.UTF8Encoding]::new($false)
function G([string]$repo, [string[]]$a) {
    $prev = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    $o = & git -C $repo -c user.name=t -c user.email=t@t -c core.autocrlf=false -c init.defaultBranch=master @a 2>&1
    $code = $LASTEXITCODE
    $ErrorActionPreference = $prev
    return [pscustomobject]@{ Code = $code; Out = (($o | ForEach-Object { "$_" }) -join "`n") }
}
function Put([string]$repo, [string]$rel, [string]$t) {
    $p = Join-Path $repo $rel
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $p) | Out-Null
    [IO.File]::WriteAllText($p, $t, $utf8)
}
function Get-Text([string]$repo, [string]$rel) { return [IO.File]::ReadAllText((Join-Path $repo $rel)) }
function Status([string]$repo) { return ((G $repo @('status', '--short', '--untracked-files=all')).Out) }
function Run-Restore([object[]]$entries, [string]$pub) {
    $gb = { param($p) (G $pub @('rev-parse', "HEAD:$p")).Out.Trim() }.GetNewClosure()
    return (@(Restore-PublishedLocalCopies -Entries $entries -GetPublishedBlob $gb | ForEach-Object { "$_" }) -join "`n")
}

try {
    $up = Join-Path $tmp 'upstream.git'; $pub = Join-Path $tmp 'publisher'; $cl = Join-Path $tmp 'local'
    New-Item -ItemType Directory -Force -Path $up, $pub | Out-Null
    [void](G $up @('init', '-q', '--bare'))
    [void](G $pub @('init', '-q')); [void](G $pub @('remote', 'add', 'origin', $up))
    Put $pub 'd/a.txt' "a1`n"; Put $pub 'd/c.txt' "c1`n"; Put $pub 'peer.txt' "p1`n"; Put $pub 'other/a.txt' "o1`n"
    [void](G $pub @('add', '-A')); [void](G $pub @('commit', '-q', '-m', 'c1')); [void](G $pub @('push', '-q', 'origin', 'master'))
    [void](G $tmp @('clone', '-q', $up, $cl))
    [void](G $cl @('config', 'core.autocrlf', 'false'))   # the function runs plain git in the clone; make it agree with this test's own git calls
    $before = Status $cl
    if ($before) { throw "test setup: the local clone is not clean: $before" }

    # the callers' flow: edit a copy (inside the clone), publish it (publisher commit), the copy stays in the clone
    Put $cl 'd/a.txt' "a2 edited`n"                       # (a) tracked, edited in place, will be published
    Put $cl 'd/new.txt' "n1 new file`n"                   # (b) untracked, will be published as a new file
    Put $cl 'd/c.txt' "c2 mine`n"                         # (c) tracked, the published bytes will differ from mine
    Put $cl 'peer.txt' "p2 peer dirty`n"                  # (d) a peer's dirty tracked file, not in the entries
    Put $cl 'peer-new.txt' "peer untracked`n"             # (d) a peer's untracked file
    Put $cl 'other/a.txt' "o2 not mapped here`n"          # (f) same leaf, other path: remote says d/a.txt
    $outside = Join-Path $tmp 'outside'; New-Item -ItemType Directory -Force -Path $outside | Out-Null
    Put $outside 'a.txt' "a2 edited`n"                    # (e) a copy outside every work tree with the published bytes
    $peerStatusBefore = Status $cl
    Put $pub 'd/a.txt' "a2 edited`n"; Put $pub 'd/new.txt' "n1 new file`n"; Put $pub 'd/c.txt' "c2 published`n"
    [void](G $pub @('add', '-A')); [void](G $pub @('commit', '-q', '-m', 'publish')); [void](G $pub @('push', '-q', 'origin', 'master'))

    $entries = @(
        [pscustomobject]@{ local = (Join-Path $cl 'd/a.txt'); remote = 'd/a.txt' },
        [pscustomobject]@{ local = (Join-Path $cl 'd/new.txt'); remote = 'd/new.txt' },
        [pscustomobject]@{ local = (Join-Path $cl 'd/c.txt'); remote = 'd/c.txt' },
        [pscustomobject]@{ local = (Join-Path $outside 'a.txt'); remote = 'd/a.txt' },
        [pscustomobject]@{ local = (Join-Path $cl 'other/a.txt'); remote = 'd/a.txt' }
    )
    $cBytes = Get-Text $cl 'd/c.txt'; $oBytes = Get-Text $cl 'other/a.txt'; $outBytes = Get-Text $outside 'a.txt'
    $peerBytes = Get-Text $cl 'peer.txt'; $peerNewBytes = Get-Text $cl 'peer-new.txt'
    $out = Run-Restore $entries $pub
    $after = Status $cl

    # (a) tracked file edited in place
    if ($out -match 'RESTORED: d/a\.txt' -and (Get-Text $cl 'd/a.txt').Trim() -eq 'a1' -and $after -notmatch 'd/a\.txt') { Pass '(a) tracked edited copy restored to HEAD, no status entry' } else { Fail "(a) tracked edited copy: out=[$out] status=[$after]" }
    # (b) untracked file the publish added
    if ($out -match 'RESTORED: d/new\.txt' -and -not (Test-Path -LiteralPath (Join-Path $cl 'd/new.txt')) -and $after -notmatch 'd/new\.txt') { Pass '(b) untracked published copy removed, no status entry' } else { Fail "(b) untracked copy: out=[$out] status=[$after]" }
    # (c) differing bytes
    if ($out -match 'LEFT: d/c\.txt' -and (Get-Text $cl 'd/c.txt') -ceq $cBytes -and $after -match 'd/c\.txt') { Pass '(c) differing copy kept byte for byte and printed as LEFT' } else { Fail "(c) differing copy: out=[$out] status=[$after]" }
    # (d) peer's files
    if ((Get-Text $cl 'peer.txt') -ceq $peerBytes -and (Get-Text $cl 'peer-new.txt') -ceq $peerNewBytes -and $after -match 'peer\.txt' -and $after -match 'peer-new\.txt') { Pass "(d) a peer's dirty tracked file and untracked file untouched" } else { Fail "(d) peer files changed: status=[$after]" }
    # (e) outside every work tree
    if ((Test-Path -LiteralPath (Join-Path $outside 'a.txt')) -and (Get-Text $outside 'a.txt') -ceq $outBytes -and $out -notmatch [regex]::Escape($outside)) { Pass '(e) a copy outside every git work tree untouched' } else { Fail "(e) outside copy: out=[$out]" }
    # (f) path inside the clone differs from remote
    if ((Get-Text $cl 'other/a.txt') -ceq $oBytes -and $out -notmatch 'other/a\.txt') { Pass '(f) entry whose clone path differs from remote untouched' } else { Fail "(f) mismatched path: out=[$out]" }
    # the whole point: status holds only what was there before the restore minus the published copies
    $expected = (($peerStatusBefore -split "`n") | Where-Object { $_ -notmatch 'd/a\.txt|d/new\.txt' }) -join "`n"
    if ($after -ceq $expected) { Pass 'git status --short after = before the restore minus the two published copies' } else { Fail "status after=[$after] expected=[$expected]" }
    # idempotent: a second run restores nothing more
    $out2 = Run-Restore $entries $pub
    if ($out2 -notmatch 'RESTORED') { Pass 'a second run restores nothing' } else { Fail "second run restored again: [$out2]" }
    # a published blob that cannot be read leaves the file alone
    Put $cl 'd/a.txt' "a2 edited`n"
    $o3 = @(Restore-PublishedLocalCopies -Entries @($entries[0]) -GetPublishedBlob { param($p) $null } | ForEach-Object { "$_" }) -join "`n"
    if ($o3 -match 'LEFT: d/a\.txt' -and (Get-Text $cl 'd/a.txt') -eq "a2 edited`n") { Pass 'unreadable published blob: file left and printed' } else { Fail "unreadable blob: [$o3]" }

    # main script: the call sits in the sync-upload-ahead action after the publish returned, blob from the commit
    $start = $mainText.IndexOf("'sync-upload-ahead' {")
    $end = $mainText.IndexOf("'list' {", $start)
    if ($start -lt 0 -or $end -lt $start) { Fail 'cannot find the sync-upload-ahead block in the main script' } else {
        $blk = $mainText.Substring($start, $end - $start)
        $pCore = $blk.IndexOf('Invoke-PublishCore')
        $pCall = $blk.IndexOf('Restore-PublishedLocalCopies')
        if ($pCore -ge 0 -and $pCall -gt $pCore) { Pass 'main script calls Restore-PublishedLocalCopies in sync-upload-ahead after Invoke-PublishCore' } else { Fail "call order in the sync-upload-ahead block: Invoke-PublishCore at $pCore, Restore-PublishedLocalCopies at $pCall" }
        if ($blk -match 'rev-parse\s+(\$\{?suaSha\}?)') { Pass 'published blob is read from the published commit (rev-parse <sha>:<remote>)' } else { Fail 'the published blob is not read from the published commit sha' }
        $pTry = $blk.LastIndexOf('} finally {', $pCall)
        if ($pTry -gt $pCore) { Pass 'the call is after the temp-worktree cleanup (finally), so a publish that threw restores nothing' } else { Fail 'the call is not after the finally block that follows the publish' }
    }
} catch {
    Fail "test error: $($_.Exception.Message)"
} finally {
    Remove-Item -LiteralPath $tmp -Recurse -ErrorAction SilentlyContinue
}
if ($fail.Count -gt 0) { exit 1 }
Write-Host 'GREEN: a publish leaves no uncommitted copy of a published file in the local clone; a differing copy is only printed'
exit 0
