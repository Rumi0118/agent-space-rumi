# upload-guard.tests.ps1
# Live (disposable /tmp bare + work + peer repos on the NAS): the v2.22.0 upload guard.
# Situation under test: a peer published a change to docs/a.md after the caller's edit base. Every whole-file upload path
# that is given the force switch and the old base must be refused with an 'upload-guard' message that shows the upstream's
# changed lines, and the upstream must keep the peer's content. Cases that must stay allowed are checked so the guard is not
# just "refuse everything".
#   G1  write (force, old base)                        refused, bare unchanged
#   G2  write-commit (force, old base)                 refused, bare unchanged
#   G3  push-files (force, old base)                   refused, bare unchanged
#   G4  sync-upload-ahead (force, old base)            refused, bare unchanged
#   G5  sync-upload-ahead -TempWorktree (force, old base, dirty main tree)  refused, bare unchanged
#   G6  archive-plan (force) over an upstream copy of the same archive name, no base  refused, bare unchanged
#   G7  existing upstream file, force, no -BaseCommit  refused (the base cannot be guessed)
#   G8  refusal text: starts with upload-guard, names the path, shows the upstream line (v2)
#   G9  illegal / unknown -BaseCommit                  refused
#   A1  file the upstream changed nothing in since the old base  allowed (bare holds the upload)
#   A2  new file (upstream has none), no base          allowed
#   A3  base == upstream tip, force                    allowed (bare holds the upload)
#   AU  audit log: one line per call with action, force, base, upstream sha, result
# Mode: Live
# SPEC-8.6  G1-G9: stale baseline / concurrent peer change, not waived by the force switch
# SPEC-8.1  A1-A3: scoped writes that must stay allowed, other files untouched
# SPEC-8.8  AU: result and side-effect audit
# ASCII only. Exit: 0 pass, 1 fail
$ErrorActionPreference = 'Stop'
$scriptPath = Join-Path (Split-Path -Parent $PSScriptRoot) 'synology-git-backend.ps1'
# Evidence mode: SGB_UG_SCRIPT points at an older backend copy and SGB_UG_LEGACY=1 drops -BaseCommit (an old caller cannot pass it), to show the overwrite the guard prevents.
if ($env:SGB_UG_SCRIPT) { $scriptPath = $env:SGB_UG_SCRIPT }
$RemoteHost = 'rumi725p.synology.me'; $Port = 23231; $SshUser = 'root'
$SshKey = Join-Path $env:USERPROFILE '.ssh\id_ed25519'
$ts = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
$testRoot = "/tmp/sgb-ug-$ts"; $localDir = Join-Path $env:TEMP "sgb-ug-$ts"
New-Item -ItemType Directory -Path $localDir -ErrorAction SilentlyContinue | Out-Null
$msg = Join-Path $localDir 'msg.txt'
[IO.File]::WriteAllText($msg, "test: upload guard`n`nCo-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>", [Text.UTF8Encoding]::new($false))
$audit = Join-Path $localDir 'audit.log'
$bare = "$testRoot/bare.git"; $work = "$testRoot/work"; $peer = "$testRoot/peer"
$failures = @()
function Invoke-NasSsh([string]$Cmd) {
    $p = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    try { $o = & ssh -o LogLevel=ERROR -o StrictHostKeyChecking=accept-new -p $Port -i $SshKey "$SshUser@$RemoteHost" $Cmd 2>&1 } finally { $ErrorActionPreference = $p }
    return (($o | ForEach-Object { "$_" }) -join "`n").Trim()
}
function Invoke-Backend([string[]]$Extra) {
    if ($env:SGB_UG_LEGACY -eq '1') { $k = @(); for ($i = 0; $i -lt $Extra.Count; $i++) { if ($Extra[$i] -eq '-BaseCommit') { $i++ } else { $k += $Extra[$i] } }; $Extra = $k }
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
function Assert-Refused($r, [string]$tag) {
    if ($r.Code -eq 0) { $script:failures += "$tag must be refused (exit 0): $($r.Out)"; return }
    if ($r.Out -notmatch 'upload-guard') { $script:failures += "$tag refusal must say upload-guard: $($r.Out)" }
}

try {
    $mk = "mkdir -p '$bare' '$work' '$peer' && cd '$bare' && git init --bare -q && cd '$work' && git clone -q '$bare' . 2>/dev/null; " +
        "git config user.email t@t.co && git config user.name t && git checkout -q -B master && mkdir -p docs && " +
        "printf v1 > docs/a.md && echo base > other.txt && git add -A && git commit -q -m seed && git push -q -u origin master && " +
        "cd '$peer' && git clone -q '$bare' . 2>/dev/null; git config user.email t@t.co && git config user.name t && " +
        "printf v2 > docs/a.md && mkdir -p 08-archive/plans && printf peer-archive > 08-archive/plans/guard-plan-archived-$(Get-Date -Format yyyyMMdd).tar.gz && " +
        "git add -A && git commit -q -m peer-v2 && git push -q origin master"
    Invoke-NasSsh $mk | Out-Null
    $seed = Invoke-NasSsh "cd '$work' && git rev-parse HEAD"
    $tip1 = Get-BareTip
    if ($seed -notmatch '^[0-9a-f]{40}$' -or $tip1 -notmatch '^[0-9a-f]{40}$' -or $seed -eq $tip1) { throw "fixture setup failed: seed=[$seed] tip=[$tip1]" }

    # The author edited docs/a.md from the seed (v1) and now uploads v3 over the peer's v2.
    $edit = Write-Local 'a-v3.md' 'v3'
    $assertsBare = { param($tag) if ((Get-BareTip) -ne $tip1) { $script:failures += "$tag upstream tip moved" }; if ((Get-BareFile 'docs/a.md') -ne 'v2') { $script:failures += "$tag upstream docs/a.md is no longer v2" } }

    # G1 write
    $r = Invoke-Backend @('-Action', 'write', '-RemotePath', 'docs/a.md', '-LocalFile', $edit, '-Force', '-BaseCommit', $seed)
    Assert-Refused $r 'G1 write'; & $assertsBare 'G1'
    $g1 = $r

    # G2 write-commit
    $r = Invoke-Backend @('-Action', 'write-commit', '-RemotePath', 'docs/a.md', '-LocalFile', $edit, '-MessageFile', $msg, '-Force', '-BaseCommit', $seed)
    Assert-Refused $r 'G2 write-commit'; & $assertsBare 'G2'

    # G3 push-files
    $r = Invoke-Backend @('-Action', 'push-files', '-FileMapFile', (New-Map @(@{ local = $edit; remote = 'docs/a.md' })), '-MessageFile', $msg, '-Force', '-BaseCommit', $seed)
    Assert-Refused $r 'G3 push-files'; & $assertsBare 'G3'

    # G4 sync-upload-ahead
    $r = Invoke-Backend @('-Action', 'sync-upload-ahead', '-FileMapFile', (New-Map @(@{ local = $edit; remote = 'docs/a.md' })), '-MessageFile', $msg, '-Force', '-BaseCommit', $seed)
    Assert-Refused $r 'G4 sync-upload-ahead'; & $assertsBare 'G4'

    # G5 sync-upload-ahead -TempWorktree with a dirty main tree
    Invoke-NasSsh "cd '$work' && echo peer-dirt >> other.txt" | Out-Null
    $r = Invoke-Backend @('-Action', 'sync-upload-ahead', '-TempWorktree', '-FileMapFile', (New-Map @(@{ local = $edit; remote = 'docs/a.md' })), '-MessageFile', $msg, '-Force', '-BaseCommit', $seed)
    Assert-Refused $r 'G5 sync-upload-ahead -TempWorktree'; & $assertsBare 'G5'
    Invoke-NasSsh "cd '$work' && git checkout -q -- other.txt" | Out-Null

    # G6 archive-plan: same archive name already upstream, force, no base
    $planDir = Join-Path $localDir 'guard-plan'
    New-Item -ItemType Directory -Path $planDir | Out-Null
    [IO.File]::WriteAllText((Join-Path $planDir 'p.md'), 'plan', [Text.UTF8Encoding]::new($false))
    $r = Invoke-Backend @('-Action', 'archive-plan', '-LocalFile', $planDir, '-Force')
    Assert-Refused $r 'G6 archive-plan'; & $assertsBare 'G6'

    # G7 existing upstream file, force, no base
    $r = Invoke-Backend @('-Action', 'write', '-RemotePath', 'docs/a.md', '-LocalFile', $edit, '-Force')
    Assert-Refused $r 'G7 no base'; & $assertsBare 'G7'

    # G8 refusal text
    if ($g1.Out -notmatch '(?m)^\s*upload-guard') { if ($g1.Out -notmatch 'upload-guard:') { $failures += "G8 refusal must start with upload-guard: $($g1.Out)" } }
    if ($g1.Out -notmatch 'docs/a\.md') { $failures += "G8 refusal must name the path: $($g1.Out)" }
    if ($g1.Out -notmatch 'v2') { $failures += "G8 refusal must show the upstream changed line (v2): $($g1.Out)" }

    # G9 illegal / unknown base
    foreach ($bad in @('not-a-sha;touch x', '0000000000000000000000000000000000000000')) {
        $r = Invoke-Backend @('-Action', 'write', '-RemotePath', 'docs/a.md', '-LocalFile', $edit, '-Force', '-BaseCommit', $bad)
        Assert-Refused $r "G9 base [$bad]"; & $assertsBare "G9[$bad]"
    }

    # A1 file the upstream did not change since the old base (other.txt), force, old base -> allowed
    $o = Write-Local 'other-new.txt' "base`nmine`n"
    $r = Invoke-Backend @('-Action', 'write-commit', '-RemotePath', 'other.txt', '-LocalFile', $o, '-MessageFile', $msg, '-Force', '-BaseCommit', $seed)
    if ($r.Code -ne 0) { $failures += "A1 unchanged-upstream file must be allowed: $($r.Out)" }
    elseif ((Invoke-NasSsh "git --git-dir='$bare' show master:other.txt") -ne "base`nmine") { $failures += 'A1 upstream must hold the upload' }

    # A2 new file, no base
    $n = Write-Local 'new.txt' 'brand new'
    $r = Invoke-Backend @('-Action', 'write-commit', '-RemotePath', 'docs/new.txt', '-LocalFile', $n, '-MessageFile', $msg, '-Force')
    if ($r.Code -ne 0) { $failures += "A2 new file without base must be allowed: $($r.Out)" }
    elseif ((Get-BareFile 'docs/new.txt') -ne 'brand new') { $failures += 'A2 upstream must hold the new file' }

    # A3 base == upstream tip -> allowed, upstream gets v3
    $r = Invoke-Backend @('-Action', 'write-commit', '-RemotePath', 'docs/a.md', '-LocalFile', $edit, '-MessageFile', $msg, '-Force', '-BaseCommit', $tip1)
    if ($r.Code -ne 0) { $failures += "A3 base == upstream tip must be allowed: $($r.Out)" }
    elseif ((Get-BareFile 'docs/a.md') -ne 'v3') { $failures += 'A3 upstream must hold v3' }

    # AU audit
    $lines = if (Test-Path $audit) { @(Get-Content $audit | Where-Object { $_ -notmatch '\[temp-worktree\]' }) } else { @() }
    if ($lines.Count -lt 12) { $failures += "AU expected at least 12 audit lines, got $($lines.Count)" }
    foreach ($l in $lines) { if ($l -notmatch '\[upload-guard\]') { $failures += "AU audit line lacks [upload-guard]: $l" } }
    $refG2 = @($lines | Where-Object { $_ -match 'action=write-commit' -and $_ -match "base=$seed" -and $_ -match 'result=refuse' })
    if ($refG2.Count -lt 1) { $failures += 'AU missing a refused write-commit line with force/base fields' }
    if (@($lines | Where-Object { $_ -match 'force=True' }).Count -lt 1) { $failures += 'AU lines must record force=True' }
    if (@($lines | Where-Object { $_ -match "upstream=$tip1" }).Count -lt 1) { $failures += 'AU lines must record the upstream sha' }
    if (@($lines | Where-Object { $_ -match 'result=allow' }).Count -lt 3) { $failures += 'AU must record the three allowed calls' }
} finally {
    Invoke-NasSsh "cd '$work' && git worktree prune; rm -rf '$testRoot' /tmp/sgb-wt-*$ts" | Out-Null
    Remove-Item -Recurse -ErrorAction SilentlyContinue $localDir
}
foreach ($t in @("G1","G2","G3","G4","G5","G6","G7","G8","G9","A1","A2","A3","AU")) { $bad = 0; foreach ($fl in $failures) { if (([string]$fl).StartsWith($t + " ")) { $bad++ } }; Write-Host ("[CASE] $t " + $(if ($bad) { "FAIL ($bad)" } else { "PASS" })) }
if ($failures.Count -gt 0) { $failures | ForEach-Object { Write-Host "[FAIL] $_" }; exit 1 }
Write-Host '[PASS] upload-guard'; exit 0
