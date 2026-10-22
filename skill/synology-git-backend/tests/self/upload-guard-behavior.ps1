#requires -Version 5.1
# Upload guard behavior (v2.22.0): an upload of a whole file must be based on the upstream copy. The caller declares the
# commit it edited from (-BaseCommit); if upstream changed the file since then and the upload is not upstream's own
# content, the upload is refused with the changed lines. Pure function against temp repos with a local bare upstream.
$ErrorActionPreference = 'Stop'
$assetRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$helper = Join-Path $assetRoot 'upstream-baseline.ps1'
if (-not (Test-Path -LiteralPath $helper)) { Write-Host "FAIL: upstream-baseline.ps1 missing"; exit 1 }
. $helper
if (-not (Get-Command Test-UploadBaseCurrent -ErrorAction SilentlyContinue)) { Write-Host 'FAIL: Test-UploadBaseCurrent is not defined in upstream-baseline.ps1'; exit 1 }
$fail = @()
$tmp = Join-Path ([IO.Path]::GetTempPath()) ('ug-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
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
function Put([string]$repo, [string]$rel, [string]$t) { [IO.File]::WriteAllText((Join-Path $repo $rel), $t, $utf8) }
function Sha([string]$repo, [string]$rev) { return (G $repo @('rev-parse', $rev)).Out.Trim() }
function Blob([string]$t) { return (Get-GitBlobSha -Bytes $utf8.GetBytes($t)) }

$up = Join-Path $tmp 'upstream.git'; $w = Join-Path $tmp 'work'
New-Item -ItemType Directory -Force -Path $up, $w | Out-Null
[void](G $up @('init', '-q', '--bare')); [void](G $w @('init', '-q')); [void](G $w @('remote', 'add', 'origin', $up))
Put $w 'f.txt' "line1`nline2`n"
Put $w 'g.txt' "g`n"
[void](G $w @('add', '-A')); [void](G $w @('commit', '-q', '-m', 'c1'))
$c1 = Sha $w 'HEAD'
# a peer publishes a change to f.txt only
Put $w 'f.txt' "line1`nline2 PEER EDIT`n"
[void](G $w @('add', '-A')); [void](G $w @('commit', '-q', '-m', 'c2 peer edit f'))
$c2 = Sha $w 'HEAD'
[void](G $w @('push', '-q', 'origin', 'master'))
$run = Runner $w

# 0. the blob helper equals git's own blob hash
$t = "hello`n"; Put $w 'h.txt' $t
$gitSha = (G $w @('hash-object', '--no-filters', 'h.txt')).Out.Trim()
if ((Blob $t) -ne $gitSha) { $fail += "Get-GitBlobSha differs from git hash-object: $(Blob $t) vs $gitSha" }

function Chk([string]$base, [string]$path, [string]$content) {
    return (Test-UploadBaseCurrent -RunGit $run -UpstreamRef $c2 -BaseCommit $base -Path $path -UploadBlob (Blob $content))
}
# 1. stale base, upstream changed the file, upload is the old content -> refused, message shows the changed line
$r = Chk $c1 'f.txt' "line1`nline2`nmy own edit`n"
if ($r.Ok) { $fail += 'stale base overwrite was allowed' }
elseif ($r.Message -notmatch 'upload-guard' -or $r.Message -notmatch 'PEER EDIT') { $fail += "refusal text lacks upload-guard or the changed line: $($r.Message)" }
# 2. base equals upstream tip -> allowed
$r = Chk $c2 'f.txt' "line1`nline2 PEER EDIT`nmine`n"
if (-not $r.Ok) { $fail += "base == upstream tip refused: $($r.Message)" }
# 3. old base but upstream did not change this file -> allowed
$r = Chk $c1 'g.txt' "g changed by me`n"
if (-not $r.Ok) { $fail += "old base, file unchanged upstream, refused: $($r.Message)" }
# 4. upload equals upstream content -> allowed whatever the base
$r = Chk $c1 'f.txt' "line1`nline2 PEER EDIT`n"
if (-not $r.Ok) { $fail += "upload equal to upstream refused: $($r.Message)" }
# 5. new file (absent upstream), no base -> allowed
$r = Chk '' 'new.txt' "new`n"
if (-not $r.Ok) { $fail += "new file without base refused: $($r.Message)" }
# 6. file exists upstream, no base -> refused (fail closed)
$r = Chk '' 'f.txt' "anything`n"
if ($r.Ok) { $fail += 'existing file with no BaseCommit was allowed' }
elseif ($r.Message -notmatch 'BaseCommit') { $fail += "no-base refusal does not name -BaseCommit: $($r.Message)" }
# 7. unknown base commit -> refused
$r = Chk ('b' * 40) 'f.txt' "x`n"
if ($r.Ok) { $fail += 'unknown BaseCommit was allowed' }
# 8. illegal base text -> refused, not passed to git
$r = Chk '--output=x' 'f.txt' "x`n"
if ($r.Ok) { $fail += 'illegal BaseCommit characters were allowed' }
# 9. file absent at base but present upstream (someone added it since) -> refused
Put $w 'late.txt' "late`n"; [void](G $w @('add', '-A')); [void](G $w @('commit', '-q', '-m', 'c3 adds late')); [void](G $w @('push', '-q', 'origin', 'master'))
$c3 = Sha $w 'HEAD'
$r = Test-UploadBaseCurrent -RunGit $run -UpstreamRef $c3 -BaseCommit $c1 -Path 'late.txt' -UploadBlob (Blob "mine`n")
if ($r.Ok) { $fail += 'file added upstream after the base was overwritten' }

Remove-Item -Recurse -Force -LiteralPath $tmp -ErrorAction SilentlyContinue
if ($fail.Count) { Write-Host ('FAIL: ' + ($fail -join '; ')); exit 1 }
Write-Host 'PASS'
exit 0
