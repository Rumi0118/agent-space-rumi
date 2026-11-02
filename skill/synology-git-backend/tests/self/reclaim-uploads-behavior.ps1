#requires -Version 5.1
# reclaim-uploads proof (v2.28.0): only paths whose working copy equals the caller's own upload are reclaimed;
# anything else makes the whole batch refuse with nothing touched. Uses only temp git repos. ASCII only.
$ErrorActionPreference = 'Stop'
$assetRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$helper = Join-Path $assetRoot 'upstream-baseline.ps1'
if (-not (Test-Path -LiteralPath $helper)) { Write-Host "FAIL: upstream-baseline.ps1 missing"; exit 1 }
. $helper
if (-not (Get-Command Invoke-ReclaimUploads -ErrorAction SilentlyContinue)) { Write-Host "FAIL: Invoke-ReclaimUploads is not defined"; exit 1 }
$fail = @()
$tmp = Join-Path ([IO.Path]::GetTempPath()) ('ru-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Force -Path $tmp | Out-Null
$utf8 = [Text.UTF8Encoding]::new($false)
function G([string]$repo, [string[]]$a) {
    $prev = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    $o = & git -C $repo -c user.name=t -c user.email=t@t -c core.autocrlf=false -c init.defaultBranch=master @a 2>&1
    $code = $LASTEXITCODE
    $ErrorActionPreference = $prev
    return [pscustomobject]@{ Code = $code; Out = (($o | ForEach-Object { "$_" }) -join "`n") }
}
function Runner([string]$repo) { return { param($a) G $repo $a }.GetNewClosure() }
function Put([string]$repo, [string]$rel, [string]$t) {
    $p = Join-Path $repo $rel
    $d = Split-Path -Parent $p
    if (-not (Test-Path -LiteralPath $d)) { New-Item -ItemType Directory -Force -Path $d | Out-Null }
    [IO.File]::WriteAllText($p, $t, $utf8)
}
function Read-File([string]$repo, [string]$rel) { $p = Join-Path $repo $rel; if (Test-Path -LiteralPath $p) { return [IO.File]::ReadAllText($p, $utf8) } else { return $null } }
function Blob([string]$t) { return (Get-GitBlobSha -Bytes $utf8.GetBytes($t)) }
function Commit([string]$repo, [string]$msg) { [void](G $repo @('add', '-A')); [void](G $repo @('commit', '-q', '-m', $msg)); return (G $repo @('rev-parse', 'HEAD')).Out.Trim() }
function Entry([string]$remote, [string]$content) { return [pscustomobject]@{ remote = $remote; blob = (Blob $content) } }
function Snap([string]$repo) { return ((G $repo @('status', '--porcelain', '--untracked-files=all')).Out + '|' + (G $repo @('rev-parse', 'HEAD')).Out + '|' + (G $repo @('ls-files', '-s')).Out) }

function New-Repo([string]$name) {
    $r = Join-Path $tmp $name; New-Item -ItemType Directory -Force -Path $r | Out-Null
    [void](G $r @('init', '-q'))
    Put $r 'tracked.txt' 'head content'
    Put $r 'other.txt' 'other head'
    Put $r 'sub/deep.txt' 'deep head'
    [void](Commit $r 'base')
    return $r
}

# Case A: own modified tracked file is restored to HEAD; own new file is removed; a foreign dirty file and a foreign untracked file stay
$a = New-Repo 'a'
Put $a 'tracked.txt' 'MY UPLOAD'
Put $a 'sub/new.txt' 'MY NEW'
Put $a 'other.txt' 'SOMEONE ELSE EDIT'
Put $a 'foreign-untracked.txt' 'theirs'
$r = Invoke-ReclaimUploads -RunGit (Runner $a) -Entries @((Entry 'tracked.txt' 'MY UPLOAD'), (Entry 'sub/new.txt' 'MY NEW'))
if (-not $r.Ok) { $fail += "A: should be Ok, foreign=$($r.Foreign | ForEach-Object { $_.Path })" }
if ((Read-File $a 'tracked.txt') -ne 'head content') { $fail += "A: tracked.txt not restored to HEAD" }
if (Test-Path -LiteralPath (Join-Path $a 'sub/new.txt')) { $fail += "A: sub/new.txt not removed" }
if ((Read-File $a 'other.txt') -ne 'SOMEONE ELSE EDIT') { $fail += "A: foreign tracked edit was touched" }
if ((Read-File $a 'foreign-untracked.txt') -ne 'theirs') { $fail += "A: foreign untracked file was touched" }
if (@($r.Reclaimed).Count -ne 2) { $fail += "A: expected 2 reclaimed, got $(@($r.Reclaimed).Count)" }
$st = (G $a @('status', '--porcelain', '--untracked-files=all')).Out
if ($st -match 'tracked\.txt' -and $st -notmatch 'other\.txt') { $fail += "A: tracked.txt still dirty" }
if ($st -match 'sub/new\.txt') { $fail += "A: sub/new.txt still listed" }

# Case B: staged own upload (git add) of a new file and of a modified file are both reclaimed, index cleaned
$b = New-Repo 'b'
Put $b 'tracked.txt' 'MY UPLOAD'; Put $b 'added.txt' 'MY ADDED'
[void](G $b @('add', 'tracked.txt', 'added.txt'))
$r = Invoke-ReclaimUploads -RunGit (Runner $b) -Entries @((Entry 'tracked.txt' 'MY UPLOAD'), (Entry 'added.txt' 'MY ADDED'))
if (-not $r.Ok) { $fail += "B: should be Ok" }
if ((G $b @('status', '--porcelain', '--untracked-files=all')).Out.Trim()) { $fail += "B: tree not clean after reclaim: $((G $b @('status','--porcelain','--untracked-files=all')).Out)" }
if (Test-Path -LiteralPath (Join-Path $b 'added.txt')) { $fail += "B: added.txt still on disk" }

# Case C: one path differs from the caller's upload -> BLOCK the whole batch, nothing changes (even the matching path)
$c = New-Repo 'c'
Put $c 'tracked.txt' 'MY UPLOAD'; Put $c 'other.txt' 'NOT WHAT I UPLOADED'
$snapC = Snap $c
$r = Invoke-ReclaimUploads -RunGit (Runner $c) -Entries @((Entry 'tracked.txt' 'MY UPLOAD'), (Entry 'other.txt' 'MY OTHER UPLOAD'))
if ($r.Ok) { $fail += "C: a differing path must not be Ok" }
if (@($r.Foreign | ForEach-Object { $_.Path }) -notcontains 'other.txt') { $fail += "C: other.txt not listed as foreign" }
if ((Snap $c) -ne $snapC) { $fail += "C: repository changed although the batch was refused" }
if ((Read-File $c 'tracked.txt') -ne 'MY UPLOAD') { $fail += "C: matching path was touched in a refused batch" }

# Case D: everything already clean -> Ok, AlreadyClean, nothing reclaimed, no writes
$d = New-Repo 'd'
$snapD = Snap $d
$r = Invoke-ReclaimUploads -RunGit (Runner $d) -Entries @((Entry 'tracked.txt' 'whatever'), (Entry 'sub/deep.txt' 'x'))
if (-not $r.Ok -or -not $r.AlreadyClean -or @($r.Reclaimed).Count -ne 0) { $fail += "D: clean tree should be Ok/AlreadyClean with nothing reclaimed" }
if ((Snap $d) -ne $snapD) { $fail += "D: clean tree was modified" }

# Case E: mixed clean + own residue -> only the residue is reclaimed
$e = New-Repo 'e'
Put $e 'tracked.txt' 'MY UPLOAD'
$r = Invoke-ReclaimUploads -RunGit (Runner $e) -Entries @((Entry 'tracked.txt' 'MY UPLOAD'), (Entry 'sub/deep.txt' 'unused'))
if (-not $r.Ok -or $r.AlreadyClean) { $fail += "E: mixed batch should be Ok and not AlreadyClean" }
if (@($r.Reclaimed).Count -ne 1 -or @($r.Clean).Count -ne 1) { $fail += "E: expected 1 reclaimed + 1 clean, got $(@($r.Reclaimed).Count)+$(@($r.Clean).Count)" }

# Case F: diverged main tree (ahead and behind an upstream) - HEAD, branches and the upstream ref stay identical
$f = New-Repo 'f'
$base = (G $f @('rev-parse', 'HEAD')).Out.Trim()
[void](G $f @('checkout', '-q', '-b', 'up')); Put $f 'up.txt' 'u'; [void](Commit $f 'u1')
[void](G $f @('checkout', '-q', 'master')); Put $f 'peer.txt' 'p'; [void](Commit $f 'peer1')
Put $f 'tracked.txt' 'MY UPLOAD'; Put $f 'sub/new2.txt' 'N2'
$refsBefore = (G $f @('for-each-ref', '--format=%(refname) %(objectname)')).Out
$headBefore = (G $f @('rev-parse', 'HEAD')).Out
$r = Invoke-ReclaimUploads -RunGit (Runner $f) -Entries @((Entry 'tracked.txt' 'MY UPLOAD'), (Entry 'sub/new2.txt' 'N2'))
if (-not $r.Ok) { $fail += "F: diverged tree should still reclaim" }
if ((G $f @('for-each-ref', '--format=%(refname) %(objectname)')).Out -ne $refsBefore) { $fail += "F: refs changed" }
if ((G $f @('rev-parse', 'HEAD')).Out -ne $headBefore) { $fail += "F: HEAD moved" }
if ((G $f @('status', '--porcelain', '--untracked-files=all')).Out.Trim()) { $fail += "F: tree not clean" }

# Case G: illegal paths are refused without touching anything
$g = New-Repo 'g'
Put $g 'tracked.txt' 'MY UPLOAD'
$snapG = Snap $g
foreach ($bad in '../escape.txt', '-rf', '/abs.txt') {
    $r = Invoke-ReclaimUploads -RunGit (Runner $g) -Entries @((Entry 'tracked.txt' 'MY UPLOAD'), (Entry $bad 'x'))
    if ($r.Ok) { $fail += "G: illegal path '$bad' must be refused" }
}
if ((Snap $g) -ne $snapG) { $fail += "G: repo changed by a refused batch" }

Remove-Item -Recurse -Force -LiteralPath $tmp -ErrorAction SilentlyContinue
if ($fail.Count) { $fail | ForEach-Object { Write-Host "FAIL: $_" }; exit 1 }
Write-Host 'PASS: reclaim-uploads reclaims only the caller own uploads'
exit 0
