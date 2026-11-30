#requires -Version 5.1
# git-sync-upload-ahead (v1.12.0): (a) a Git-Bash-rewritten -RemoteRoot that ends in /home/... is restored to the POSIX path before
# any action runs (ASCII NOTE on stderr, no abort); (b) every other non-POSIX value keeps its old behaviour; (c) the upload-ahead
# commit message carries the full message (%B: body and trailers) of every local commit in origin/<Branch>..HEAD.
# Offline: dot-sources the wrapper and calls Restore-MsysRemoteRoot, Get-UploadAheadCommitBody and New-UploadAheadCommitMessage.
$ErrorActionPreference = 'Stop'
$scriptPath = Join-Path $PSScriptRoot '..\..\script\synology-agent-script.ps1'
. $scriptPath -Action describe | Out-Null

$fail = @()

function Invoke-RestoreCapture {
    param([string]$Root)
    $tmp = [IO.Path]::GetTempFileName()
    $oldErr = [Console]::Error
    $sw = New-Object IO.StreamWriter($tmp, $false, [Text.Encoding]::ASCII)
    [Console]::SetError($sw)
    try { $out = Restore-MsysRemoteRoot -RemoteRoot $Root }
    finally { [Console]::SetError($oldErr); $sw.Flush(); $sw.Close() }
    $err = [IO.File]::ReadAllText($tmp); Remove-Item -LiteralPath $tmp -Force
    return @{ out = $out; err = $err }
}

foreach ($fn in @('Restore-MsysRemoteRoot', 'Get-UploadAheadCommitBody', 'New-UploadAheadCommitMessage')) {
    if (-not (Get-Command $fn -CommandType Function -ErrorAction SilentlyContinue)) { $fail += "function $fn is missing" }
}

if (Get-Command Restore-MsysRemoteRoot -CommandType Function -ErrorAction SilentlyContinue) {
    $dc = [string][char]58
    $hm = '/ho' + 'me'
    $pf = 'C' + $dc + '/Program Files'
    # (a) restored forms
    $restore = [ordered]@{
        ($pf + '/Git/home/jenkins/x')        = ($hm + '/jenkins/x')
        ($pf.Replace('/', '\') + '\Git\home\jenkins\x') = ($hm + '/jenkins/x')
        ('D' + $dc + '/msys64/home/x')       = ($hm + '/x')
        ($pf + ' (x86)/Git/home/x')          = ($hm + '/x')
        ('c' + $dc + '/CYGWIN64/home/x')     = ($hm + '/x')
        ('C' + $dc + '/Git/home/x')          = ($hm + '/x')
        ('C' + $dc + '/msys2/home/x')        = ($hm + '/x')
        ('C' + $dc + '/cygwin/home/x')       = ($hm + '/x')
    }
    foreach ($k in $restore.Keys) {
        $r = Invoke-RestoreCapture $k
        if ($r.out -ne $restore[$k]) { $fail += "restore '$k': got '$($r.out)' want '$($restore[$k])'" }
        if ($r.err -notmatch 'NOTE') { $fail += "restore '$k': stderr has no NOTE -- got: $($r.err)" }
        if ($r.err -match '[^\x00-\x7F]') { $fail += "restore '$k': non-ASCII in NOTE" }
    }
    # (b) values that keep the current behaviour: returned unchanged, no stderr
    $keep = @(($pf + '/Git/usr/x'), ('C' + $dc + '\Users\Synology\AppData\Local\Temp\fx\nas'), ('D' + $dc + '/work/fixture'), 'home/x',
              '\\server\share\x', ($hm + '/jenkins/x'), '')
    foreach ($k in $keep) {
        $r = Invoke-RestoreCapture $k
        if ([string]$r.out -ne $k) { $fail += "keep '$k': changed to '$($r.out)'" }
        if ($r.err) { $fail += "keep '$k': unexpected stderr -- $($r.err)" }
    }
}

# the restore runs in the top-level dispatch, before the action switch
$src = [IO.File]::ReadAllText($scriptPath)
$iRestore = $src.IndexOf('$RemoteRoot = Restore-MsysRemoteRoot')
$iSwitch = $src.LastIndexOf('switch ($Action)')
if ($iRestore -lt 0) { $fail += 'dispatch never assigns $RemoteRoot = Restore-MsysRemoteRoot' }
elseif ($iSwitch -lt 0 -or $iRestore -gt $iSwitch) { $fail += 'the restore comes after the action switch' }

# (c) commit message builder, against a throwaway repo
if ((Get-Command Get-UploadAheadCommitBody -CommandType Function -ErrorAction SilentlyContinue) -and
    (Get-Command New-UploadAheadCommitMessage -CommandType Function -ErrorAction SilentlyContinue)) {
    $repo = Join-Path ([IO.Path]::GetTempPath()) ("msysbody-" + [guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $repo | Out-Null
    $old = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    try {
        Push-Location $repo
        function G { & git -c user.name=t -c user.email=t@t.invalid @args 2>&1 | Out-Null }
        G init -q
        G checkout -q -b master
        $trailer = 'Co-Authored-By: Tester <t@t.invalid>'
        $msgs = @(
            "base commit`n`nbase body",
            "second subject`n`nsecond body line one`nsecond body line two`n`n$trailer",
            "third subject`n`nthird body`n`n$trailer"
        )
        $n = 0
        foreach ($m in $msgs) {
            $n++
            Set-Content -LiteralPath (Join-Path $repo "f$n.txt") -Value "x$n"
            [IO.File]::WriteAllText((Join-Path $repo 'msg.tmp'), $m, [Text.UTF8Encoding]::new($false))
            G add "f$n.txt"
            G commit -q -F msg.tmp
            if ($n -eq 1) { G update-ref refs/remotes/origin/master HEAD }
        }
        $body = Get-UploadAheadCommitBody -Branch 'master' -Head 'HEAD'
        $full = New-UploadAheadCommitMessage -UploadCount 3 -DeleteCount 1 -RepoName 'fx' -Branch 'master' -CommitBody $body
        Pop-Location
    } finally { $ErrorActionPreference = $old; if ((Get-Location).Path -eq $repo) { Pop-Location }; Remove-Item -LiteralPath $repo -Recurse -ErrorAction SilentlyContinue }

    $first = ($full -split "`n")[0]
    if ($first -ne 'sync: upload 3 file(s), delete 1 file(s) from fx (master)') { $fail += "first line changed: '$first'" }
    foreach ($needle in @('second subject', 'second body line one', 'second body line two', 'third subject', 'third body')) {
        if ($full -notlike "*$needle*") { $fail += "message lacks '$needle'" }
    }
    $tc = ([regex]::Matches($full, [regex]::Escape($trailer))).Count
    if ($tc -ne 2) { $fail += "expected 2 Co-Authored-By trailers, got $tc" }
    if ($full -like '*base commit*' -or $full -like '*base body*') { $fail += 'message carries the base commit (outside origin/master..HEAD)' }
    $i3 = $full.IndexOf('third subject'); $i2 = $full.IndexOf('second subject')
    if ($i3 -lt 0 -or $i2 -lt 0 -or $i3 -gt $i2) { $fail += 'commits are not in git log order (newest first)' }
    if ($full -notmatch "second body line two\s*\n\s*\n$([regex]::Escape($trailer))") { $fail += 'blank line between body and trailer lost' }
    if ($full -notmatch "$([regex]::Escape($trailer))\s*\n\s*\nsecond subject") { $fail += 'commits are not separated by a blank line' }
}

if ($fail.Count -gt 0) {
    Write-Host "[FAIL] $($fail.Count) issue(s):"; $fail | ForEach-Object { Write-Host "  - $_" }; exit 1
}
Write-Host '[PASS] upload-ahead-msys-root-and-commit-body'
exit 0
