# sidecar-free-upload.tests.ps1
# Live (disposable /tmp bare + work + peer repos on the NAS): the upload guard judges a whole-file upload by -BaseCommit
# against the upstream (SPEC section 4) and does not use the .basehash sidecar when -BaseCommit is given.
# No case passes the force switch. The five whole-file upload paths: write, write-commit, push-files, sync-upload-ahead,
# sync-upload-ahead -TempWorktree.
#   S1  no sidecar, file exists upstream, base = upstream tip           allowed, content uploaded
#   S2  stale sidecar (hash differs from the remote content)             allowed, content uploaded
#   S3  new remote path (upstream has no such file), leftover sidecar    allowed, content uploaded
#   M1  push-files, 12 existing files, no sidecars, one base             all uploaded in one call
#   M2  sync-upload-ahead, 12 existing files, no sidecars, one base      all uploaded in one call
#   R   upstream changed the file after the base, a sidecar that matches the NAS main-tree copy is present
#                                                                         refused with upload-guard and the upstream line, bare unchanged
# Mode: Live
# SPEC-8.6  S1-S3, M1-M2, R: upload guard judged by -BaseCommit against the upstream (SPEC section 4), not by .basehash
# ASCII only. Last line PASS on success. Exit: 0 pass, 1 fail
$ErrorActionPreference = 'Stop'
$scriptPath = Join-Path (Split-Path -Parent $PSScriptRoot) 'synology-git-backend.ps1'
if ($env:SGB_SF_SCRIPT) { $scriptPath = $env:SGB_SF_SCRIPT }
$RemoteHost = 'rumi725p.synology.me'; $Port = 23231; $SshUser = 'root'
$SshKey = Join-Path $env:USERPROFILE '.ssh\id_ed25519'
$ts = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
$testRoot = "/tmp/sgb-sf-$ts"; $localDir = Join-Path $env:TEMP "sgb-sf-$ts"
New-Item -ItemType Directory -Path $localDir -ErrorAction SilentlyContinue | Out-Null
$msg = Join-Path $localDir 'msg.txt'
[IO.File]::WriteAllText($msg, "test: sidecar-free upload`n`nCo-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>", [Text.UTF8Encoding]::new($false))
$audit = Join-Path $localDir 'audit.log'
$bare = "$testRoot/bare.git"; $work = "$testRoot/work"; $peer = "$testRoot/peer"
$failures = @()
$acts = @('write', 'write-commit', 'push-files', 'sync-upload-ahead', 'sync-temp')
function Invoke-NasSsh([string]$Cmd) {
    $p = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    try { $o = & ssh -o LogLevel=ERROR -o StrictHostKeyChecking=accept-new -p $Port -i $SshKey "$SshUser@$RemoteHost" $Cmd 2>&1 } finally { $ErrorActionPreference = $p }
    return (($o | ForEach-Object { "$_" }) -join "`n").Trim()
}
function Invoke-Backend([string[]]$Extra) {
    $p = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    try {
        $o = & powershell -NoProfile -ExecutionPolicy Bypass -File $scriptPath -RemoteHost $RemoteHost -Port $Port -SshUser $SshUser -SshKey $SshKey -RemoteRoot $work -AuditLogPath $audit @Extra 2>&1
        $code = $LASTEXITCODE
    } finally { $ErrorActionPreference = $p }
    return [pscustomobject]@{ Code = $code; Out = (($o | ForEach-Object { "$_" }) -join "`n") }
}
function Get-BareTip { Invoke-NasSsh "git --git-dir='$bare' rev-parse master" }
function Get-BareFile([string]$path) { Invoke-NasSsh "git --git-dir='$bare' show master:'$path' 2>&1" }
function Write-Local([string]$name, [string]$text) { $f = Join-Path $localDir $name; [IO.File]::WriteAllText($f, $text, [Text.UTF8Encoding]::new($false)); return $f }
function New-Map($items) { Write-Local ("map-" + [guid]::NewGuid().ToString('N') + '.json') (ConvertTo-Json -InputObject @($items) -Compress) }
function Sync-Work { Invoke-NasSsh "cd '$work' && git checkout -q -- . && git clean -fdq && git pull -q --ff-only origin master" | Out-Null }
function Get-Sha256([string]$text) { $b = [Text.UTF8Encoding]::new($false).GetBytes($text); (([Security.Cryptography.SHA256]::Create()).ComputeHash($b) | ForEach-Object { $_.ToString('x2') }) -join '' }
# One upload of a single file through the given action; no force switch.
function Invoke-Upload([string]$act, [string]$local, [string]$remote, [string]$base) {
    switch ($act) {
        'write'             { return (Invoke-Backend @('-Action', 'write', '-RemotePath', $remote, '-LocalFile', $local, '-BaseCommit', $base)) }
        'write-commit'      { return (Invoke-Backend @('-Action', 'write-commit', '-RemotePath', $remote, '-LocalFile', $local, '-MessageFile', $msg, '-BaseCommit', $base)) }
        'push-files'        { return (Invoke-Backend @('-Action', 'push-files', '-FileMapFile', (New-Map @(@{ local = $local; remote = $remote })), '-Message', 'test: sidecar-free upload', '-BaseCommit', $base)) }
        'sync-upload-ahead' { return (Invoke-Backend @('-Action', 'sync-upload-ahead', '-FileMapFile', (New-Map @(@{ local = $local; remote = $remote })), '-MessageFile', $msg, '-BaseCommit', $base)) }
        'sync-temp'         { return (Invoke-Backend @('-Action', 'sync-upload-ahead', '-TempWorktree', '-FileMapFile', (New-Map @(@{ local = $local; remote = $remote })), '-MessageFile', $msg, '-BaseCommit', $base)) }
    }
}
# Where the uploaded bytes must show: write only reaches the NAS main tree, the other actions reach the bare.
function Get-Uploaded([string]$act, [string]$remote) {
    if ($act -eq 'write') { return (Invoke-NasSsh "cat '$work/$remote'") }
    return (Get-BareFile $remote)
}

try {
    $seedFiles = @('other.txt')
    foreach ($a in $acts) { foreach ($k in @('s1', 's2', 'r')) { $seedFiles += "docs/$k-$a.md" } }
    1..12 | ForEach-Object { $seedFiles += "batch/m1-$_.md"; $seedFiles += "batch/m2-$_.md" }
    $mkFiles = ($seedFiles | ForEach-Object { $d = ($_ -replace '/[^/]+$', ''); if ($d -ne $_) { "mkdir -p '$d' && " } else { '' } } | Select-Object -Unique) -join ''
    $writeFiles = ($seedFiles | ForEach-Object { "printf v1 > '$_'" }) -join ' && '
    $mk = "mkdir -p '$bare' '$work' '$peer' && cd '$bare' && git init --bare -q && cd '$work' && git clone -q '$bare' . 2>/dev/null; " +
        "git config user.email t@t.co && git config user.name t && git checkout -q -B master && $mkFiles $writeFiles && " +
        "git add -A && git commit -q -m seed && git push -q -u origin master && " +
        "cd '$peer' && git clone -q '$bare' . 2>/dev/null; git config user.email t@t.co && git config user.name t"
    Invoke-NasSsh $mk | Out-Null
    $seed = Invoke-NasSsh "cd '$work' && git rev-parse HEAD"
    if ($seed -notmatch '^[0-9a-f]{40}$' -or (Get-BareTip) -ne $seed) { throw "fixture setup failed: seed=[$seed] tip=[$(Get-BareTip)]" }

    # S1 / S2 / S3 for every upload path
    foreach ($a in $acts) {
        $tip = Get-BareTip
        # S1: no sidecar
        $f = Write-Local "s1-$a.md" "s1 mine $a"
        $r = Invoke-Upload $a $f "docs/s1-$a.md" $tip
        if ($r.Code -ne 0) { $failures += "S1 $a without sidecar must be allowed (exit $($r.Code)): $($r.Out)" }
        elseif ((Get-Uploaded $a "docs/s1-$a.md") -ne "s1 mine $a") { $failures += "S1 $a upload content missing" }
        Sync-Work
        $tip = Get-BareTip
        # S2: stale sidecar
        $f = Write-Local "s2-$a.md" "s2 mine $a"
        [IO.File]::WriteAllText("$f.basehash", ('a' * 64), [Text.Encoding]::ASCII)
        $r = Invoke-Upload $a $f "docs/s2-$a.md" $tip
        if ($r.Code -ne 0) { $failures += "S2 $a with a stale sidecar must be allowed (exit $($r.Code)): $($r.Out)" }
        elseif ((Get-Uploaded $a "docs/s2-$a.md") -ne "s2 mine $a") { $failures += "S2 $a upload content missing" }
        Sync-Work
        $tip = Get-BareTip
        # S3: new remote path, leftover sidecar
        $f = Write-Local "s3-$a.md" "s3 mine $a"
        [IO.File]::WriteAllText("$f.basehash", (Get-Sha256 'old content of a file that is gone'), [Text.Encoding]::ASCII)
        $r = Invoke-Upload $a $f "docs/s3-$a.md" $tip
        if ($r.Code -ne 0) { $failures += "S3 $a new remote path with a leftover sidecar must be allowed (exit $($r.Code)): $($r.Out)" }
        elseif ((Get-Uploaded $a "docs/s3-$a.md") -ne "s3 mine $a") { $failures += "S3 $a upload content missing" }
        Sync-Work
    }

    # M1: push-files with 12 existing files, no sidecars
    $tip = Get-BareTip
    $items = @(); 1..12 | ForEach-Object { $items += @{ local = (Write-Local "m1-$_.md" "m1 mine $_"); remote = "batch/m1-$_.md" } }
    $r = Invoke-Backend @('-Action', 'push-files', '-FileMapFile', (New-Map $items), '-Message', 'test: sidecar-free upload', '-BaseCommit', $tip)
    if ($r.Code -ne 0) { $failures += "M1 push-files with 12 files and no sidecars must be allowed (exit $($r.Code)): $($r.Out)" }
    else { 1..12 | ForEach-Object { if ((Get-BareFile "batch/m1-$_.md") -ne "m1 mine $_") { $failures += "M1 batch/m1-$_.md not uploaded" } } }
    Sync-Work

    # M2: sync-upload-ahead with 12 existing files, no sidecars
    $tip = Get-BareTip
    $items = @(); 1..12 | ForEach-Object { $items += @{ local = (Write-Local "m2-$_.md" "m2 mine $_"); remote = "batch/m2-$_.md" } }
    $r = Invoke-Backend @('-Action', 'sync-upload-ahead', '-FileMapFile', (New-Map $items), '-MessageFile', $msg, '-BaseCommit', $tip)
    if ($r.Code -ne 0) { $failures += "M2 sync-upload-ahead with 12 files and no sidecars must be allowed (exit $($r.Code)): $($r.Out)" }
    else { 1..12 | ForEach-Object { if ((Get-BareFile "batch/m2-$_.md") -ne "m2 mine $_") { $failures += "M2 batch/m2-$_.md not uploaded" } } }
    Sync-Work

    # R: the peer changes docs/r-<act>.md after the base; the local sidecar matches the (not yet updated) NAS main-tree copy
    $base = Get-BareTip
    $peerEdit = ($acts | ForEach-Object { "printf peer-v2 > 'docs/r-$_.md'" }) -join ' && '
    Invoke-NasSsh "cd '$peer' && git pull -q --ff-only origin master && $peerEdit && git add -A && git commit -q -m peer-v2 && git push -q origin master" | Out-Null
    $tipAfter = Get-BareTip
    if ($tipAfter -eq $base) { throw 'fixture: the peer commit did not move the upstream' }
    foreach ($a in $acts) {
        $f = Write-Local "r-$a.md" "r mine $a"
        [IO.File]::WriteAllText("$f.basehash", (Get-Sha256 'v1'), [Text.Encoding]::ASCII)
        $r = Invoke-Upload $a $f "docs/r-$a.md" $base
        if ($r.Code -eq 0) { $failures += "R $a must be refused when upstream changed the file after the base: $($r.Out)" }
        elseif ($r.Out -notmatch 'upload-guard') { $failures += "R $a refusal must say upload-guard: $($r.Out)" }
        elseif ($r.Out -notmatch 'peer-v2') { $failures += "R $a refusal must show the upstream changed line (peer-v2): $($r.Out)" }
        if ((Get-BareTip) -ne $tipAfter) { $failures += "R $a upstream tip moved" }
        if ((Get-BareFile "docs/r-$a.md") -ne 'peer-v2') { $failures += "R $a upstream content changed" }
    }
} finally {
    Invoke-NasSsh "cd '$work' && git worktree prune; rm -rf '$testRoot' /tmp/sgb-wt-*$ts" | Out-Null
    Remove-Item -Recurse -ErrorAction SilentlyContinue $localDir
}
if ($failures.Count -gt 0) { $failures | ForEach-Object { Write-Host "FAIL $_" }; exit 1 }
Write-Host 'PASS'; exit 0
