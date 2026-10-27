# read-ref.tests.ps1
# Live (disposable /tmp bare + work + peer repos on the NAS): read -Ref (v2.20.0).
# Situation under test: the NAS main tree lags upstream, a peer's uncommitted tracked change makes merge-ff refuse,
# and sync-upload-ahead -TempWorktree compares baselines against origin. read -Ref <ref> must give the origin content
# and a baseline on the same footing, without touching the main tree.
#   RR1  precondition: merge-ff origin/master is refused (dirty peer file), main tree lags origin
#   RR2  control: plain read + sync-upload-ahead -TempWorktree is refused, message names read -Ref
#   RR3  read -Ref origin/master gives origin bytes + sha256 baseline; main tree HEAD and status unchanged
#   RR4  modified file from RR3 is written by sync-upload-ahead -TempWorktree; origin holds it; main tree unchanged
#   RR5  fail closed: unknown ref, illegal characters, path missing in ref, no -LocalFile -> non-zero, no .basehash
# Mode: Live
# SPEC-8.6  RR1, RR2: stale baseline / concurrent peer change (merge-ff refused, baseline against a lagging main tree refused)
# SPEC-8.1  RR3, RR4: scoped read and scoped write with the main tree HEAD and dirty files left untouched
# ASCII only. Exit: 0 pass, 1 fail
$ErrorActionPreference = 'Stop'
$sgbAuditLog = Join-Path ([IO.Path]::GetTempPath()) "sgb-live-audit-$PID.log"   # b12: audit logs never go into the asset directory
$scriptPath = Join-Path (Split-Path -Parent $PSScriptRoot) 'synology-git-backend.ps1'
$RemoteHost = 'rumi725p.synology.me'; $Port = 23231; $SshUser = 'root'
$SshKey = Join-Path $env:USERPROFILE '.ssh\id_ed25519'
$ts = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
$testRoot = "/tmp/sgb-rr-$ts"; $localDir = Join-Path $env:TEMP "sgb-rr-$ts"
New-Item -ItemType Directory -Path $localDir -ErrorAction SilentlyContinue | Out-Null
$msg = Join-Path $localDir 'msg.txt'
[IO.File]::WriteAllText($msg, "test: read ref`n`nCo-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>", [Text.UTF8Encoding]::new($false))
$bare = "$testRoot/bare.git"; $work = "$testRoot/work"; $peer = "$testRoot/peer"
$failures = @()
function Invoke-NasSsh([string]$Cmd) {
    $p = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    try { $o = & ssh -o LogLevel=ERROR -o StrictHostKeyChecking=accept-new -p $Port -i $SshKey "$SshUser@$RemoteHost" $Cmd 2>&1 } finally { $ErrorActionPreference = $p }
    return (($o | ForEach-Object { "$_" }) -join "`n").Trim()
}
function Invoke-Backend([string[]]$Extra) {
    $p = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    try {
        $o = & powershell -NoProfile -ExecutionPolicy Bypass -File $scriptPath -RemoteHost $RemoteHost -Port $Port -SshUser $SshUser -SshKey $SshKey -RemoteRoot $work -AuditLogPath $sgbAuditLog @Extra 2>&1
        $code = $LASTEXITCODE
    } finally { $ErrorActionPreference = $p }
    return [pscustomobject]@{ Code = $code; Out = (($o | ForEach-Object { "$_" }) -join "`n") }
}
function Get-MainStatus { Invoke-NasSsh "cd '$work' && git -c core.quotepath=false status --porcelain --untracked-files=all" }
function Get-MainHead { Invoke-NasSsh "cd '$work' && git rev-parse HEAD" }
function Get-BareFile([string]$path) { Invoke-NasSsh "git --git-dir='$bare' show master:'$path' 2>&1" }
function Get-Sha([string]$f) { (Get-FileHash -Algorithm SHA256 -LiteralPath $f).Hash.ToLower() }
function Write-Local([string]$name, [string]$text) { $f = Join-Path $localDir $name; [IO.File]::WriteAllText($f, $text, [Text.UTF8Encoding]::new($false)); return $f }
function New-Map($items) { Write-Local ("map-" + [guid]::NewGuid().ToString('N') + '.json') (ConvertTo-Json -InputObject @($items) -Compress) }
function Invoke-Sua([string]$map, [string[]]$More = @()) { Invoke-Backend (@('-Action', 'sync-upload-ahead', '-TempWorktree', '-FileMapFile', $map, '-MessageFile', $msg) + $More) }

try {
    $mk = "mkdir -p '$bare' '$work' '$peer' && cd '$bare' && git init --bare -q && cd '$work' && git clone -q '$bare' . 2>/dev/null; " +
        "git config user.email t@t.co && git config user.name t && git checkout -q -B master && mkdir -p docs && " +
        "printf v1 > docs/a.md && echo base > other.txt && git add -A && git commit -q -m seed && git push -q -u origin master && " +
        "cd '$peer' && git clone -q '$bare' . 2>/dev/null; git config user.email t@t.co && git config user.name t && " +
        "printf v2 > docs/a.md && git add -A && git commit -q -m peer-v2 && git push -q origin master && " +
        "cd '$work' && echo peer-dirt >> other.txt"
    Invoke-NasSsh $mk | Out-Null
    $head0 = Get-MainHead; $status0 = Get-MainStatus

    # RR1 precondition
    $r = Invoke-Backend @('-Action', 'merge-ff', '-BranchName', 'origin/master')
    if ($r.Code -eq 0) { $failures += 'RR1 precondition: merge-ff must be refused by the peer dirty file' }
    if ((Get-MainHead) -ne $head0) { $failures += 'RR1 merge-ff moved HEAD' }

    # RR2 control: plain read is the stale main-tree copy; the write is refused and names read -Ref
    $lf = Join-Path $localDir 'plain.md'
    $r = Invoke-Backend @('-Action', 'read', '-RemotePath', 'docs/a.md', '-LocalFile', $lf)
    if ($r.Code -ne 0 -or [IO.File]::ReadAllText($lf) -ne 'v1') { $failures += "RR2 plain read must return the stale v1: $($r.Out)" }
    [IO.File]::WriteAllText($lf, 'v3', [Text.UTF8Encoding]::new($false))
    $r = Invoke-Sua (New-Map @(@{ local = $lf; remote = 'docs/a.md' }))
    if ($r.Code -eq 0) { $failures += 'RR2 control: stale baseline write must be refused' }
    if ($r.Out -notmatch 'read -Ref') { $failures += "RR2 refusal must name 'read -Ref': $($r.Out)" }
    if ((Get-BareFile 'docs/a.md') -ne 'v2') { $failures += 'RR2 origin must still hold v2' }

    # RR3 read -Ref origin/master
    $rf = Join-Path $localDir 'ref.md'
    [IO.File]::WriteAllText($rf, 'stale-local', [Text.UTF8Encoding]::new($false))   # LocalFile already exists: read -Ref must overwrite it like plain read
    $r = Invoke-Backend @('-Action', 'read', '-Ref', 'origin/master', '-RemotePath', 'docs/a.md', '-LocalFile', $rf)
    if ($r.Code -ne 0) { $failures += "RR3 read -Ref must succeed (code=$($r.Code)): $($r.Out)" }
    elseif ([IO.File]::ReadAllText($rf) -ne 'v2') { $failures += 'RR3 content must be the origin v2' }
    elseif (-not (Test-Path "$rf.basehash") -or ((Get-Content "$rf.basehash" -Raw).Trim() -ne (Get-Sha $rf))) { $failures += 'RR3 baseline sidecar must be the sha256 of the origin content' }
    if ((Get-MainHead) -ne $head0) { $failures += 'RR3 main tree HEAD moved' }
    if ((Get-MainStatus) -ne $status0) { $failures += 'RR3 main tree status changed' }
    # v2.22.0: read -Ref prints the commit it read, to be passed as -BaseCommit on the upload (the upload guard needs the edit base)
    $originTip = Invoke-NasSsh "git --git-dir='$bare' rev-parse master"
    $refCommit = if ($r.Out -match 'ref-commit=([0-9a-f]{40})') { $Matches[1] } else { '' }
    if ($refCommit -ne $originTip) { $failures += "RR3 read -Ref must print ref-commit=<origin tip $originTip>, got [$refCommit]: $($r.Out)" }

    # RR4 write with that baseline
    if ($r.Code -eq 0) {
        [IO.File]::WriteAllText($rf, 'v4', [Text.UTF8Encoding]::new($false))
        $r4 = Invoke-Sua (New-Map @(@{ local = $rf; remote = 'docs/a.md' })) @('-BaseCommit', $refCommit)
        if ($r4.Code -ne 0) { $failures += "RR4 write after read -Ref must succeed: $($r4.Out)" }
        if ((Get-BareFile 'docs/a.md') -ne 'v4') { $failures += 'RR4 origin must hold v4' }
        if ((Get-MainHead) -ne $head0) { $failures += 'RR4 main tree HEAD moved' }
        if ((Get-MainStatus) -ne $status0) { $failures += 'RR4 main tree status changed' }
    }

    # RR5 fail closed
    $cases = @(
        @{ n = 'unknown-ref'; a = @('-Ref', 'origin/nope', '-RemotePath', 'docs/a.md') },
        @{ n = 'bad-chars'; a = @('-Ref', 'origin/master;touch x', '-RemotePath', 'docs/a.md') },
        @{ n = 'path-missing'; a = @('-Ref', 'origin/master', '-RemotePath', 'docs/none.md') }
    )
    foreach ($c in $cases) {
        $f = Join-Path $localDir ("neg-$($c.n).md")
        $r = Invoke-Backend (@('-Action', 'read') + $c.a + @('-LocalFile', $f))
        if ($r.Code -eq 0) { $failures += "RR5 $($c.n): must fail" }
        if (Test-Path "$f.basehash") { $failures += "RR5 $($c.n): must not leave a .basehash" }
        if (Test-Path $f) { $failures += "RR5 $($c.n): must not leave a downloaded file" }
    }
    $r = Invoke-Backend @('-Action', 'read', '-Ref', 'origin/master', '-RemotePath', 'docs/a.md')
    if ($r.Code -eq 0) { $failures += 'RR5 no-localfile: read -Ref without -LocalFile must fail (a baseline is its purpose)' }
    if ((Get-MainStatus) -ne $status0 -or (Get-MainHead) -ne $head0) { $failures += 'RR5 main tree changed' }
} finally {
    Invoke-NasSsh "cd '$work' && git worktree prune; rm -rf '$testRoot' /tmp/sgb-wt-*$ts" | Out-Null
    Remove-Item -Recurse -ErrorAction SilentlyContinue $localDir
}
if ($failures.Count -gt 0) { $failures | ForEach-Object { Write-Host "[FAIL] $_" }; exit 1 }
Write-Host '[PASS] read-ref'; exit 0
